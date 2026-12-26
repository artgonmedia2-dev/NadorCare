<?php

namespace App\Console\Commands;

use App\Actions\Bookings\DiscardUnusedPrescriptions;
use Illuminate\Console\Command;

class PurgeUnusedPrescriptions extends Command
{
    protected $signature = 'nadorcare:purge-prescriptions';

    protected $description = 'Efface les ordonnances déposées depuis plus de 24 heures sans réservation';

    public function handle(DiscardUnusedPrescriptions $prescriptions): int
    {
        $this->info("{$prescriptions->expired()} ordonnance(s) effacée(s).");

        return self::SUCCESS;
    }
}
