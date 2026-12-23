<x-filament-widgets::widget>
    <x-filament::section :heading="__('admin.dashboard.platform.title')" :description="__('admin.dashboard.platform.help')">
        <div class="nc-list">
            @foreach ($rows as $row)
                <div class="nc-status-row">
                    <span>{{ $row['label'] }}</span>
                    <x-filament::badge :color="$row['color']">{{ $row['state'] }}</x-filament::badge>
                </div>
            @endforeach
        </div>
    </x-filament::section>
</x-filament-widgets::widget>
