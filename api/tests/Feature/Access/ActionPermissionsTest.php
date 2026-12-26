<?php

namespace Tests\Feature\Access;

use App\Actions\Agency\ManageAgencyInsurance;
use App\Actions\Finance\ManageCaregiverAccount;
use App\Actions\Professionals\ManagePlanning;
use App\Actions\Professionals\ManageTeam;
use App\Actions\Professionals\ReviewProfessional;
use App\Enums\Role;
use App\Exceptions\ApiException;
use App\Models\AuditLog;
use App\Models\Professional;
use App\Models\ProfessionalDocument;
use App\Models\ScheduleRequest;
use App\Models\User;
use Closure;
use PHPUnit\Framework\Attributes\DataProvider;
use Tests\Support\CreatesAssignmentData;
use Tests\TestCase;

/**
 * Une action métier refuse elle-même un compte sans le droit voulu, quel que soit l'écran qui l'appelle.
 */
class ActionPermissionsTest extends TestCase
{
    use CreatesAssignmentData;

    /**
     * @param  Closure(User, Professional): mixed  $action
     */
    #[DataProvider('actions')]
    public function test_an_action_refuses_an_account_without_the_permission(Role $unauthorised, Closure $action): void
    {
        $this->setUpAssignmentData();
        $professional = $this->createProfessional(['name' => 'Samira']);
        $audited = AuditLog::query()->count();

        // Un rôle de l'équipe sans ce droit, puis le soignant lui-même.
        foreach ([$this->userWithRole($unauthorised), $professional->user] as $actor) {
            try {
                $action($actor, $professional);
                $this->fail('L\'action aurait dû être refusée.');
            } catch (ApiException $refusal) {
                $this->assertSame('forbidden', $refusal->errorCode);
            }
        }

        $this->assertSame($audited, AuditLog::query()->count());
    }

    /**
     * @return array<string, array{Role, Closure}>
     */
    public static function actions(): array
    {
        $member = ['name' => 'X', 'phone' => '0600000999', 'professional_category_id' => 'x'];

        return [
            'team.create' => [Role::Comptable, fn (User $a) => app(ManageTeam::class)->create($a, $member)],
            'team.update' => [Role::Comptable, fn (User $a, Professional $p) => app(ManageTeam::class)->update($p, $a, $member)],
            'team.invite' => [Role::Comptable, fn (User $a, Professional $p) => app(ManageTeam::class)->invite($p, $a)],
            'team.deposit' => [Role::Comptable, fn (User $a, Professional $p) => app(ManageTeam::class)->depositDocument($p, $a, 'diploma', '%PDF-1.4', 'application/pdf', null)],
            'team.submit' => [Role::Comptable, fn (User $a, Professional $p) => app(ManageTeam::class)->submitFile($p, $a)],
            'planning.set' => [Role::Comptable, fn (User $a, Professional $p) => app(ManagePlanning::class)->set($p, $a, [], [])],
            'planning.accept' => [Role::Comptable, fn (User $a) => app(ManagePlanning::class)->accept(new ScheduleRequest, $a)],
            'planning.refuse' => [Role::Comptable, fn (User $a) => app(ManagePlanning::class)->refuse(new ScheduleRequest, $a)],
            'review.approve' => [Role::Coordinateur, fn (User $a) => app(ReviewProfessional::class)->approveDocument(new ProfessionalDocument, $a)],
            'review.reject_document' => [Role::Coordinateur, fn (User $a) => app(ReviewProfessional::class)->rejectDocument(new ProfessionalDocument, $a, 'x')],
            'review.verify' => [Role::Coordinateur, fn (User $a, Professional $p) => app(ReviewProfessional::class)->verify($p, $a)],
            'review.reject' => [Role::Coordinateur, fn (User $a, Professional $p) => app(ReviewProfessional::class)->reject($p, $a, 'x')],
            'review.suspend' => [Role::Coordinateur, fn (User $a, Professional $p) => app(ReviewProfessional::class)->suspend($p, $a, 'x')],
            'review.reinstate' => [Role::Coordinateur, fn (User $a, Professional $p) => app(ReviewProfessional::class)->reinstate($p, $a)],
            'insurance.save' => [Role::Coordinateur, fn (User $a) => app(ManageAgencyInsurance::class)->save(null, $a, ['insurer' => 'x', 'policy_number' => 'x', 'expires_on' => '2027-01-01'])],
            // L'administrateur lit les comptes des soignants, seul le comptable les tient.
            'finance.handover' => [Role::Administrateur, fn (User $a, Professional $p) => app(ManageCaregiverAccount::class)->recordHandover($p, $a, 1000, '2026-12-01')],
            'finance.remuneration' => [Role::Administrateur, fn (User $a, Professional $p) => app(ManageCaregiverAccount::class)->setRemuneration($p, $a, '2026-11', 1000)],
        ];
    }
}
