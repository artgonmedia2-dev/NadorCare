<?php

namespace App\Filament\Widgets;

use App\Enums\BookingStatus;
use App\Enums\DeliveryMode;
use App\Enums\Permission;
use App\Models\Booking;
use App\Models\Service;
use App\Support\Translated;
use Carbon\CarbonImmutable;
use Filament\Widgets\Widget;
use Illuminate\Support\Facades\DB;

/**
 * Carte des interventions du jour (cahier des charges §5.3) : où l'équipe est attendue, où elle
 * soigne, et où sont les soignants en route. Ni nom, ni adresse écrite de patient.
 */
class InterventionsMap extends Widget
{
    /** Chargé avec la page : un tableau de bord qui clignote à l'ouverture se lit mal. */
    protected static bool $isLazy = false;

    protected string $view = 'filament.widgets.interventions-map';

    public static function canView(): bool
    {
        return auth()->user()?->can(Permission::BookingsView->value) ?? false;
    }

    /**
     * Repères de la carte, relus par la page toutes les trente secondes.
     *
     * @return list<array{kind: string, latitude: float, longitude: float, title: string, detail: string}>
     */
    public function points(): array
    {
        abort_unless(static::canView(), 403);

        $timezone = (string) config('nadorcare.timezone');
        $today = CarbonImmutable::now($timezone)->startOfDay();

        $bookings = Booking::query()
            ->with('professional.user:id,name')
            ->whereHas('service', fn ($service) => $service->withTrashed()->where('delivery_mode', DeliveryMode::Home))
            ->where(fn ($either) => $either
                // Un soin commencé reste visible, même si son heure prévue était hier.
                ->whereIn('status', [BookingStatus::EnRoute, BookingStatus::InProgress])
                ->orWhere(fn ($planned) => $planned
                    ->where('status', BookingStatus::Assigned)
                    ->where('scheduled_at', '>=', $today->utc())
                    ->where('scheduled_at', '<', $today->addDay()->utc())))
            ->orderBy('scheduled_at')
            ->get(['id', 'service_id', 'professional_id', 'status', 'scheduled_at', 'address_snapshot']);

        $services = Service::query()->withTrashed()->whereIn('id', $bookings->pluck('service_id')->unique()->all())
            ->get(['id', 'name'])->mapWithKeys(fn (Service $service) => [$service->id => Translated::pick($service->name)]);

        $points = [];
        foreach ($bookings as $booking) {
            $address = $booking->address_snapshot ?? [];
            if (! isset($address['latitude'], $address['longitude'])) {
                continue;
            }
            $points[] = [
                'kind' => $booking->status->value,
                'latitude' => (float) $address['latitude'],
                'longitude' => (float) $address['longitude'],
                'title' => CarbonImmutable::instance($booking->scheduled_at)->setTimezone($timezone)->format('H:i').' · '.($services[$booking->service_id] ?? ''),
                'detail' => ($booking->professional?->user->name ?? '').' · '.__('admin.bookings.statuses.'.$booking->status->value),
            ];
        }

        return [...$points, ...$this->caregivers($bookings->where('status', BookingStatus::EnRoute)->pluck('professional_id')->all())];
    }

    /**
     * Soignants en route, comme les voit le patient : position de moins de dix minutes seulement.
     *
     * @param  list<string>  $ids
     * @return list<array{kind: string, latitude: float, longitude: float, title: string, detail: string}>
     */
    private function caregivers(array $ids): array
    {
        return DB::table('professionals')
            ->join('users', 'users.id', '=', 'professionals.user_id')
            ->whereIn('professionals.id', $ids)
            ->where('last_location_at', '>=', now()->subMinutes(10))
            ->selectRaw('users.name, ST_Y(last_location::geometry) AS latitude, ST_X(last_location::geometry) AS longitude')
            ->get()
            ->map(fn (object $row) => [
                'kind' => 'caregiver',
                'latitude' => (float) $row->latitude,
                'longitude' => (float) $row->longitude,
                'title' => (string) $row->name,
                'detail' => __('admin.bookings.statuses.en_route'),
            ])->values()->all();
    }

    /**
     * @return array<string, mixed>
     */
    protected function getViewData(): array
    {
        return ['points' => $this->points(), 'tileUrl' => (string) config('nadorcare.maps.tile_url')];
    }
}
