import { useEffect, useRef, useState } from 'react'
import { useNavigate } from 'react-router-dom'
import { Icon } from '../../../components/AppIcons'
import { Badge, Card, ErrorState, SectionTitle, SkeletonBox } from '../../../components/ui'
import { useAuth } from '../../../auth/AuthContext'
import { useLocale } from '../../../i18n/index.tsx'
import { apiRequest, ApiError } from '../../../services/api'
import { useCountUpValue, usePageEntrance } from '../../../motion/useGsap'

interface MarketHighlight {
  id: string
  crop: string
  crop_en: string
  market_name: string
  avg_price: number
  change_pct: string
}

interface UpdatePreview {
  id: string
  category: string
  tone: 'red' | 'amber' | 'blue' | 'green' | 'gray'
  title: string
  summary: string
  location: string
  urgent: boolean
}

interface DashboardPayload {
  farmer: string
  district: string
  taluka: string
  village: string
  weatherConfigured: boolean
  marketPrices: MarketHighlight[]
  recentUpdates: UpdatePreview[]
}

interface WeatherPayload {
  configured: boolean
  location?: string
  condition?: string
  temperature?: number
  rainChance?: number
  humidity?: number
  wind?: string
  advisory?: string
}

const VILLAGE_OPTIONS = [
  { district: 'Ahmednagar', taluka: 'Rahuri', village: 'राहुरी' },
  { district: 'Ahmednagar', taluka: 'Sangamner', village: 'संगमनेर' },
  { district: 'Ahmednagar', taluka: 'Shrirampur', village: 'श्रीरामपूर' },
  { district: 'Ahmednagar', taluka: 'Nevasa', village: 'नेवासा' },
]

