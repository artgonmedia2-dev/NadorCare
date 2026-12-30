<?php

namespace App\Actions\Account;

use App\Actions\Bookings\DiscardUnusedPrescriptions;
use App\Enums\AccessAction;
use App\Enums\BookingStatus;
use App\Enums\UserStatus;
use App\Exceptions\ApiException;
use App\Models\Address;
use App\Models\Booking;
use App\Models\OtpCode;
use App\Models\PatientProfile;
use App\Models\User;
use App\Services\Health\AccessLogger;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Str;

/**
 * Suppression définitive d'un compte patient, à sa demande (loi 09-08, tâche 4.13).
 *
 * L'identité, les contacts, les adresses et les positions sont effacés ; les lignes restent, vidées,
 * parce que la comptabilité et les comptes rendus s'y rattachent. Pour un patient déjà soigné, le nom,
 * la date de naissance, le sexe, la note et l'ordonnance du soin sont gardés avec son compte rendu.
 * Un changement ici change aussi la page « Supprimer votre compte » du site (web/src/content/legal.ts).
 */
class DeleteAccount
{
    public function __construct(
        private readonly AccessLogger $logger,
        private readonly DiscardUnusedPrescriptions $prescriptions,
    ) {}

    public function handle(User $user): void
    {
        DB::transaction(function () use ($user) {
            // Profils puis compte, dans l'ordre de CreateBooking : une réservation simultanée attend, sans blocage croisé.
            $profiles = PatientProfile::withTrashed()->where('user_id', $user->getKey())->orderBy('id')->lockForUpdate()->get();
            $account = User::query()->lockForUpdate()->findOrFail($user->getKey());

            $this->ensureDeletable($account);
            $this->eraseCareData($account, $profiles->all());
            $this->eraseIdentity($account);
        });

        // Hors transaction : un fichier effacé ne revient pas. En cas d'échec, le nettoyage quotidien s'en charge.
        rescue(fn () => $this->prescriptions->allFor($user));
    }

    private function ensureDeletable(User $account): void
    {
        if ($account->isStaff() || $account->professional()->withTrashed()->exists()) {
            throw new ApiException('account_managed_by_agency', 409);
        }

        $hasOpenBooking = $account->bookings()
            ->whereNotIn('status', [BookingStatus::Completed, BookingStatus::Cancelled])
            ->exists();

        if ($hasOpenBooking) {
            throw new ApiException('account_in_use', 409);
        }
    }

    /**
     * @param  array<PatientProfile>  $profiles
     */
    private function eraseCareData(User $account, array $profiles): void
    {
        $bookingIds = $account->bookings()->pluck('id');
        // Soin réalisé : terminé, ou commencé puis annulé après un litige.
        $given = Booking::query()->whereIn('id', $bookingIds)
            ->where(fn ($either) => $either
                ->where('status', BookingStatus::Completed)
                ->orWhereIn('id', DB::table('interventions')->select('booking_id')))
            ->get(['id', 'patient_profile_id']);

        Booking::query()->whereIn('id', $bookingIds)->whereNotIn('id', $given->pluck('id'))->update([
            'patient_note' => null,
            'cancellation_reason' => null,
            'prescription_file_id' => null,
        ]);
        // La ville et la zone suffisent aux statistiques.
        Booking::query()->whereIn('id', $bookingIds)->whereNotNull('address_snapshot')->update([
            'address_snapshot' => DB::raw("jsonb_build_object('city', address_snapshot->'city', 'zone_id', address_snapshot->'zone_id')"),
        ]);

        // Le lieu d'arrivée du soignant est le domicile du patient.
        DB::table('interventions')->whereIn('booking_id', $bookingIds)->update(['arrival_location' => null, 'end_location' => null]);
        DB::table('location_pings')->whereIn('booking_id', $bookingIds)->delete();

        foreach ($profiles as $profile) {
            $profile->forceFill(['phone' => null, 'care_notes' => null, 'default_address_id' => null, 'deleted_at' => $profile->deleted_at ?? now()]);

            if (! $given->contains('patient_profile_id', $profile->getKey())) {
                $profile->forceFill(['first_name' => '', 'last_name' => '', 'birth_date' => null, 'sex' => null]);
            }

            $profile->save();
            $this->logger->record(AccessAction::Update, $profile, $profile->getKey(), actor: $account);
        }

        Address::withTrashed()->where('user_id', $account->getKey())->update([
            'label' => '',
            'line' => '',
            'access_notes' => null,
            'zone_id' => null,
            'location' => DB::raw('ST_SetSRID(ST_MakePoint(0, 0), 4326)::geography'),
            'deleted_at' => now(),
        ]);
    }

    private function eraseIdentity(User $account): void
    {
        OtpCode::query()->where('phone', $account->phone)->delete();
        DB::table('devices')->where('user_id', $account->getKey())->delete();
        $account->tokens()->delete();

        // La date et la version acceptées restent : elles prouvent le consentement passé.
        $account->consents()->update(['ip' => null, 'user_agent' => null, 'revoked_at' => now()]);

        DB::table('data_requests')->insert([
            'id' => (string) Str::ulid(),
            'user_id' => $account->getKey(),
            'type' => 'deletion',
            'status' => 'done',
            'handled_at' => now(),
            'created_at' => now(),
            'updated_at' => now(),
        ]);

        $account->forceFill([
            // Colonne unique et obligatoire : une valeur neutre libère le numéro pour un nouveau compte.
            'phone' => 'deleted-'.Str::lower(Str::random(12)),
            'name' => null,
            'email' => null,
            'password' => null,
            'remember_token' => null,
            'phone_verified_at' => null,
            'last_login_at' => null,
            'status' => UserStatus::Deleted,
        ])->save();
        $account->delete();
    }
}
