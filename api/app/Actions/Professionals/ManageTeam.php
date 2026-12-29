<?php

namespace App\Actions\Professionals;

use App\Contracts\SmsGateway;
use App\Enums\Permission;
use App\Enums\Role;
use App\Enums\UserStatus;
use App\Enums\VerificationStatus;
use App\Exceptions\ApiException;
use App\Models\Professional;
use App\Models\ProfessionalCategory;
use App\Models\ProfessionalDocument;
use App\Models\User;
use App\Services\Audit\AuditLogger;
use App\Support\PhoneNumber;
use Illuminate\Support\Facades\DB;

/**
 * Équipe de l'agence (décision du 2026-11-23) : Nador Care soigne avec ses propres soignants.
 * C'est l'agence, depuis le back-office, qui fait entrer quelqu'un dans l'équipe, tient sa
 * fiche et l'invite à ouvrir l'application. Un soignant ne s'inscrit plus lui-même.
 */
class ManageTeam
{
    public function __construct(
        private readonly SmsGateway $sms,
        private readonly AuditLogger $audit,
        private readonly ManageProfessionalFile $file,
        private readonly ReviewProfessional $review,
    ) {}

    /**
     * Fait entrer un soignant dans l'équipe. Sa fiche naît en brouillon : il ne reçoit aucune
     * mission tant que son dossier n'est pas validé.
     *
     * Si le numéro appartient déjà à un compte (un patient, par exemple), ce compte est rattaché
     * à l'équipe : une même personne peut être patient et soignant.
     *
     * @param  array{name: string, phone: string, professional_category_id: string, license_number?: string|null, order_number?: string|null}  $data
     */
    public function create(User $actor, array $data): Professional
    {
        $actor->requirePermission(Permission::ProfessionalsManage);

        $phone = PhoneNumber::normalize($data['phone']);

        if ($phone === null) {
            throw new ApiException('phone_invalid');
        }

        $category = $this->category($data['professional_category_id']);

        return DB::transaction(function () use ($actor, $data, $phone, $category) {
            $user = User::query()->where('phone', $phone)->lockForUpdate()->first();

            if ($user && $user->professional()->exists()) {
                throw new ApiException('team_member_exists', 409);
            }

            if (! $user) {
                $user = new User(['phone' => $phone, 'locale' => 'fr', 'status' => UserStatus::Active]);
            }
            // Un compte existant garde son nom : c'est son titulaire qui l'a saisi.
            $attached = $user->exists;
            $user->name = $user->name ?: trim($data['name']);
            $user->save();

            if (! $user->hasRole(Role::Professionnel->value)) {
                $user->assignRole(Role::Professionnel->value);
            }

            $professional = new Professional([
                'user_id' => $user->getKey(),
                'professional_category_id' => $category->id,
                'license_number' => $data['license_number'] ?? null,
                'order_number' => $data['order_number'] ?? null,
                'verification_status' => VerificationStatus::Draft,
            ]);
            $professional->created_by = $actor->getKey();
            $professional->save();

            $this->audit->record('team.member_created', $professional, $actor, null, [
                'professional_category_id' => $category->id,
                'existing_account' => $attached,
            ]);

            return $professional->refresh();
        });
    }

    /**
     * Met à jour la fiche d'un soignant. Le numéro de téléphone est son identifiant de
     * connexion : il ne peut pas être celui d'un autre compte. Le changer donne accès au compte :
     * si ce compte sert aussi à un patient ou au back-office, seul un administrateur le peut, et
     * l'ancien numéro est toujours prévenu.
     *
     * La vérification porte sur une profession et ses numéros : les changer renvoie un soignant
     * vérifié devant l'administrateur.
     *
     * @param  array{name: string, phone: string, professional_category_id: string, license_number?: string|null, order_number?: string|null}  $data
     */
    public function update(Professional $professional, User $actor, array $data): Professional
    {
        $actor->requirePermission(Permission::ProfessionalsManage);

        $phone = PhoneNumber::normalize($data['phone']);

        if ($phone === null) {
            throw new ApiException('phone_invalid');
        }

        $category = $this->category($data['professional_category_id']);

        [$updated, $user, $oldPhone] = DB::transaction(function () use ($professional, $actor, $data, $phone, $category) {
            // Relue sous verrou : son état décide de ce qui peut changer.
            $professional = Professional::query()->lockForUpdate()->findOrFail($professional->getKey());
            $user = User::query()->lockForUpdate()->findOrFail($professional->user_id);

            if (User::query()->where('phone', $phone)->whereKeyNot($user->getKey())->exists()) {
                throw new ApiException('phone_already_used', 409);
            }

            $before = [
                'professional_category_id' => $professional->professional_category_id,
                'phone_changed' => false,
                'verification_status' => $professional->verification_status->value,
            ];

            $oldPhone = $user->phone;
            $phoneChanged = $oldPhone !== $phone;

            if ($phoneChanged && $this->servesBeyondTheTeam($user) && ! $actor->can(Permission::ProfessionalsVerify->value)) {
                throw new ApiException('phone_change_needs_admin', 403);
            }

            $user->forceFill(['name' => trim($data['name']), 'phone' => $phone])->save();

            // Un nouveau numéro n'a pas encore reçu d'invitation, et les sessions ouvertes avec
            // l'ancien ne doivent plus donner accès aux missions.
            if ($phoneChanged) {
                $user->tokens()->delete();
                $professional->invited_at = null;
            }

            $professional->fill([
                'professional_category_id' => $category->id,
                'license_number' => ($data['license_number'] ?? null) ?: null,
                'order_number' => ($data['order_number'] ?? null) ?: null,
            ]);
            $this->sendBackToReview($professional);
            $professional->save();

            $this->audit->record('team.member_updated', $professional, $actor, $before, [
                'professional_category_id' => $category->id,
                'phone_changed' => $phoneChanged,
                'verification_status' => $professional->verification_status->value,
            ]);

            return [$professional->refresh(), $user, $phoneChanged ? $oldPhone : null];
        });

        // Après l'enregistrement : un SMS qui échoue n'annule pas la modification.
        if ($oldPhone !== null) {
            rescue(fn () => $this->sms->send($oldPhone, __('api.team.phone_changed_sms', [], $user->locale ?: 'fr')));
        }

        return $updated;
    }

