<x-filament-widgets::widget>
    <x-filament::section :heading="__('admin.dashboard.activity.title')" :description="__('admin.dashboard.activity.help')">
        <dl class="nc-figures">
            @foreach ($figures as $figure)
                <div>
                    <dt>{{ $figure['label'] }}</dt>
                    <dd><span dir="ltr">{{ $figure['value'] }}</span></dd>
                    <dd class="nc-item-sub">{{ __('admin.dashboard.activity.before') }} <span dir="ltr">{{ $figure['before'] }}</span></dd>
                </div>
            @endforeach
        </dl>

        <h3 class="nc-chart-title">{{ __('admin.dashboard.activity.weeks') }}</h3>
        <div class="nc-chart" role="group" aria-label="{{ __('admin.dashboard.activity.weeks') }}">
            <div class="nc-chart-axis" aria-hidden="true"><span>{{ $scale }}</span><span>{{ $scale / 2 }}</span><span>0</span></div>
            <div class="nc-chart-plot">
                @foreach ($weeks as $week)
                    @php($label = trans_choice('admin.dashboard.activity.week', $week['count'], ['count' => $week['count'], 'date' => $week['label']]))
                    <div class="nc-chart-col" tabindex="0" role="img" aria-label="{{ $label }}">
                        <div class="nc-chart-track">
                            <div class="nc-chart-bar" style="height: {{ round($week['count'] * 100 / $scale, 1) }}%">
                                @if ($week['current'])<span class="nc-chart-value">{{ $week['count'] }}</span>@endif
                            </div>
                        </div>
                        <span class="nc-chart-label" dir="ltr">{{ $week['label'] }}</span>
                        <span class="nc-chart-tip" aria-hidden="true">{{ $label }}</span>
                    </div>
                @endforeach
            </div>
        </div>

        <details class="nc-chart-table">
            <summary class="nc-link">{{ __('admin.dashboard.activity.table') }}</summary>
            <table>
                <thead><tr><th scope="col">{{ __('admin.dashboard.activity.week_of') }}</th><th scope="col">{{ __('admin.dashboard.activity.completed') }}</th></tr></thead>
                <tbody>
                    @foreach ($weeks as $week)
                        <tr><th scope="row"><span dir="ltr">{{ $week['label'] }}</span></th><td>{{ $week['count'] }}</td></tr>
                    @endforeach
                </tbody>
            </table>
        </details>
    </x-filament::section>
</x-filament-widgets::widget>
