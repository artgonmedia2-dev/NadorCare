<?php

namespace App\Filament\Resources\Professionals\Pages;

use App\Filament\Resources\Professionals\ProfessionalResource;
use App\Models\Professional;
use App\Services\Planning\TeamWeek;
use App\Support\Translated;
use Filament\Infolists\Components\TextEntry;
use Filament\Resources\Pages\ViewRecord;
use Filament\Schemas\Components\Section;
use Filament\Schemas\Schema;
use Illuminate\Support\Str;

/**
 * Fiche d'un professionnel : identité, profession, état du dossier, puis ses justificatifs.
 */
class ViewProfessional extends ViewRecord
{
    protected static string $resource = ProfessionalResource::class;

    /** Le nom du soignant : on sait de qui il s'agit sans lire la fiche. */
    public function getTitle(): string
    {
        return $this->getRecord()->user->name ?? Str::ucfirst(__('admin.professionals.label'));
    }

    protected function getHeaderActions(): array
    {
        return ProfessionalResource::fileActions();
    }

    public function infolist(Schema $schema): Schema
    {
        return $schema->components([
            Section::make(Str::ucfirst(__('admin.professionals.label')))
                ->columns(2)
                ->schema([
                    TextEntry::make('user.name')
                        ->label(__('admin.professionals.name'))
                        ->placeholder('—'),
                    TextEntry::make('user.phone')
                        ->label(__('admin.professionals.phone')),
                    TextEntry::make('category')
                        ->label(__('admin.professionals.category'))
                        ->state(fn (Professional $record) => Translated::pick($record->category->name)),
                    TextEntry::make('verification_status')
                        ->label(__('admin.professionals.status'))
                        ->badge()
                        ->state(fn (Professional $record) => ProfessionalResource::statusOptions()[$record->verification_status->value])
                        ->color(fn (Professional $record) => ProfessionalResource::statusColor($record->verification_status)),
                    TextEntry::make('license_number')
                        ->label(__('admin.professionals.license_number'))
                        ->placeholder('—'),
                    TextEntry::make('order_number')
                        ->label(__('admin.professionals.order_number'))
                        ->placeholder('—'),
                    TextEntry::make('invited_at')
                        ->label(__('admin.professionals.invited_at'))
                        ->dateTime('d/m/Y H:i', (string) config('nadorcare.timezone'))
                        ->placeholder(__('admin.professionals.not_invited')),
                    TextEntry::make('suspension_reason')
                        ->label(__('admin.professionals.reason'))
                        ->placeholder('—')
                        ->columnSpanFull(),
                ]),
            // Planning fixé par la coordination (action « Planning » en haut de la fiche).
            Section::make(__('admin.planning.title'))
                ->columns(2)
                ->schema([
                    TextEntry::make('planning_zones')
                        ->label(__('admin.planning.zones'))
                        ->state(fn (Professional $record) => $record->zones()->orderBy('sort')->get(['zones.id', 'zones.name'])
                            ->map(fn ($zone) => Translated::pick($zone->name))->all())
                        ->badge()
                        ->placeholder(__('admin.planning.none')),
                    TextEntry::make('planning_week')
                        ->label(__('admin.planning.week'))
                        ->state(fn (Professional $record) => TeamWeek::describe(TeamWeek::slotsOf($record->id)))
                        ->listWithLineBreaks()
                        ->placeholder(__('admin.planning.none')),
                ]),
        ]);
    }
}
