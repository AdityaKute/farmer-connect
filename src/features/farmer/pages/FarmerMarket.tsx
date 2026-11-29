import { useEffect, useRef, useState } from 'react'
import { Icon } from '../../../components/AppIcons'
import { Badge, Card, EmptyState, ErrorState, SectionTitle, SkeletonBox } from '../../../components/ui'
import { useLocale, formatDate } from '../../../i18n/index.tsx'
import { apiRequest, ApiError, type PaginatedResult } from '../../../services/api'
import { usePageEntrance } from '../../../motion/useGsap'

interface MarketRate {
  id: string
  crop: string
  crop_en: string
  district: string
  taluka: string
  market_name: string
  unit: string
  min_price: number
  max_price: number
  avg_price: number
  change_pct: string
  verified: boolean
  updated_at: string
}

interface HistoryPoint {
  label: string
  price: number
}

const CROPS = ['सर्व', 'सोयाबीन', 'कांदा', 'बाजरी', 'गहू', 'टोमॅटो']
const DISTRICTS = ['सर्व', 'Ahmednagar', 'Nashik', 'Pune', 'Latur']
const TALUKAS: Record<string, string[]> = {
  सर्व: ['सर्व'],
  Ahmednagar: ['सर्व', 'Rahuri', 'Sangamner', 'Shrirampur', 'Nevasa'],
  Nashik: ['सर्व', 'Niphad', 'Lasalgaon'],
  Pune: ['सर्व', 'Baramati'],
  Latur: ['सर्व', 'Ausa'],
}