export function FarmerDashboard() {
  const { user, updateProfile } = useAuth()
  const { locale, t } = useLocale()
  const navigate = useNavigate()
  const scopeRef = useRef<HTMLDivElement>(null)

  const [data, setData] = useState<DashboardPayload | null>(null)
  const [weather, setWeather] = useState<WeatherPayload | null>(null)
  const [weatherUnconfigured, setWeatherUnconfigured] = useState(false)
  const [locationOpen, setLocationOpen] = useState(false)
  const [loading, setLoading] = useState(true)
  const [error, setError] = useState('')

  const loadDashboard = async () => {
    setLoading(true)
    setError('')
    try {
      const payload = await apiRequest<DashboardPayload>('/api/farmer/dashboard')
      setData(payload)
      try {
        const w = await apiRequest<WeatherPayload>(
          `/api/weather/current?location=${encodeURIComponent(payload.district || 'Ahmednagar')}`,
        )
        setWeather(w)
        setWeatherUnconfigured(false)
      } catch (wErr) {
        if (wErr instanceof ApiError && wErr.code === 'WEATHER_NOT_CONFIGURED') {
          setWeatherUnconfigured(true)
          setWeather(null)
        }
      }
    } catch (err) {
      setError(err instanceof ApiError ? err.localized(locale) : t('माहिती लोड करता आली नाही.', 'Failed to load dashboard.'))
    } finally {
      setLoading(false)
    }
  }

  useEffect(() => {
    void loadDashboard()
  }, [])

  useEffect(() => {
    if (!locationOpen) return
    const onKey = (e: KeyboardEvent) => {
      if (e.key === 'Escape') setLocationOpen(false)
    }
    window.addEventListener('keydown', onKey)
    return () => window.removeEventListener('keydown', onKey)
  }, [locationOpen])

  usePageEntrance(scopeRef, [loading])

  const tempVal = useCountUpValue(weather?.temperature ?? 0)
  const rainVal = useCountUpValue(weather?.rainChance ?? 0)
  const firstName = (data?.farmer || user?.name || '').split(' ')[0] || t('शेतकरी', 'Farmer')

  const selectLocation = async (opt: (typeof VILLAGE_OPTIONS)[number]) => {
    setLocationOpen(false)
    try {
      await updateProfile({ district: opt.district, taluka: opt.taluka, village: opt.village })
      await loadDashboard()
    } catch {
      // ignore cleanly
    }
  }

  return (
    <div ref={scopeRef} className="content">
      <div className="welcome-row" data-fc-enter>
        <div>
          <p className="eyebrow">{t('शेतकरी मुख्यपृष्ठ', 'Farmer Home')}</p>
          <h1>{t(`नमस्कार, ${firstName}!`, `Hello, ${firstName}!`)}</h1>
          <p className="muted">
            <Icon name="pin" size={16} />{' '}
            {[data?.village, data?.taluka, data?.district].filter(Boolean).join(', ') || 'Rahuri, Ahmednagar'}
          </p>
        </div>
        <button className="location-pill" type="button" onClick={() => setLocationOpen(true)}>
          <Icon name="pin" size={17} /> {data?.village || data?.taluka || t('माझे गाव', 'My Village')} <Icon name="chevron" size={14} />
        </button>
      </div>

      {loading ? (
        <div style={{ display: 'grid', gap: 16 }}>
          <SkeletonBox height={110} />
          <div className="quick-grid">
            <SkeletonBox height={72} />
            <SkeletonBox height={72} />
            <SkeletonBox height={72} />
            <SkeletonBox height={72} />
          </div>
          <SkeletonBox height={220} />
        </div>
      ) : error ? (
        <ErrorState message={error} onRetry={() => void loadDashboard()} />
      ) : (
        <>
          <Card className="weather-card" data-fc-enter>
            {!weatherUnconfigured && weather?.configured ? (
              <>
                <div className="weather-now">
                  <div className="weather-icon"><Icon name="cloud" size={32} /></div>
                  <div>
                    <p>{t('आजचे हवामान', "Today's Weather")} · {weather.location}</p>
                    <strong>{tempVal}°</strong>
                    <span>{weather.condition}</span>
                  </div>
                </div>
                <div className="weather-grid">
                  <div><span>{t('पावसाची शक्यता', 'Rain Chance')}</span><b>{rainVal}%</b></div>
                  <div><span>{t('आर्द्रता', 'Humidity')}</span><b>{weather.humidity ?? 0}%</b></div>
                  <div><span>{t('वारा', 'Wind')}</span><b>{weather.wind ?? '—'}</b></div>
                </div>
                {weather.advisory && (
                  <div className="weather-note">
                    <Icon name="alert" size={18} />
                    <span>{weather.advisory}</span>
                  </div>
                )}
              </>
            ) : (
              <div style={{ display: 'flex', alignItems: 'center', gap: 14, width: '100%' }}>
                <div className="weather-icon"><Icon name="cloud" size={28} /></div>
                <div>
                  <strong style={{ fontSize: 16 }}>
                    {t('हवामान सेवा अद्याप कॉन्फिगर केलेली नाही', 'Weather service not configured')}
                  </strong>
                  <p style={{ fontSize: 13, color: 'rgba(255,255,255,0.85)', marginTop: 4 }}>
                    {t(
                      'सर्व्हरवर WEATHER_API_KEY सेट केल्यानंतर थेट हवामान आणि पावसाचा अंदाज उपलब्ध होईल.',
                      'Set WEATHER_API_KEY on the backend server to unlock live local forecasts.',
                    )}
                  </p>
                </div>
              </div>
            )}
          </Card>

          <div className="quick-grid" data-fc-enter>
            {[
              ['market', t('बाजार भाव', 'Market Prices'), t('आजचे दर पहा', "Today's prices"), 'mint', '/farmer/market'],
              ['ai', t('शेत AI', 'Farm AI'), t('पीक सल्ला विचारा', 'Ask crop advice'), 'purple', '/farmer/ai'],
              ['tasks', t('शेतकरी मतदान', 'Polls'), t('मत नोंदवा', 'Cast your vote'), 'blue', '/farmer/polls'],
              ['scheme', t('मदत निधी', 'Relief Fund'), t('सहकार्य करा', 'Contribute'), 'amber', '/farmer/fundraising'],
            ].map(([icon, title, sub, color, to]) => (
              <button className="quick-card" key={title} type="button" onClick={() => navigate(to)}>
                <span className={`quick-icon ${color}`}><Icon name={icon as never} /></span>
                <span><b>{title}</b><small>{sub}</small></span>
                <Icon name="chevron" size={16} />
              </button>
            ))}
          </div>

          <div className="dashboard-grid" data-fc-enter>
            <div>
              <SectionTitle
                title={t('प्रमुख बाजार भाव', 'Top Market Prices')}
                action={t('सर्व बाजार', 'All markets')}
                onAction={() => navigate('/farmer/market')}
              />
              <Card className="market-list">
                {(data?.marketPrices || []).map((item, i) => (
                  <button
                    type="button"
                    key={item.id}
                    className="market-row"
                    style={{ width: '100%', background: 'transparent', borderLeft: 0, borderRight: 0, borderTop: 0, textAlign: 'left' }}
                    onClick={() => navigate('/farmer/market')}
                  >
                    <div className={`crop crop-${i % 3}`}><Icon name="seed" /></div>
                    <div className="market-name">
                      <b>{locale === 'en' && item.crop_en ? `${item.crop} (${item.crop_en})` : item.crop}</b>
                      <span>{item.market_name}</span>
                    </div>
                    <div className="market-price">
                      <b>₹{item.avg_price.toLocaleString('en-IN')}</b>
                      <span className={item.change_pct.startsWith('-') ? 'down' : 'up'}>{item.change_pct}</span>
                    </div>
                  </button>
                ))}
              </Card>
            </div>

            <div>
              <SectionTitle
                title={t('ताज्या कृषी बातम्या', 'Latest Updates')}
                action={t('सर्व अपडेट्स', 'See all')}
                onAction={() => navigate('/farmer/updates')}
              />
              <div style={{ display: 'grid', gap: 12 }}>
                {(data?.recentUpdates || []).map(u => (
                  <Card
                    key={u.id}
                    className={`update-card${u.urgent ? ' urgent' : ''}`}
                    style={{ cursor: 'pointer' }}
                    onClick={() => navigate(`/farmer/updates?id=${encodeURIComponent(u.id)}`)}
                  >
                    <div className="update-top">
                      <Badge tone={u.tone || 'blue'}>{u.category}</Badge>
                      <span>{u.location}</span>
                    </div>
                    <h3>{u.title}</h3>
                    <p>{u.summary}</p>
                  </Card>
                ))}
              </div>
            </div>
          </div>
        </>
      )}

      {locationOpen && (
        <div
          className="modal-backdrop"
          onMouseDown={e => {
            if (e.target === e.currentTarget) setLocationOpen(false)
          }}
        >
          <section className="modal-card" role="dialog" aria-modal="true">
            <div className="modal-head">
              <h2>{t('माझे गाव / तालुका निवडा', 'Select Village / Taluka')}</h2>
              <button type="button" onClick={() => setLocationOpen(false)} aria-label={t('बंद करा', 'Close')}>
                <Icon name="close" />
              </button>
            </div>
            <div className="location-options">
              {VILLAGE_OPTIONS.map(opt => (
                <button
                  key={opt.taluka}
                  type="button"
                  className={data?.taluka === opt.taluka ? 'selected' : ''}
                  onClick={() => void selectLocation(opt)}
                >
                  {opt.village}, {opt.taluka} ({opt.district})
                </button>
              ))}
            </div>
          </section>
        </div>
      )}
    </div>
  )
}
