import { useMemo, useRef, useState, useEffect } from 'react';
import L from 'leaflet';
import 'leaflet/dist/leaflet.css';
import { Clock3, HeartHandshake, Info, LocateFixed, MapPin, PawPrint, Share2, UsersRound } from 'lucide-react';
import {
  getStrayMapPoints,
  SHENZHEN_MAP_BOUNDS,
  strayMapDistricts,
  strayMapPoints,
} from '../../features/petlive/strayMap';
import { petLiveProductAssets } from '../../features/petlive/productAssets';
import { showToast } from '../../utils/toast';

const filterOptions = [
  { id: 'all', labelKey: 'mapFilterAll' },
  { id: 'cat', labelKey: 'mapFilterCats' },
  { id: 'dog', labelKey: 'mapFilterDogs' },
  { id: 'urgent', labelKey: 'mapFilterUrgent' },
];

const statusMeta = {
  urgent: { labelKey: 'mapStatusUrgent', markerClass: 'is-urgent' },
  observed: { labelKey: 'mapStatusObserved', markerClass: 'is-observed' },
  care: { labelKey: 'mapStatusCarePoint', markerClass: 'is-care' },
};

function createPointIcon(point, selected) {
  const shell = document.createElement('span');
  shell.className = `petlive-stray-marker ${statusMeta[point.status].markerClass}${selected ? ' is-selected' : ''}`;
  shell.dataset.species = point.species;

  const glyph = document.createElement('span');
  glyph.className = 'material-icons-round petlive-stray-marker-glyph';
  glyph.setAttribute('aria-hidden', 'true');
  glyph.textContent = 'pets';

  const count = document.createElement('span');
  count.className = 'petlive-stray-marker-count petlive-data';
  count.textContent = String(point.animalCount);
  count.setAttribute('aria-hidden', 'true');

  shell.append(glyph, count);
  return L.divIcon({
    className: 'petlive-stray-marker-icon',
    html: shell,
    iconAnchor: [23, 48],
    iconSize: [46, 52],
    tooltipAnchor: [0, -42],
  });
}

function createDistrictIcon(label) {
  const text = document.createElement('span');
  text.textContent = label;
  return L.divIcon({
    className: 'petlive-map-district-label',
    html: text,
    iconAnchor: [42, 10],
    iconSize: [84, 20],
  });
}

function MapLegend({ t }) {
  return (
    <div aria-label={t('mapLegend')} className="flex flex-wrap items-center gap-x-3 gap-y-1.5 text-[10px] font-bold text-petlive-muted">
      {Object.entries(statusMeta).map(([status, meta]) => (
        <span className="inline-flex items-center gap-1.5" key={status}>
          <span aria-hidden className={`petlive-map-legend-dot ${meta.markerClass}`} />
          {t(meta.labelKey)}
        </span>
      ))}
    </div>
  );
}

