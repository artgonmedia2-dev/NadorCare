<?php

namespace Tests\Feature\Account;

use App\Enums\BookingStatus;
use App\Enums\Role;
use App\Enums\UserStatus;
use App\Models\Address;
use App\Models\Booking;
use App\Models\PatientProfile;
use App\Models\Professional;
use App\Models\User;
use App\Services\Files\EncryptedFileStore;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Storage;
use Illuminate\Support\Str;
use Laravel\Sanctum\Sanctum;
use Tests\TestCase;

/**
 * Suppression du compte par le patient (loi 09-08) : ce qui part, ce qui reste, et les refus.
 */
class DeleteAccountTest extends TestCase
{
    private const PHONE = '+212612345678';

    private const SNAPSHOT = ['label' => 'Maison', 'line' => '12 rue Secrète', 'city' => 'Nador', 'latitude' => 35.17, 'longitude' => -2.93, 'access_notes' => 'Code 1234', 'zone_id' => null];

    private User $user;

    protected function setUp(): void
    {
        parent::setUp();
        Storage::fake('local');
        $this->user = $this->userWithRole(Role::Patient, ['phone' => self::PHONE, 'name' => 'Karim Benali', 'email' => 'karim@example.test']);
    }

    private function booking(PatientProfile $profile, BookingStatus $status, ?Professional $professional = null): Booking
    {
        $prescription = app(EncryptedFileStore::class)->store('ordonnance', 'prescription', 'image/jpeg', uploader: $this->user);

        return Booking::factory()->inStatus($status, $professional)->create([
            'user_id' => $this->user->id,
            'patient_profile_id' => $profile->id,
            'address_id' => Address::factory()->create(['user_id' => $this->user->id, 'line' => '12 rue Secrète', 'access_notes' => 'Code 1234'])->id,
            'address_snapshot' => self::SNAPSHOT,
            'prescription_file_id' => $prescription->id,
        ]);
    }

    private function profile(string $firstName): PatientProfile
    {
        return PatientProfile::factory()->create([
            'user_id' => $this->user->id, 'first_name' => $firstName, 'last_name' => 'Benali', 'phone' => '+212600000001',
        ]);
    }

    private function deleteAccount(array $abilities = ['app:patient'])
    {
        Sanctum::actingAs($this->user, $abilities);

        return $this->deleteJson('/api/v1/me');
    }

    public function test_deleting_the_account_erases_identity_contacts_and_addresses(): void
    {
        $profile = $this->profile('Aïcha');
        $cancelled = $this->booking($profile, BookingStatus::Cancelled);
        $cancelled->forceFill(['cancellation_reason' => 'Hospitalisée'])->save();
        $removed = $this->profile('Yanis');
        $removed->delete();
        app(EncryptedFileStore::class)->store('jamais utilisée', 'prescription', 'image/jpeg', uploader: $this->user);
        DB::table('devices')->insert(['id' => (string) Str::ulid(), 'user_id' => $this->user->id, 'app' => 'patient', 'platform' => 'android', 'fcm_token' => 'jeton']);
        $this->user->consents()->create(['type' => 'cgu', 'document_version' => '1', 'accepted_at' => now(), 'ip' => '10.0.0.1', 'user_agent' => 'Téléphone']);
        $this->user->createToken('téléphone', ['app:patient']);
        $this->user->createToken('site', ['app:patient']);

        $this->deleteAccount()->assertNoContent();

        $account = User::withTrashed()->findOrFail($this->user->id);
        $this->assertTrue($account->trashed());
        $this->assertSame(UserStatus::Deleted, $account->status);
        $this->assertNull($account->name);
        $this->assertNull($account->email);
        $this->assertStringStartsWith('deleted-', $account->phone);
        $this->assertSame(0, $account->tokens()->count());
        $this->assertDatabaseCount('devices', 0);
        $this->assertDatabaseHas('consents', ['user_id' => $account->id, 'type' => 'cgu', 'ip' => null, 'user_agent' => null]);
        $this->assertDatabaseHas('data_requests', ['user_id' => $account->id, 'type' => 'deletion', 'status' => 'done']);

        // Un profil déjà retiré du compte est vidé lui aussi.
        foreach (PatientProfile::withTrashed()->where('user_id', $account->id)->get() as $erased) {
            $this->assertTrue($erased->trashed());
            $this->assertSame(['', '', null, null, null, null], [$erased->first_name, $erased->last_name, $erased->birth_date, $erased->sex, $erased->phone, $erased->care_notes]);
            $this->assertDatabaseHas('access_logs', ['patient_profile_id' => $erased->id, 'action' => 'update', 'actor_id' => $account->id]);
        }

        $address = Address::withTrashed()->where('user_id', $account->id)->sole();
        $this->assertTrue($address->trashed());
        $this->assertSame(['', '', null], [$address->label, $address->line, $address->access_notes]);
        $this->assertSame(0.0, $address->location->getLatitude());

        $cancelled->refresh();
        $this->assertEqualsCanonicalizing(['city' => 'Nador', 'zone_id' => null], $cancelled->address_snapshot);
        $this->assertNull($cancelled->patient_note);
        $this->assertNull($cancelled->cancellation_reason);
        $this->assertDatabaseCount('files', 0);
        $this->assertSame([], Storage::disk('local')->allFiles('prescription'));
    }

