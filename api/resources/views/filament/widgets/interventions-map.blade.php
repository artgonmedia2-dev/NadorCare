@assets
    {{-- Leaflet 1.9.4, avec l'empreinte publiée par l'éditeur : un fichier modifié est refusé par le navigateur. --}}
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/leaflet@1.9.4/dist/leaflet.css" integrity="sha256-p4NxAoJBhIIN+hmNHrzRCf9tD/miZyoHS5obTRR9BMY=" crossorigin="anonymous">
    <script src="https://cdn.jsdelivr.net/npm/leaflet@1.9.4/dist/leaflet.js" integrity="sha256-20nQCchB9co0qIjJZRGuk2/Z9VM+kNiyxNV1lvTlZBo=" crossorigin="anonymous"></script>
@endassets
<x-filament-widgets::widget>
    <x-filament::section :heading="__('admin.dashboard.map.title')" :description="__('admin.dashboard.map.help')">
        <div
            wire:ignore
            x-data="{
                points: @js($points),
                layer: null,
                map: null,
                timer: null,
                init() {
                    if (! window.L) { return }
                    this.map = L.map(this.$refs.map, { scrollWheelZoom: false }).setView([35.1688, -2.9335], 13)
                    L.tileLayer(@js($tileUrl), { maxZoom: 19, attribution: '&copy; <a href=&quot;https://www.openstreetmap.org/copyright&quot;>OpenStreetMap contributors</a>' }).addTo(this.map)
                    this.layer = L.layerGroup().addTo(this.map)
                    this.draw()
                    if (this.points.length) {
                        this.map.fitBounds(this.points.map((p) => [p.latitude, p.longitude]), { padding: [40, 40], maxZoom: 15 })
                    }
                    this.timer = setInterval(async () => { this.points = await $wire.points(); this.draw() }, 30000)
                },
                destroy() { clearInterval(this.timer); this.map?.remove() },
                draw() {
                    this.layer.clearLayers()
                    this.points.forEach((p) => {
                        const box = document.createElement('div')
                        const title = document.createElement('strong')
                        title.textContent = p.title
                        const detail = document.createElement('div')
                        detail.textContent = p.detail
                        box.append(title, detail)
                        L.marker([p.latitude, p.longitude], {
                            icon: L.divIcon({ className: 'nc-pin nc-pin-' + p.kind, iconSize: [22, 22] }),
                            title: p.title + ' · ' + p.detail,
                            alt: p.title + ' · ' + p.detail,
                            zIndexOffset: p.kind === 'caregiver' ? 1000 : 0,
                        }).bindPopup(box).addTo(this.layer)
                    })
                },
            }"
        >
            <div x-ref="map" class="nc-map" dir="ltr"></div>
            <p class="nc-empty nc-map-note" x-show="points.length === 0" x-cloak>{{ __('admin.dashboard.map.empty') }}</p>
            <div class="nc-legend nc-map-note">
                <span><i class="nc-pin-assigned"></i>{{ __('admin.dashboard.map.assigned') }}</span>
                <span><i class="nc-pin-en_route"></i>{{ __('admin.dashboard.map.expected') }}</span>
                <span><i class="nc-pin-in_progress"></i>{{ __('admin.dashboard.map.in_progress') }}</span>
                <span><i class="nc-pin-caregiver"></i>{{ __('admin.dashboard.map.caregiver') }}</span>
            </div>
        </div>
    </x-filament::section>
</x-filament-widgets::widget>