function PointDetail({ point, t }) {
  const status = statusMeta[point.status];
  const speciesLabel = t(point.species === 'cat' ? 'cat' : 'dog');

  return (
    <div aria-live="polite" className="pt-5">
      <div className="flex items-start gap-3">
        <div className={`grid size-11 shrink-0 place-items-center rounded-petlive-surface petlive-map-detail-icon ${status.markerClass}`}>
          <PawPrint className="size-5" />
        </div>
        <div className="min-w-0 flex-1">
          <div className="flex flex-wrap items-center gap-2">
            <h3 className="text-base font-black tracking-tight">{t(point.nameKey)}</h3>
            <span className={`rounded-full px-2 py-1 text-[10px] font-black petlive-map-status ${status.markerClass}`}>{t(status.labelKey)}</span>
          </div>
          <p className="mt-1 flex items-center gap-1.5 text-xs text-petlive-muted">
            <MapPin className="size-3.5 shrink-0" />
            {t(point.areaKey)}
          </p>
        </div>
      </div>

      <p className="mt-4 text-sm leading-6 text-petlive-ink-2">{t(point.noteKey)}</p>

      <dl className="mt-4 grid grid-cols-3 divide-x divide-petlive-rule rounded-petlive-surface bg-petlive-paper-2 py-3 text-center">
        <div className="px-2">
          <dt className="text-[10px] font-bold text-petlive-muted">{t('mapAnimals')}</dt>
          <dd className="petlive-data mt-1 text-sm font-black">{point.animalCount} {speciesLabel}</dd>
        </div>
        <div className="px-2">
          <dt className="text-[10px] font-bold text-petlive-muted">{t('mapReports')}</dt>
          <dd className="petlive-data mt-1 text-sm font-black">{point.reports}</dd>
        </div>
        <div className="px-2">
          <dt className="text-[10px] font-bold text-petlive-muted">{t('mapVolunteers')}</dt>
          <dd className="petlive-data mt-1 text-sm font-black">{point.volunteers}</dd>
        </div>
      </dl>

      <p className="mt-3 flex items-center gap-1.5 text-[11px] font-bold text-petlive-muted">
        <Clock3 className="size-3.5" />
        {t('mapMinutesAgo', { count: point.minutesAgo })}
      </p>

      <div className="mt-4 grid grid-cols-[minmax(0,1fr)_48px] gap-2">
        <button className="petlive-control inline-flex min-h-12 cursor-pointer items-center justify-center gap-2 rounded-full bg-petlive-ink px-4 text-sm font-black text-petlive-paper-raised" onClick={() => showToast.success(t('mapHelpConfirmed', { name: t(point.nameKey) }))} type="button">
          <HeartHandshake className="size-4.5" />
          {t('mapOfferHelp')}
        </button>
        <button aria-label={t('mapSharePoint')} className="petlive-control grid size-12 cursor-pointer place-items-center rounded-full border border-petlive-rule bg-petlive-paper-raised text-petlive-ink" onClick={() => showToast.info(t('mapShareReady'))} type="button">
          <Share2 className="size-4.5" />
        </button>
      </div>
    </div>
  );
}

