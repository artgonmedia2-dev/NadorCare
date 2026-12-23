<?php

namespace App\Filament\Widgets;

use App\Enums\BookingStatus;
use App\Enums\Permission;
use App\Filament\Resources\CaregiverAccounts\CaregiverAccountResource;
use App\Models\Booking;
use App\Models\PatientProfile;
use Carbon\CarbonImmutable;
use Filament\Widgets\Widget;

/**
 * Indicateurs clés de l'agence (cahier des charges §5.3) : les trente derniers jours face aux
 * trente précédents, et les soins réalisés semaine par semaine. Des nombres, aucun patient.
 */
class ActivityOverview extends Widget
{
    private const DAYS = 30;

    private const WEEKS = 12;

    /** Chargé avec la page : un tableau de bord qui clignote à l'ouverture se lit mal. */
    protected static bool $isLazy = false;

    protected int|string|array $columnSpan = 'full';

    protected string $view = 'filament.widgets.activity-overview';

    public static function canView(): bool
    {
        return auth()->user()?->can(Permission::StatsView->value) ?? false;
    }

    /**
     * @return array<string, mixed>
     */
    protected function getViewData(): array
    {
        $end = CarbonImmutable::now((string) config('nadorcare.timezone'))->startOfDay()->addDay();
        $start = $end->subDays(self::DAYS);
        $current = $this->period($start, $end);
        $previous = $this->period($start->subDays(self::DAYS), $start);

        $figures = [
            ['label' => __('admin.dashboard.activity.completed'), 'value' => (string) $current['completed'], 'before' => (string) $previous['completed']],
            ['label' => __('admin.dashboard.activity.patients'), 'value' => (string) $current['patients'], 'before' => (string) $previous['patients']],
            ['label' => __('admin.dashboard.activity.cancelled'), 'value' => $this->percent($current), 'before' => $this->percent($previous)],
        ];

        // Les montants ne se montrent qu'à qui voit les finances.
        if (auth()->user()?->can(Permission::FinancesView->value)) {
            $figures[] = [
                'label' => __('admin.dashboard.activity.value'),
                'value' => CaregiverAccountResource::money($current['value']).' DH',
                'before' => CaregiverAccountResource::money($previous['value']).' DH',
            ];
        }

        $weeks = $this->weeks();
        $top = max(array_column($weeks, 'count'));

        return ['figures' => $figures, 'weeks' => $weeks, 'scale' => self::scale($top)];
    }

    /**
     * @return array{total: int, completed: int, cancelled: int, value: int, patients: int}
     */
    private function period(CarbonImmutable $from, CarbonImmutable $to): array
    {
        $row = Booking::query()
            ->where('scheduled_at', '>=', $from->utc())
            ->where('scheduled_at', '<', $to->utc())
            ->toBase()
            ->selectRaw(
                'COUNT(*) AS total, COUNT(*) FILTER (WHERE status = ?) AS completed, COUNT(*) FILTER (WHERE status = ?) AS cancelled, COALESCE(SUM(total_price) FILTER (WHERE status = ?), 0) AS value',
                [BookingStatus::Completed->value, BookingStatus::Cancelled->value, BookingStatus::Completed->value],
            )->first();

        return [
            'total' => (int) $row->total,
            'completed' => (int) $row->completed,
            'cancelled' => (int) $row->cancelled,
            'value' => (int) $row->value,
            'patients' => PatientProfile::query()->withTrashed()
                ->where('created_at', '>=', $from->utc())->where('created_at', '<', $to->utc())->count(),
        ];
    }

    /**
     * @param  array{total: int, cancelled: int}  $period
     */
    private function percent(array $period): string
    {
        return $period['total'] === 0 ? '–' : round($period['cancelled'] * 100 / $period['total']).' %';
    }

    /**
     * Soins terminés par semaine de Nador, du lundi au dimanche, semaine en cours comprise.
     *
     * @return non-empty-list<array{label: string, count: int, current: bool}>
     */
    private function weeks(): array
    {
        $timezone = (string) config('nadorcare.timezone');
        $thisWeek = CarbonImmutable::now($timezone)->startOfWeek(CarbonImmutable::MONDAY);
        $first = $thisWeek->subWeeks(self::WEEKS - 1);

        $counts = Booking::query()
            ->where('status', BookingStatus::Completed)
            ->where('scheduled_at', '>=', $first->utc())
            ->where('scheduled_at', '<', $thisWeek->addWeek()->utc())
            // Les semaines se découpent ici, pas en SQL : le fuseau du Maroc a changé en 2026 et la
            // base horaire de PostgreSQL peut être en retard sur celle de PHP.
            ->pluck('scheduled_at')
            ->countBy(fn ($at) => CarbonImmutable::instance($at)->setTimezone($timezone)->startOfWeek(CarbonImmutable::MONDAY)->format('Y-m-d'));

        $weeks = [];
        for ($i = 0; $i < self::WEEKS; $i++) {
            $week = $first->addWeeks($i);
            $weeks[] = [
                'label' => $week->format('d/m'),
                'count' => (int) ($counts[$week->format('Y-m-d')] ?? 0),
                'current' => $week->equalTo($thisWeek),
            ];
        }

        return $weeks;
    }

    /** Haut de l'axe : un nombre rond et pair, pour que la moitié en soit un aussi. */
    private static function scale(int $top): int
    {
        foreach ([4, 10, 20, 40, 60, 100, 200, 400, 600, 1000] as $step) {
            if ($top <= $step) {
                return $step;
            }
        }

        return (int) (ceil($top / 1000) * 1000);
    }
}
