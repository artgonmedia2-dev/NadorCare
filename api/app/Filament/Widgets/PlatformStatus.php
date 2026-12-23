<?php

namespace App\Filament\Widgets;

use App\Enums\Permission;
use App\Services\Settings\Settings;
use Filament\Widgets\Widget;
use Illuminate\Support\Facades\DB;

/**
 * État des services pour l'administrateur : ce qui est réellement branché, ce qui est encore
 * simulé, et les tâches de fond en échec. Aucun secret, aucun message d'erreur.
 */
class PlatformStatus extends Widget
{
    /** Chargé avec la page : un tableau de bord qui clignote à l'ouverture se lit mal. */
    protected static bool $isLazy = false;

    protected string $view = 'filament.widgets.platform-status';

    public static function canView(): bool
    {
        return auth()->user()?->can(Permission::AuditView->value) ?? false;
    }

    /**
     * @return array<string, mixed>
     */
    protected function getViewData(): array
    {
        $rows = [];
        foreach ((array) config('nadorcare.drivers') as $service => $driver) {
            $fake = $driver === 'fake';
            $rows[] = [
                'label' => __("admin.dashboard.platform.services.$service"),
                'state' => __('admin.dashboard.platform.'.($fake ? 'simulated' : 'connected')),
                'color' => $fake ? 'warning' : 'success',
            ];
        }

        $open = (int) app(Settings::class)->get(Settings::TELECONSULTATION_ENABLED) === 1;
        $rows[] = [
            'label' => __('admin.dashboard.platform.teleconsultation'),
            'state' => __('admin.dashboard.platform.'.($open ? 'open' : 'closed')),
            'color' => $open ? 'success' : 'gray',
        ];

        $failed = DB::table('failed_jobs')->count();
        $rows[] = [
            'label' => __('admin.dashboard.platform.jobs'),
            'state' => $failed === 0 ? __('admin.dashboard.platform.none') : (string) $failed,
            'color' => $failed === 0 ? 'success' : 'danger',
        ];

        return ['rows' => $rows];
    }
}