    public function test_care_already_given_keeps_its_record_but_not_the_home(): void
    {
        $professional = Professional::factory()->create();
        $profile = $this->profile('Aïcha');
        $booking = $this->booking($profile, BookingStatus::Completed, $professional);
        $interventionId = (string) Str::ulid();
        DB::table('interventions')->insert(['id' => $interventionId, 'booking_id' => $booking->id, 'professional_id' => $professional->id, 'arrived_at' => now()]);
        DB::update('UPDATE interventions SET arrival_location = ST_SetSRID(ST_MakePoint(-2.93, 35.17), 4326)::geography');
        DB::insert('INSERT INTO location_pings (id, booking_id, professional_id, location, recorded_at) VALUES (?, ?, ?, ST_SetSRID(ST_MakePoint(-2.93, 35.17), 4326)::geography, ?)', [(string) Str::ulid(), $booking->id, $professional->id, now()]);
        DB::table('intervention_reports')->insert(['id' => (string) Str::ulid(), 'intervention_id' => $interventionId, 'observations' => encrypt('Plaie propre'), 'author_id' => $professional->user_id, 'validated_at' => now()]);

        $this->deleteAccount()->assertNoContent();

        $booking->refresh();
        $this->assertSame('Aïcha', $booking->patientProfile->first_name);
        $this->assertNotNull($booking->patientProfile->birth_date);
        $this->assertNull($booking->patientProfile->phone);
        $this->assertNull($booking->patientProfile->care_notes);
        $this->assertNotNull($booking->patient_note);
        $this->assertNotNull($booking->prescription_file_id);
        $this->assertArrayNotHasKey('line', $booking->address_snapshot);
        $this->assertArrayNotHasKey('latitude', $booking->address_snapshot);
        $this->assertDatabaseHas('interventions', ['id' => $interventionId, 'arrival_location' => null]);
        $this->assertDatabaseCount('location_pings', 0);
        $this->assertDatabaseCount('intervention_reports', 1);
        $this->assertCount(1, Storage::disk('local')->allFiles('prescription'));
    }

    public function test_an_open_booking_blocks_the_deletion(): void
    {
        $booking = $this->booking($this->profile('Aïcha'), BookingStatus::Pending);

        foreach ([BookingStatus::Pending, BookingStatus::Confirmed, BookingStatus::InProgress, BookingStatus::Disputed] as $status) {
            $booking->forceFill(['status' => $status])->save();
            $this->deleteAccount()->assertStatus(409)->assertJsonPath('code', 'account_in_use');
        }

        $this->assertSame(self::PHONE, $this->user->refresh()->phone);
        $this->assertSame('Aïcha', $booking->refresh()->patientProfile->first_name);
    }

    public function test_team_accounts_and_the_caregiver_app_cannot_delete_themselves(): void
    {
        $this->deleteAccount(['app:pro'])->assertForbidden();

        $this->user->assignRole(Role::Coordinateur->value);
        $this->deleteAccount()->assertStatus(409)->assertJsonPath('code', 'account_managed_by_agency');

        $this->user = Professional::factory()->create()->user;
        $this->deleteAccount()->assertStatus(409)->assertJsonPath('code', 'account_managed_by_agency');
        $this->assertFalse($this->user->refresh()->trashed());
    }

    public function test_other_accounts_are_untouched(): void
    {
        $other = Booking::factory()->inStatus(BookingStatus::Cancelled)->create(['address_snapshot' => self::SNAPSHOT]);
        $before = [$other->user->phone, $other->patientProfile->first_name, $other->address_snapshot['line'], $other->patient_note];

        $this->deleteAccount()->assertNoContent();

        $other = Booking::query()->findOrFail($other->id);
        $this->assertSame($before, [$other->user->phone, $other->patientProfile->first_name, $other->address_snapshot['line'], $other->patient_note]);
        $this->assertDatabaseHas('addresses', ['id' => $other->address_id, 'deleted_at' => null]);
    }

    public function test_the_same_number_can_open_a_new_empty_account(): void
    {
        $this->profile('Aïcha');
        $this->deleteAccount()->assertNoContent();
        $this->app['auth']->forgetGuards();

        $this->postJson('/api/v1/auth/otp/request', ['phone' => self::PHONE])->assertStatus(202);
        $login = ['phone' => self::PHONE, 'code' => $this->otpSentTo(self::PHONE), 'app' => 'patient', 'device_name' => 'test'];

        $this->postJson('/api/v1/auth/otp/verify', $login)->assertJsonPath('code', 'consent_required');
        $token = $this->postJson('/api/v1/auth/otp/verify', [...$login, 'accept_terms' => true])
            ->assertOk()->assertJsonPath('is_new_user', true)->json('token');
        $this->withToken($token)->getJson('/api/v1/patient-profiles')->assertOk()->assertJsonCount(0, 'data');
    }

    public function test_the_token_stops_working_at_once(): void
    {
        $token = $this->user->createToken('téléphone', ['app:patient'])->plainTextToken;

        $this->withToken($token)->deleteJson('/api/v1/me')->assertNoContent();
        $this->app['auth']->forgetGuards();
        $this->withToken($token)->getJson('/api/v1/me')->assertUnauthorized();
    }

    /** Défaut trouvé en écrivant la suppression : la liste répondait 500 dès qu'un patient soigné était retiré. */
    public function test_bookings_stay_readable_after_a_patient_is_removed_from_the_account(): void
    {
        $profile = $this->profile('Aïcha');
        $this->booking($profile, BookingStatus::Completed);
        Sanctum::actingAs($this->user, ['app:patient']);

        $this->deleteJson("/api/v1/patient-profiles/{$profile->id}")->assertNoContent();

        $this->getJson('/api/v1/bookings?scope=past')->assertOk()->assertJsonPath('data.0.patient.first_name', 'Aïcha');
    }
}
