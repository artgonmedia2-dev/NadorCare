<?php

namespace Tests\Feature\Auth;

use Illuminate\Database\QueryException;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Log;
use Tests\TestCase;

/**
 * Le journal applicatif ne contient ni numéro ni code de connexion (loi 09-08).
 */
class ErrorLogPrivacyTest extends TestCase
{
    private const PHONE = '+212612345678';

    private string $logFile;

    protected function setUp(): void
    {
        parent::setUp();

        $this->logFile = tempnam(sys_get_temp_dir(), 'log');
    }

    protected function tearDown(): void
    {
        Log::forgetChannel('single');
        unlink($this->logFile);

        parent::tearDown();
    }

    public function test_a_refused_login_leaves_neither_phone_nor_code_in_the_log(): void
    {
        $this->postJson('/api/v1/auth/otp/request', ['phone' => self::PHONE])->assertStatus(202);
        $code = $this->otpSentTo(self::PHONE);

        // Après l'envoi : le SMS factice écrit volontairement le code dans le journal de développement.
        Log::forgetChannel('single');
        config(['logging.default' => 'single', 'logging.channels.single.path' => $this->logFile]);

        $this->postJson('/api/v1/auth/otp/verify', [
            'phone' => self::PHONE,
            'code' => $code,
            'app' => 'patient',
            'device_name' => 'Pixel 8',
        ])->assertStatus(422)->assertJsonPath('code', 'consent_required');

        $log = file_get_contents($this->logFile);
        $this->assertStringContainsString('consent_required', $log);
        $this->assertStringContainsString('LoginWithOtp->handle', $log);
        $this->assertStringNotContainsString(self::PHONE, $log);
        $this->assertStringNotContainsString($code, $log);
    }

    public function test_a_database_error_does_not_quote_the_values(): void
    {
        try {
            DB::select('select * from missing_table where phone = ?', [self::PHONE]);
            $this->fail('La requête aurait dû échouer.');
        } catch (QueryException $e) {
            $this->assertStringContainsString('missing_table', $e->getMessage());
            $this->assertStringNotContainsString(self::PHONE, $e->getMessage());
        }
    }
}
