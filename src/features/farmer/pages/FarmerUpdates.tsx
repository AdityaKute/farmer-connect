import { useEffect, useRef, useState } from 'react'
import { useSearchParams } from 'react-router-dom'
import { Icon } from '../../../components/AppIcons'
import { Badge, Card, EmptyState, ErrorState, SkeletonBox } from '../../../components/ui'
import { formatDate, useLocale } from '../../../i18n/index.tsx'
import { apiRequest, ApiError, type PaginatedResult } from '../../../services/api'
import { usePageEntrance } from '../../../motion/useGsap'

interface UpdateRow {
  id: string
  category: string
  tone: 'red' | 'amber' | 'blue' | 'green' | 'gray'
  title: string
  summary: string
  location: string
  urgent: boolean
  published_at: string
}

const CATEGORIES = ['सर्व', 'हवामान', 'रोग व कीड', 'पाणी', 'निविष्ठा', 'बाजारभाव', 'योजना']

export function FarmerUpdates() {
  const { locale, t } = useLocale()
  const [searchParams, setSearchParams] = useSearchParams()
  const scopeRef = useRef<HTMLDivElement>(null)

  const [category, setCategory] = useState('सर्व')
  const [query, setQuery] = useState('')
  const [items, setItems] = useState<UpdateRow[]>([])
  const [page, setPage] = useState(1)
  const [total, setTotal] = useState(0)
  const [loading, setLoading] = useState(true)
  const [error, setError] = useState('')
  const [detail, setDetail] = useState<UpdateRow | null>(null)

  const openDetail = async (id: string) => {
    try {
      const row = await apiRequest<UpdateRow>(`/api/farmer/updates/${encodeURIComponent(id)}`)
      setDetail(row)
    } catch {
      const found = items.find(i => i.id === id)
      if (found) setDetail(found)
    }
  }

  const loadUpdates = async (targetPage: number) => {
    setLoading(true)
    setError('')
    try {
      const qs = new URLSearchParams({
        page: String(targetPage),
        page_size: '10',
      })
      if (category !== 'सर्व') qs.set('category', category)
      if (query.trim()) qs.set('q', query.trim())
      const res = await apiRequest<PaginatedResult<UpdateRow>>(`/api/farmer/updates?${qs}`)
      const list = Array.isArray(res?.items) ? res.items : []
      setItems(targetPage === 1 ? list : prev => [...prev, ...list])
      setPage(res?.page || targetPage)
      setTotal(res?.total || list.length)
    } catch (err) {
      setError(err instanceof ApiError ? err.localized(locale) : t('बातम्या लोड करता आल्या नाहीत.', 'Unable to fetch updates.'))
    } finally {
      setLoading(false)
    }
  }

  useEffect(() => {
    const deepId = searchParams.get('id')
    if (deepId) void openDetail(deepId)
  }, [searchParams])

  useEffect(() => {
    const timer = window.setTimeout(() => void loadUpdates(1), 200)
    return () => window.clearTimeout(timer)
  }, [category, query])

  useEffect(() => {
    if (!detail) return
    const onKey = (e: KeyboardEvent) => {
      if (e.key === 'Escape') {
        setDetail(null)
        setSearchParams({})
      }
    }
    window.addEventListener('keydown', onKey)
    return () => window.removeEventListener('keydown', onKey)
  }, [detail, setSearchParams])

  usePageEntrance(scopeRef, [loading])

  return (
    <div ref={scopeRef} className="content">
      <div className="page-heading" data-fc-enter>
        <div>
          <p className="eyebrow">{t('स्थानिक आणि सत्यापित', 'Verified Agronomic Updates')}</p>
          <h1>{t('कृषी अपडेट्स', 'Agricultural Updates')}</h1>
        </div>
        <label className="search-box">
          <Icon name="search" size={18} />
          <input
            value={query}
            onChange={e => setQuery(e.target.value)}
            placeholder={t('अपडेट शोधा...', 'Search updates...')}
          />
        </label>
      </div>

      <div className="chips" data-fc-enter>
        {CATEGORIES.map(item => (
          <button
            type="button"
            key={item}
            className={category === item ? 'active' : ''}
            onClick={() => setCategory(item)}
          >
            {item === 'सर्व' ? t('सर्व', 'All') : item}
          </button>
        ))}
      </div>

      {loading ? (
        <div style={{ display: 'grid', gap: 12 }}>
          <SkeletonBox height={120} />
          <SkeletonBox height={120} />
          <SkeletonBox height={120} />
        </div>
      ) : error ? (
        <ErrorState message={error} onRetry={() => void loadUpdates(1)} />
      ) : items.length === 0 ? (
        <EmptyState
          icon={<Icon name="updates" size={28} />}
          title={t('कोणतीही बातमी आढळली नाही', 'No updates found')}
        />
      ) : (
        <div className="feed" data-fc-enter>
          {items.map(item => (
            <Card className="feed-card" key={item.id}>
              <div className={`feed-visual visual-${item.tone === 'red' ? 'red' : item.tone === 'amber' ? 'amber' : item.tone === 'blue' ? 'blue' : 'green'}`}>
                <Icon name={item.urgent ? 'alert' : 'updates'} size={28} />
              </div>
              <div className="feed-body">
                <div>
                  <Badge tone={item.tone || 'green'}>{item.category}</Badge>
                  {item.urgent && <Badge tone="red">{t('तातडीचे', 'Urgent')}</Badge>}
                </div>
                <h3>{item.title}</h3>
                <p>{item.summary}</p>
                <div className="feed-meta">
                  <span>
                    <Icon name="pin" size={15} /> {item.location} ·{' '}
                    {formatDate(item.published_at, locale, { dateStyle: 'medium' })}
                  </span>
                  <button type="button" onClick={() => void openDetail(item.id)}>
                    {t('पूर्ण वाचा', 'Read more')} <Icon name="chevron" size={14} />
                  </button>
                </div>
              </div>
            </Card>
          ))}
          {items.length < total && (
            <button
              type="button"
              className="secondary-btn"
              onClick={() => void loadUpdates(page + 1)}
            >
              {t('अधिक पहा', 'Load More')}
            </button>
          )}
        </div>
      )}

      {detail && (
        <div
          className="modal-backdrop"
          onMouseDown={e => {
            if (e.target === e.currentTarget) {
              setDetail(null)
              setSearchParams({})
            }
          }}
        >
          <section className="modal-card" role="dialog" aria-modal="true">
            <div className="modal-head">
              <h2>{detail.title}</h2>
              <button
                type="button"
                onClick={() => {
                  setDetail(null)
                  setSearchParams({})
                }}
                aria-label={t('बंद करा', 'Close')}
              >
                <Icon name="close" />
              </button>
            </div>
            <Badge tone={detail.tone || 'green'}>{detail.category}</Badge>
            <p style={{ marginTop: 14, lineHeight: 1.7 }}>{detail.summary}</p>
            <p className="muted" style={{ marginTop: 12 }}>
              <Icon name="pin" size={15} /> {detail.location} ·{' '}
              {formatDate(detail.published_at, locale, { dateStyle: 'long' })}
            </p>
          </section>
        </div>
      )}
    </div>
  )
}