    /**
     * Invite le soignant à ouvrir l'application : un SMS avec le lien de téléchargement.
     * Il se connecte ensuite avec ce même numéro et un code reçu par SMS, sans mot de passe.
     */
    public function invite(Professional $professional, User $actor): Professional
    {
        $actor->requirePermission(Permission::ProfessionalsManage);

        $user = User::query()->findOrFail($professional->user_id);

        if (! $user->isActive()) {
            throw new ApiException('account_suspended', 409);
        }

        // Le message part dans la langue du soignant et ne contient aucune donnée de patient.
        $this->sms->send($user->phone, __('api.team.invitation_sms', [
            'url' => (string) config('nadorcare.apps.pro_url'),
        ], $user->locale ?: 'fr'));

        $professional->invited_at = now();
        $professional->save();

        $this->audit->record('team.member_invited', $professional, $actor);

        return $professional;
    }

    /**
     * L'agence dépose un justificatif à la place du soignant. Déposé par un administrateur, il
     * est approuvé d'emblée : c'est lui qui contrôle les justificatifs. Déposé par un
     * coordinateur, il attend le contrôle de l'administrateur.
     */
    public function depositDocument(Professional $professional, User $actor, string $type, string $contents, string $mime, ?string $expiresAt): ProfessionalDocument
    {
        $actor->requirePermission(Permission::ProfessionalsManage);

        return DB::transaction(function () use ($professional, $actor, $type, $contents, $mime, $expiresAt) {
            $document = $this->file->uploadDocument($professional, $type, $contents, $mime, $expiresAt, $actor);

            $this->audit->record('team.document_deposited', $document, $actor, null, ['type' => $type]);

            if ($actor->can(Permission::ProfessionalsVerify->value)) {
                $document = $this->review->approveDocument($document, $actor);
            }

            return $document;
        });
    }

    /**
     * L'agence envoie le dossier à la vérification, quand elle a réuni tous les justificatifs.
     */
    public function submitFile(Professional $professional, User $actor): Professional
    {
        $actor->requirePermission(Permission::ProfessionalsManage);

        $submitted = $this->file->submit($professional);

        $this->audit->record('team.file_submitted', $submitted, $actor);

        return $submitted;
    }

    /**
     * Le compte sert-il à autre chose qu'aux missions (patient, proche, back-office) ?
     */
    private function servesBeyondTheTeam(User $user): bool
    {
        return $user->roles()->where('name', '!=', Role::Professionnel->value)->exists()
            || $user->patientProfiles()->exists();
    }

    /**
     * Ce qu'un administrateur a contrôlé vient de changer : le dossier repasse devant lui.
     */
    private function sendBackToReview(Professional $professional): void
    {
        if (! $professional->isDirty(['professional_category_id', 'license_number', 'order_number'])) {
            return;
        }

        // Sinon la fin de la suspension rendrait « vérifié » un dossier que personne n'a relu.
        if ($professional->verification_status === VerificationStatus::Suspended) {
            throw new ApiException('team_member_suspended', 409);
        }

        // Les justificatifs approuvés l'ont été pour l'ancienne profession.
        if ($professional->isDirty('professional_category_id')) {
            $professional->documents()
                ->where('status', ProfessionalDocument::STATUS_APPROVED)
                ->update(['status' => ProfessionalDocument::STATUS_PENDING]);
        }

        if ($professional->verification_status === VerificationStatus::Verified) {
            $professional->forceFill([
                'verification_status' => VerificationStatus::Submitted,
                'verified_at' => null,
                'verified_by' => null,
            ]);
        }
    }

    private function category(string $id): ProfessionalCategory
    {
        $category = ProfessionalCategory::query()->where('is_active', true)->find($id);

        if (! $category) {
            throw new ApiException('professional_category_unavailable');
        }

        return $category;
    }
}
