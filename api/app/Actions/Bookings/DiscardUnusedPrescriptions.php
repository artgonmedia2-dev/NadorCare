<?php

namespace App\Actions\Bookings;

use App\Models\Booking;
use App\Models\File;
use App\Models\User;
use App\Services\Files\EncryptedFileStore;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Support\Facades\DB;

/**
 * Efface les ordonnances déposées sans réservation : une donnée de santé que personne n'utilise
 * n'a pas à être conservée, et un compte ne doit pas pouvoir remplir le disque.
 */
class DiscardUnusedPrescriptions
{
    /** Ordonnances en attente de réservation gardées par compte ; au-delà, la plus ancienne est remplacée. */
    public const MAX_PER_USER = 5;

    /** Délai laissé pour terminer la réservation, en heures. */
    public const KEEP_HOURS = 24;

    public function __construct(private readonly EncryptedFileStore $files) {}

    public function beyondLimitFor(User $user): int
    {
        return $this->discard($this->unused()
            ->where('uploaded_by', $user->getKey())
            ->latest('id')
            ->offset(self::MAX_PER_USER)
            ->limit(100));
    }

    /** Compte supprimé : aucune ordonnance sans soin ne lui survit. */
    public function allFor(User $user): int
    {
        return $this->discard($this->unused()->where('uploaded_by', $user->getKey()));
    }

    public function expired(): int
    {
        return $this->discard($this->unused()->where('created_at', '<', now()->subHours(self::KEEP_HOURS)));
    }

    /**
     * @return Builder<File>
     */
    private function unused(): Builder
    {
        return File::query()
            ->where('category', 'prescription')
            ->whereNotIn('id', Booking::query()->whereNotNull('prescription_file_id')->select('prescription_file_id'));
    }

    /**
     * @param  Builder<File>  $query
     */
    private function discard(Builder $query): int
    {
        return $query->pluck('id')->filter(fn (string $id) => DB::transaction(function () use ($id) {
            // Le verrou attend une réservation en cours d'enregistrement ; on revérifie ensuite.
            $file = File::query()->lockForUpdate()->find($id);

            if (! $file || Booking::query()->where('prescription_file_id', $id)->exists()) {
                return false;
            }

            $this->files->delete($file);

            return true;
        }))->count();
    }
}