export function FarmerMarket() {
  const { locale, t } = useLocale()
  const scopeRef = useRef<HTMLDivElement>(null)

  const [crop, setCrop] = useState('सर्व')
  const [district, setDistrict] = useState('सर्व')
  const [taluka, setTaluka] = useState('सर्व')
  const [page, setPage] = useState(1)
  const [total, setTotal] = useState(0)
  const [items, setItems] = useState<MarketRate[]>([])
  const [loading, setLoading] = useState(true)
  const [error, setError] = useState('')

  const [selectedRate, setSelectedRate] = useState<MarketRate | null>(null)
  const [range, setRange] = useState<'7d' | '30d'>('7d')
  const [history, setHistory] = useState<HistoryPoint[]>([])

  const loadRates = async (targetPage: number) => {
    setLoading(true)
    setError('')
    try {
      const qs = new URLSearchParams({
        page: String(targetPage),
        page_size: '10',
      })
      if (crop !== 'सर्व') qs.set('crop', crop)
      if (district !== 'सर्व') qs.set('district', district)
      if (taluka !== 'सर्व') qs.set('taluka', taluka)

      const res = await apiRequest<PaginatedResult<MarketRate>>(`/api/market-prices?${qs}`)
      const list = Array.isArray(res?.items) ? res.items : []
      setItems(targetPage === 1 ? list : prev => [...prev, ...list])
      setPage(res?.page || targetPage)
      setTotal(res?.total || list.length)
      if (targetPage === 1) {
        setSelectedRate(list[0] || null)
      }
    } catch (err) {
      setError(err instanceof ApiError ? err.localized(locale) : t('बाजारभाव लोड करता आले नाहीत.', 'Unable to load market prices.'))
    } finally {
      setLoading(false)
    }
  }

  useEffect(() => {
    void loadRates(1)
  }, [crop, district, taluka])

  useEffect(() => {
    if (!selectedRate) return
    apiRequest<{ points: HistoryPoint[] }>(`/api/market-prices/history?id=${encodeURIComponent(selectedRate.id)}&range=${range}`)
      .then(res => setHistory(Array.isArray(res?.points) ? res.points : []))
      .catch(() => setHistory([]))
  }, [selectedRate, range])

  usePageEntrance(scopeRef, [loading])

  const maxHistory = Math.max(1, ...history.map(h => h.price))
  const talukaList = TALUKAS[district] || ['सर्व']

  return (
    <div ref={scopeRef} className="content">
      <div className="page-heading" data-fc-enter>
        <div>
          <p className="eyebrow">{t('थेट मंडी दर', 'Live Mandi Prices')}</p>
          <h1>{t('बाजार भाव', 'Market Prices')}</h1>
        </div>
        <div className="filter-row">
          <select
            className="select-btn"
            aria-label={t('जिल्हा निवडा', 'Select District')}
            value={district}
            onChange={e => {
              setDistrict(e.target.value)
              setTaluka('सर्व')
            }}
          >
            {DISTRICTS.map(d => (
              <option key={d} value={d}>{d === 'सर्व' ? t('सर्व जिल्हे', 'All Districts') : d}</option>
            ))}
          </select>
          <select
            className="select-btn"
            aria-label={t('तालुका निवडा', 'Select Taluka')}
            value={taluka}
            onChange={e => setTaluka(e.target.value)}
          >
            {talukaList.map(tl => (
              <option key={tl} value={tl}>{tl === 'सर्व' ? t('सर्व तालुके', 'All Talukas') : tl}</option>
            ))}
          </select>
        </div>
      </div>

      <div className="chips" data-fc-enter>
        {CROPS.map(item => (
          <button
            type="button"
            key={item}
            className={crop === item ? 'active' : ''}
            onClick={() => setCrop(item)}
          >
            {item === 'सर्व' ? t('सर्व', 'All') : item}
          </button>
        ))}
      </div>

      {loading ? (
        <div style={{ display: 'grid', gap: 16 }}>
          <SkeletonBox height={120} />
          <SkeletonBox height={220} />
        </div>
      ) : error ? (
        <ErrorState message={error} onRetry={() => void loadRates(1)} />
      ) : items.length === 0 ? (
        <EmptyState
          icon={<Icon name="market" size={28} />}
          title={t('बाजारभाव उपलब्ध नाहीत', 'No market prices found')}
          body={t('फिल्टर बदलून पुन्हा पहा.', 'Try changing your crop, district or taluka filter.')}
        />
      ) : (
        <>
          {selectedRate && (
            <Card className="price-hero" data-fc-enter>
              <div>
                <span>
                  {selectedRate.market_name} · {selectedRate.taluka}, {selectedRate.district} ·{' '}
                  {formatDate(selectedRate.updated_at, locale, { dateStyle: 'medium', timeStyle: 'short' })}
                </span>
                <strong>₹{selectedRate.avg_price.toLocaleString('en-IN')}</strong>
                <small>{selectedRate.crop} · {t('प्रति क्विंटल', 'per quintal')}</small>
              </div>
              <div className="range">
                <div><span>{t('किमान', 'Min')}</span><b>₹{selectedRate.min_price.toLocaleString('en-IN')}</b></div>
                <div><span>{t('कमाल', 'Max')}</span><b>₹{selectedRate.max_price.toLocaleString('en-IN')}</b></div>
                <Badge tone={selectedRate.change_pct.startsWith('-') ? 'red' : 'green'}>
                  {selectedRate.change_pct}
                </Badge>
              </div>
            </Card>
          )}

          <div className="dashboard-grid" data-fc-enter>
            <Card>
              <SectionTitle
                title={t('भाव कल', 'Price History')}
                action={range === '7d' ? t('३० दिवस पहा', 'Switch 30d') : t('७ दिवस पहा', 'Switch 7d')}
                onAction={() => setRange(r => (r === '7d' ? '30d' : '7d'))}
              />
              <div className="chart">
                <div className="bars">
                  {history.map(point => {
                    const pct = Math.max(18, Math.round((point.price / maxHistory) * 90))
                    return (
                      <div className="bar-wrap" key={point.label}>
                        <div className="bar" style={{ height: `${pct}%` }} title={`₹${point.price}`} />
                        <span>{point.label}</span>
                      </div>
                    )
                  })}
                </div>
              </div>
            </Card>

            <Card>
              <SectionTitle title={t('बाजार सूची', 'Market Rates')} />
              {items.map((row, idx) => (
                <button
                  type="button"
                  key={row.id}
                  className="compare-row"
                  style={{
                    width: '100%',
                    background: selectedRate?.id === row.id ? 'var(--green-50)' : 'transparent',
                    borderLeft: 0,
                    borderRight: 0,
                    borderTop: 0,
                    textAlign: 'left',
                    padding: '6px 8px',
                    borderRadius: 8,
                  }}
                  onClick={() => setSelectedRate(row)}
                >
                  <span className="rank">{idx + 1}</span>
                  <div>
                    <b>{locale === 'en' && row.crop_en ? `${row.crop} (${row.crop_en})` : row.crop}</b>
                    <small>{row.market_name} · {row.taluka}, {row.district}</small>
                  </div>
                  <strong>₹{row.avg_price.toLocaleString('en-IN')}</strong>
                  <Badge tone={row.change_pct.startsWith('-') ? 'red' : 'green'}>{row.change_pct}</Badge>
                </button>
              ))}
              {items.length < total && (
                <button
                  type="button"
                  className="secondary-btn"
                  style={{ width: '100%', marginTop: 12 }}
                  onClick={() => void loadRates(page + 1)}
                >
                  {t('अधिक पहा', 'Load More')}
                </button>
              )}
            </Card>
          </div>
        </>
      )}
    </div>
  )
}