export default function StrayAnimalMap({ locale, t }) {
  const containerRef = useRef(null);
  const mapRef = useRef(null);
  const [filter, setFilter] = useState('all');
  const [selectedPointId, setSelectedPointId] = useState('futian-center-dog');
  const visiblePoints = useMemo(() => getStrayMapPoints(filter), [filter]);
  const selectedPoint = strayMapPoints.find(({ id }) => id === selectedPointId) || visiblePoints[0];

  useEffect(() => {
    if (!containerRef.current || mapRef.current) return undefined;

    const map = L.map(containerRef.current, {
      attributionControl: true,
      boxZoom: false,
      doubleClickZoom: false,
      maxBounds: [[22.34, 113.58], [22.96, 114.8]],
      maxBoundsViscosity: 0.88,
      maxZoom: 14,
      minZoom: 9,
      scrollWheelZoom: false,
      tapHold: false,
      zoomControl: false,
      zoomSnap: 0.25,
    });

    map.fitBounds(SHENZHEN_MAP_BOUNDS, { padding: [10, 10] });
    L.imageOverlay(petLiveProductAssets.community.shenzhenMap, SHENZHEN_MAP_BOUNDS, {
      alt: 'Stylized offline Shenzhen map',
      interactive: false,
    }).addTo(map);
    L.control.zoom({ position: 'bottomright' }).addTo(map);
    map.attributionControl.setPrefix('<a href="https://leafletjs.com/" target="_blank" rel="noreferrer">Leaflet</a>');
    mapRef.current = map;

    const frame = window.requestAnimationFrame(() => map.invalidateSize());
    return () => {
      window.cancelAnimationFrame(frame);
      mapRef.current = null;
      map.remove();
    };
  }, []);

  useEffect(() => {
    const map = mapRef.current;
    if (!map) return undefined;

    const districtLayer = L.layerGroup().addTo(map);
    strayMapDistricts.forEach((district) => {
      L.marker(district.position, {
        icon: createDistrictIcon(t(district.nameKey)),
        interactive: false,
        keyboard: false,
      }).addTo(districtLayer);
    });

    return () => districtLayer.remove();
  }, [locale, t]);

  useEffect(() => {
    const map = mapRef.current;
    if (!map) return undefined;

    const pointLayer = L.layerGroup().addTo(map);
    visiblePoints.forEach((point) => {
      const name = t(point.nameKey);
      const selected = point.id === selectedPointId;
      const marker = L.marker(point.position, {
        alt: t('mapPointAria', { name }),
        icon: createPointIcon(point, selected),
        keyboard: true,
        riseOnHover: true,
        title: name,
        zIndexOffset: selected ? 1000 : 0,
      }).addTo(pointLayer);

      marker.bindTooltip(name, {
        className: 'petlive-map-tooltip',
        direction: 'top',
        opacity: 1,
      });
      marker.on('click', () => {
        setSelectedPointId(point.id);
        map.panInside(point.position, { animate: true, padding: [64, 64] });
      });

      const markerElement = marker.getElement();
      markerElement?.setAttribute('aria-label', t('mapPointAria', { name }));
      markerElement?.setAttribute('aria-pressed', String(selected));
      markerElement?.setAttribute('role', 'button');
    });

    return () => pointLayer.remove();
  }, [locale, selectedPointId, t, visiblePoints]);

  const changeFilter = (nextFilter) => {
    const nextPoints = getStrayMapPoints(nextFilter);
    setFilter(nextFilter);
    if (!nextPoints.some(({ id }) => id === selectedPointId)) setSelectedPointId(nextPoints[0]?.id);
  };

  const resetView = () => {
    mapRef.current?.flyToBounds(SHENZHEN_MAP_BOUNDS, { duration: 0.65, padding: [10, 10] });
  };

  return (
    <section>
      <div className="pb-4">
        <div className="flex items-start justify-between gap-3">
          <div>
            <p className="text-[10px] font-black uppercase tracking-[0.18em] text-petlive-moss">{t('mapShenzhenEyebrow')}</p>
            <h2 className="mt-1.5 text-2xl font-black tracking-tight">{t('mapTitle')}</h2>
          </div>
          <span className="petlive-data inline-flex shrink-0 items-center gap-1.5 rounded-full bg-petlive-moss-soft px-3 py-2 text-xs font-black text-petlive-moss">
            <UsersRound className="size-3.5" />
            {t('mapPointsCount', { count: strayMapPoints.length })}
          </span>
        </div>
        <p className="mt-3 text-sm leading-6 text-petlive-muted">{t('mapBody')}</p>

        <div aria-label={t('mapFilters')} className="no-scrollbar -mx-1 mt-4 flex gap-2 overflow-x-auto px-1 pb-1" role="group">
          {filterOptions.map((option) => (
            <button aria-pressed={filter === option.id} className={`petlive-control min-h-10 shrink-0 cursor-pointer rounded-full px-4 text-xs font-black ${filter === option.id ? 'bg-petlive-ink text-petlive-paper-raised' : 'border border-petlive-rule bg-petlive-paper-2 text-petlive-ink-2'}`} key={option.id} onClick={() => changeFilter(option.id)} type="button">
              {t(option.labelKey)}
            </button>
          ))}
        </div>

        <div className="mt-3 flex items-center justify-between gap-3">
          <MapLegend t={t} />
          <span className="petlive-data shrink-0 text-[10px] font-black text-petlive-muted">{t('mapShowingCount', { count: visiblePoints.length })}</span>
        </div>
      </div>

      <div className="petlive-stray-map relative -mx-5 h-[22rem] border-y border-petlive-rule bg-[#dcebed]">
        <div aria-label={t('mapInteractiveLabel')} className="size-full" ref={containerRef} />
        <button aria-label={t('mapResetView')} className="petlive-control absolute right-3 top-3 z-[500] grid size-11 cursor-pointer place-items-center rounded-full border border-petlive-rule bg-petlive-paper-raised/95 text-petlive-ink shadow-petlive-raised backdrop-blur-sm" onClick={resetView} type="button">
          <LocateFixed className="size-4.5" />
        </button>
      </div>

      {selectedPoint ? <PointDetail point={selectedPoint} t={t} /> : null}

      <div className="-mx-5 mt-5 flex items-start gap-2 border-y border-petlive-rule bg-petlive-paper-2 px-5 py-4 text-[11px] leading-5 text-petlive-muted">
        <Info className="mt-0.5 size-3.5 shrink-0" />
        <p>{t('mapMockNotice')}</p>
      </div>
    </section>
  );
}
