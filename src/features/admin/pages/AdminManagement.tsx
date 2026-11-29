import { useEffect, useRef, useState, type FormEvent } from 'react'
import { Icon } from '../../../components/AppIcons'
import { Badge, Card, ConfirmDialog, EmptyState, ErrorState, SkeletonBox } from '../../../components/ui'
import { useLocale } from '../../../i18n/index.tsx'
import { apiRequest, ApiError, type PaginatedResult } from '../../../services/api'
import { usePageEntrance } from '../../../motion/useGsap'

interface AdminUserRow {
  id: string
  name: string
  mobile: string
  role: string
  district?: string
  taluka?: string
  status: string
  status_reason?: string
}

interface AdminReportRow {
  id: string
  report_type: string
  title: string
  location: string
  status: string
  average_price?: number
}

interface MarketRow {
  id: string
  crop: string
  crop_en: string
  district: string
  taluka: string
  market_name: string
  min_price: number
  max_price: number
  avg_price: number
}

interface ContentRow {
  id: string
  category: string
  tone: string
  title: string
  summary: string
  location: string
  urgent: boolean
  published: boolean
}

interface AdminPollRow {
  id: string
  question: string
  district: string
  closed: boolean
  totalVotes: number
}

const TITLES: Record<string, { mr: string; en: string }> = {
  users: { mr: 'शेतकरी व खाते व्यवस्थापन', en: 'User Management' },
  reports: { mr: 'अहवाल मंजुरी', en: 'Report Approvals' },
  markets: { mr: 'बाजार भाव व्यवस्थापन', en: 'Market Rate Entries' },
  content: { mr: 'माहिती व घोषणा व्यवस्थापन', en: 'Content & Announcements' },
  settings: { mr: 'प्रणाली सेटिंग्ज', en: 'System Settings' },
}

export function AdminManagement({ page }: { page: string }) {
  const { locale, t } = useLocale()
  const scopeRef = useRef<HTMLDivElement>(null)

  const [query, setQuery] = useState('')
  const [statusFilter, setStatusFilter] = useState('ALL')
  const [pageNumber, setPageNumber] = useState(1)
  const [total, setTotal] = useState(0)
  const [loading, setLoading] = useState(false)
  const [error, setError] = useState('')
  const [message, setMessage] = useState('')

  const [users, setUsers] = useState<AdminUserRow[]>([])
  const [viewUser, setViewUser] = useState<AdminUserRow | null>(null)
  const [userToggleConfirm, setUserToggleConfirm] = useState<AdminUserRow | null>(null)

  const [reports, setReports] = useState<AdminReportRow[]>([])
  const [rejectTarget, setRejectTarget] = useState<string | null>(null)
  const [rejectReason, setRejectReason] = useState('')

  const [markets, setMarkets] = useState<MarketRow[]>([])
  const [marketModal, setMarketModal] = useState<MarketRow | 'new' | null>(null)
  const [marketDeleteId, setMarketDeleteId] = useState<string | null>(null)
  const [marketForm, setMarketForm] = useState({
    crop: 'सोयाबीन',
    cropEn: 'Soybean',
    district: 'Ahmednagar',
    taluka: 'Rahuri',
    marketName: 'राहुरी APMC',
    minPrice: '4500',
    maxPrice: '5000',
    avgPrice: '4860',
  })

  const [contents, setContents] = useState<ContentRow[]>([])
  const [contentModal, setContentModal] = useState<ContentRow | 'new' | null>(null)
  const [contentDeleteId, setContentDeleteId] = useState<string | null>(null)
  const [contentUnpublishTarget, setContentUnpublishTarget] = useState<ContentRow | null>(null)
  const [contentForm, setContentForm] = useState({
    title: '',
    category: 'योजना',
    tone: 'green',
    summary: '',
    location: 'अहमदनगर',
    urgent: false,
    published: true,
  })

  const [polls, setPolls] = useState<AdminPollRow[]>([])
  const [pollModalOpen, setPollModalOpen] = useState(false)
  const [pollCloseTarget, setPollCloseTarget] = useState<AdminPollRow | null>(null)
  const [pollForm, setPollForm] = useState({
    question: '',
    district: 'Ahmednagar',
    optionsText: '',
  })

  const [settingsForm, setSettingsForm] = useState({
    maintenanceMode: false,
    otpExpiryMinutes: 5,
    supportHours: '8am–8pm',
    defaultLanguage: 'mr',
    maxUploadMb: 5,
  })

  const loadData = async (p = pageNumber) => {
    setLoading(true)
    setError('')
    try {
      if (page === 'users') {
        const qs = new URLSearchParams({ page: String(p), page_size: '15' })
        if (query.trim()) qs.set('q', query.trim())
        if (statusFilter !== 'ALL') qs.set('status', statusFilter)
        const res = await apiRequest<PaginatedResult<AdminUserRow>>(`/api/admin/users?${qs}`)
        setUsers(res.items || [])
        setTotal(res.total || 0)
      } else if (page === 'reports') {
        const qs = new URLSearchParams({ page: String(p), page_size: '15' })
        if (statusFilter !== 'ALL') qs.set('status', statusFilter)
        const res = await apiRequest<PaginatedResult<AdminReportRow>>(`/api/admin/reports?${qs}`)
        setReports(res.items || [])
        setTotal(res.total || 0)
      } else if (page === 'markets') {
        const res = await apiRequest<PaginatedResult<MarketRow>>(`/api/market-prices?page=${p}&page_size=15`)
        setMarkets(res.items || [])
        setTotal(res.total || 0)
      } else if (page === 'content') {
        const [res, pollRes] = await Promise.all([
          apiRequest<PaginatedResult<ContentRow>>(`/api/admin/content?page=${p}&page_size=15`),
          apiRequest<PaginatedResult<AdminPollRow>>('/api/polls?page=1&page_size=20'),
        ])
        setContents(res.items || [])
        setTotal(res.total || 0)
        setPolls(pollRes.items || [])
      } else if (page === 'settings') {
        const res = await apiRequest<typeof settingsForm>('/api/admin/settings')
        setSettingsForm(res)
      }
    } catch (err) {
      setError(err instanceof ApiError ? err.localized(locale) : t('नोंदी लोड करता आल्या नाहीत.', 'Failed to load records.'))
    } finally {
      setLoading(false)
    }
  }

  useEffect(() => {
    setPageNumber(1)
    setStatusFilter('ALL')
    setMessage('')
    void loadData(1)
  }, [page])

  useEffect(() => {
    if (page === 'users' || page === 'reports') {
      const timer = window.setTimeout(() => void loadData(1), 200)
      return () => window.clearTimeout(timer)
    }
  }, [query, statusFilter])

  useEffect(() => {
    const anyModal = !!(viewUser || rejectTarget || marketModal || contentModal || pollModalOpen)
    if (!anyModal) return
    const onKey = (e: KeyboardEvent) => {
      if (e.key !== 'Escape') return
      setViewUser(null)
      setRejectTarget(null)
      setMarketModal(null)
      setContentModal(null)
      setPollModalOpen(false)
    }
    window.addEventListener('keydown', onKey)
    return () => window.removeEventListener('keydown', onKey)
  }, [viewUser, rejectTarget, marketModal, contentModal, pollModalOpen])

  usePageEntrance(scopeRef, [page, loading])

  const confirmUserStatus = async () => {
    if (!userToggleConfirm) return
    const next = userToggleConfirm.status === 'ACTIVE' ? 'SUSPENDED' : 'ACTIVE'
    try {
      await apiRequest(`/api/admin/users/${userToggleConfirm.id}/status`, {
        method: 'PATCH',
        body: JSON.stringify({ status: next, reason: next === 'SUSPENDED' ? 'Suspended by admin' : undefined }),
      })
      setMessage(t('खाते स्थिती अद्ययावत केली.', 'User status updated.'))
      setUserToggleConfirm(null)
      void loadData()
    } catch (err) {
      setMessage(err instanceof ApiError ? err.localized(locale) : t('बदल अयशस्वी.', 'Update failed.'))
    }
  }

  const approveReport = async (id: string) => {
    try {
      await apiRequest(`/api/admin/reports/${id}/approve`, { method: 'POST' })
      setMessage(t('अहवाल मंजूर केला.', 'Report approved.'))
      void loadData()
    } catch (err) {
      setMessage(err instanceof ApiError ? err.localized(locale) : t('मंजूरी अयशस्वी.', 'Approve failed.'))
    }
  }

  const confirmReject = async (e: FormEvent) => {
    e.preventDefault()
    if (!rejectTarget || !rejectReason.trim()) return
    try {
      await apiRequest(`/api/admin/reports/${rejectTarget}/reject`, {
        method: 'POST',
        body: JSON.stringify({ reason: rejectReason.trim() }),
      })
      setRejectTarget(null)
      setRejectReason('')
      setMessage(t('अहवाल नाकारला.', 'Report rejected.'))
      void loadData()
    } catch (err) {
      setMessage(err instanceof ApiError ? err.localized(locale) : t('कारवाई अयशस्वी.', 'Action failed.'))
    }
  }

  const saveMarketRate = async (e: FormEvent) => {
    e.preventDefault()
    const minPrice = Number(marketForm.minPrice)
    const maxPrice = Number(marketForm.maxPrice)
    const avgPrice = Number(marketForm.avgPrice)
    if (!(minPrice > 0 && avgPrice > 0 && maxPrice > 0 && minPrice <= avgPrice && avgPrice <= maxPrice)) {
      setMessage(
        t(
          'किमान <= सरासरी <= कमाल दर असणे आवश्यक आहे आणि सर्व दर शून्यापेक्षा जास्त हवेत.',
          'Prices must be positive with min <= avg <= max.',
        ),
      )
      return
    }
    const payload = {
      crop: marketForm.crop.trim(),
      cropEn: marketForm.cropEn.trim(),
      district: marketForm.district.trim(),
      taluka: marketForm.taluka.trim(),
      marketName: marketForm.marketName.trim(),
      minPrice,
      maxPrice,
      avgPrice,
    }
    try {
      if (marketModal === 'new') {
        await apiRequest('/api/admin/market-prices', { method: 'POST', body: JSON.stringify(payload) })
      } else if (marketModal) {
        await apiRequest(`/api/admin/market-prices/${marketModal.id}`, { method: 'PUT', body: JSON.stringify(payload) })
      }
      setMarketModal(null)
      setMessage(t('बाजारभाव जतन केला.', 'Market rate saved.'))
      void loadData()
    } catch (err) {
      setMessage(err instanceof ApiError ? err.localized(locale) : t('जतन अयशस्वी.', 'Save failed.'))
    }
  }

  const deleteMarketRate = async () => {
    if (!marketDeleteId) return
    try {
      await apiRequest(`/api/admin/market-prices/${marketDeleteId}`, { method: 'DELETE' })
      setMarketDeleteId(null)
      setMessage(t('बाजारभाव नोंद हटवली.', 'Market rate deleted.'))
      void loadData()
    } catch (err) {
      setMessage(err instanceof ApiError ? err.localized(locale) : t('हटवणे अयशस्वी.', 'Delete failed.'))
    }
  }

  const saveContent = async (e: FormEvent) => {
    e.preventDefault()
    try {
      if (contentModal === 'new') {
        await apiRequest('/api/admin/content', { method: 'POST', body: JSON.stringify(contentForm) })
      } else if (contentModal) {
        await apiRequest(`/api/admin/content/${contentModal.id}`, { method: 'PUT', body: JSON.stringify(contentForm) })
      }
      setContentModal(null)
      setMessage(t('माहिती जतन केली.', 'Announcement saved.'))
      void loadData()
    } catch (err) {
      setMessage(err instanceof ApiError ? err.localized(locale) : t('जतन अयशस्वी.', 'Save failed.'))
    }
  }

  const applyPublishState = async (row: ContentRow, nextPublished: boolean) => {
    try {
      await apiRequest(`/api/admin/content/${row.id}/publish`, {
        method: 'POST',
        body: JSON.stringify({ published: nextPublished }),
      })
      setContentUnpublishTarget(null)
      setMessage(
        nextPublished ? t('घोषणा प्रकाशित केली.', 'Announcement published.') : t('घोषणा अप्रकाशित केली.', 'Announcement unpublished.'),
      )
      void loadData()
    } catch (err) {
      setMessage(err instanceof ApiError ? err.localized(locale) : t('प्रकाशन स्थिती बदलता आली नाही.', 'Toggle failed.'))
    }
  }

  const deleteContent = async () => {
    if (!contentDeleteId) return
    try {
      await apiRequest(`/api/admin/content/${contentDeleteId}`, { method: 'DELETE' })
      setContentDeleteId(null)
      setMessage(t('नोंद हटवली.', 'Announcement deleted.'))
      void loadData()
    } catch (err) {
      setMessage(err instanceof ApiError ? err.localized(locale) : t('हटवणे अयशस्वी.', 'Delete failed.'))
    }
  }

  const createPoll = async (e: FormEvent) => {
    e.preventDefault()
    const options = pollForm.optionsText
      .split('\n')
      .map(s => s.trim())
      .filter(Boolean)
    if (!pollForm.question.trim() || options.length < 2) {
      setMessage(t('मतदान प्रश्न आणि किमान २ पर्याय आवश्यक आहेत.', 'Poll question and at least 2 options are required.'))
      return
    }
    try {
      await apiRequest('/api/admin/polls', {
        method: 'POST',
        body: JSON.stringify({
          question: pollForm.question.trim(),
          district: pollForm.district.trim() || 'Ahmednagar',
          options,
        }),
      })
      setPollModalOpen(false)
      setPollForm({ question: '', district: 'Ahmednagar', optionsText: '' })
      setMessage(t('मतदान तयार केले.', 'Poll created.'))
      void loadData()
    } catch (err) {
      setMessage(err instanceof ApiError ? err.localized(locale) : t('मतदान तयार करता आले नाही.', 'Failed to create poll.'))
    }
  }

  const setPollClosed = async (poll: AdminPollRow, closed: boolean) => {
    try {
      await apiRequest(`/api/admin/polls/${poll.id}`, {
        method: 'PUT',
        body: JSON.stringify({ question: poll.question, district: poll.district, closed }),
      })
      setPollCloseTarget(null)
      setMessage(closed ? t('मतदान बंद केले.', 'Poll closed.') : t('मतदान पुन्हा सुरू केले.', 'Poll reopened.'))
      void loadData()
    } catch (err) {
      setMessage(err instanceof ApiError ? err.localized(locale) : t('मतदान बदल अयशस्वी.', 'Failed to update poll.'))
    }
  }

  const saveSettings = async (e: FormEvent) => {
    e.preventDefault()
    try {
      await apiRequest('/api/admin/settings', { method: 'PUT', body: JSON.stringify(settingsForm) })
      setMessage(t('प्रणाली सेटिंग्ज जतन केली.', 'System settings saved & audited.'))
    } catch (err) {
      setMessage(err instanceof ApiError ? err.localized(locale) : t('सेटिंग्ज जतन अयशस्वी.', 'Failed saving settings.'))
    }
  }

  const titleObj = TITLES[page] || { mr: page, en: page }

  return (
    <div ref={scopeRef} className="content admin-content">
      <div className="page-heading" data-fc-enter>
        <div>
          <p className="eyebrow">{t('प्रशासन', 'Administration')}</p>
          <h1>{locale === 'mr' ? titleObj.mr : titleObj.en}</h1>
        </div>
        {page === 'markets' && (
          <button
            type="button"
            className="primary-btn"
            onClick={() => {
              setMarketForm({ crop: 'सोयाबीन', cropEn: 'Soybean', district: 'Ahmednagar', taluka: 'Rahuri', marketName: 'राहुरी APMC', minPrice: '4500', maxPrice: '5000', avgPrice: '4860' })
              setMarketModal('new')
            }}
          >
            + {t('नवीन बाजारभाव', 'Add Market Price')}
          </button>
        )}
        {page === 'content' && (
          <div style={{ display: 'flex', gap: 8, flexWrap: 'wrap' }}>
            <button
              type="button"
              className="secondary-btn"
              onClick={() => {
                setPollForm({ question: '', district: 'Ahmednagar', optionsText: '' })
                setPollModalOpen(true)
              }}
            >
              + {t('नवीन मतदान', 'New Poll')}
            </button>
            <button
              type="button"
              className="primary-btn"
              onClick={() => {
                setContentForm({ title: '', category: 'योजना', tone: 'green', summary: '', location: 'अहमदनगर', urgent: false, published: true })
                setContentModal('new')
              }}
            >
              + {t('नवीन घोषणा', 'New Content')}
            </button>
          </div>
        )}
      </div>

      {message && <p className="profile-message" role="status">{message}</p>}

      {loading ? (
        <SkeletonBox height={220} />
      ) : error ? (
        <ErrorState message={error} onRetry={() => void loadData()} />
      ) : page === 'settings' ? (
        <Card className="form-card" data-fc-enter>
          <form className="modal-form" onSubmit={e => void saveSettings(e)}>
            <label style={{ display: 'flex', flexDirection: 'row', justifyContent: 'space-between', alignItems: 'center' }}>
              <span>{t('मेंटेनन्स मोड', 'Maintenance Mode')}</span>
              <input
                type="checkbox"
                checked={settingsForm.maintenanceMode}
                onChange={e => setSettingsForm(s => ({ ...s, maintenanceMode: e.target.checked }))}
                style={{ width: 20, height: 20 }}
              />
            </label>
            <label>
              <span>{t('OTP मुदत (मिनिटे)', 'OTP Expiry (Minutes)')}</span>
              <input
                type="number"
                min={1}
                max={30}
                value={settingsForm.otpExpiryMinutes}
                onChange={e => setSettingsForm(s => ({ ...s, otpExpiryMinutes: Number(e.target.value) }))}
              />
            </label>
            <label>
              <span>{t('मदत वेळ', 'Support Hours')}</span>
              <input
                value={settingsForm.supportHours}
                onChange={e => setSettingsForm(s => ({ ...s, supportHours: e.target.value }))}
                required
              />
            </label>
            <label>
              <span>{t('कमाल अपलोड (MB)', 'Max Upload (MB)')}</span>
              <input
                type="number"
                min={1}
                value={settingsForm.maxUploadMb}
                onChange={e => setSettingsForm(s => ({ ...s, maxUploadMb: Number(e.target.value) }))}
              />
            </label>
            <button type="submit" className="primary-btn" style={{ justifySelf: 'start' }}>
              {t('सेटिंग्ज जतन करा', 'Save Settings')}
            </button>
          </form>
        </Card>
      ) : (
        <>
          {(page === 'users' || page === 'reports') && (
            <div className="filter-row" style={{ marginBottom: 14, flexWrap: 'wrap' }}>
              {page === 'users' && (
                <label className="search-box">
                  <Icon name="search" size={17} />
                  <input value={query} onChange={e => setQuery(e.target.value)} placeholder={t('नाव / मोबाईल शोधा...', 'Search users...')} />
                </label>
              )}
              <select className="select-btn" value={statusFilter} onChange={e => setStatusFilter(e.target.value)}>
                <option value="ALL">{t('सर्व स्थिती', 'All Status')}</option>
                {page === 'users' ? (
                  <>
                    <option value="ACTIVE">ACTIVE</option>
                    <option value="SUSPENDED">SUSPENDED</option>
                  </>
                ) : (
                  <>
                    <option value="SUBMITTED">SUBMITTED</option>
                    <option value="APPROVED">APPROVED</option>
                    <option value="REJECTED">REJECTED</option>
                  </>
                )}
              </select>
            </div>
          )}

          <Card className="table-card" data-fc-enter>
            {page === 'users' && (
              users.length === 0 ? <EmptyState icon={<Icon name="users" size={28} />} title={t('शेतकरी सापडले नाहीत', 'No users found')} /> : (
                <div className="data-table admin-table wide">
                  <div className="table-head">
                    <span>{t('नाव', 'Name')}</span>
                    <span>{t('मोबाईल', 'Mobile')}</span>
                    <span>{t('स्थान', 'Location')}</span>
                    <span>{t('स्थिती', 'Status')}</span>
                    <span>{t('कृती', 'Actions')}</span>
                  </div>
                  {users.map(u => (
                    <div className="table-row" key={u.id}>
                      <b>{u.name}</b>
                      <span>{u.mobile}</span>
                      <span>{[u.taluka, u.district].filter(Boolean).join(', ') || '—'}</span>
                      <Badge tone={u.status === 'ACTIVE' ? 'green' : 'red'}>{u.status}</Badge>
                      <div style={{ display: 'flex', gap: 6 }}>
                        <button type="button" className="small-btn" onClick={() => setViewUser(u)}>{t('पहा', 'View')}</button>
                        <button
                          type="button"
                          className="small-btn"
                          style={{ color: u.status === 'ACTIVE' ? 'var(--red)' : 'var(--green-700)' }}
                          onClick={() => setUserToggleConfirm(u)}
                        >
                          {u.status === 'ACTIVE' ? t('निलंबित', 'Suspend') : t('सक्रिय', 'Activate')}
                        </button>
                      </div>
                    </div>
                  ))}
                </div>
              )
            )}

            {page === 'reports' && (
              reports.length === 0 ? <EmptyState icon={<Icon name="reports" size={28} />} title={t('अहवाल उपलब्ध नाहीत', 'No reports found')} /> : (
                <div className="data-table admin-table wide">
                  <div className="table-head">
                    <span>{t('अहवाल', 'Title')}</span>
                    <span>{t('स्थान', 'Location')}</span>
                    <span>{t('सरासरी दर', 'Avg Price')}</span>
                    <span>{t('स्थिती', 'Status')}</span>
                    <span>{t('कृती', 'Actions')}</span>
                  </div>
                  {reports.map(r => (
                    <div className="table-row" key={r.id}>
                      <b>{r.title}</b>
                      <span>{r.location || '—'}</span>
                      <span>{r.average_price ? `₹${r.average_price}` : '—'}</span>
                      <Badge tone={r.status === 'APPROVED' ? 'green' : r.status === 'REJECTED' ? 'red' : 'amber'}>{r.status}</Badge>
                      <div style={{ display: 'flex', gap: 6 }}>
                        <button type="button" className="small-btn" onClick={() => void approveReport(r.id)}>✓</button>
                        <button type="button" className="small-btn" style={{ color: 'var(--red)' }} onClick={() => setRejectTarget(r.id)}>✕</button>
                      </div>
                    </div>
                  ))}
                </div>
              )
            )}

            {page === 'markets' && (
              markets.length === 0 ? <EmptyState icon={<Icon name="market" size={28} />} title={t('दर नोंदी नाहीत', 'No market prices')} /> : (
                <div className="data-table admin-table wide">
                  <div className="table-head">
                    <span>{t('पीक', 'Crop')}</span>
                    <span>{t('बाजार', 'Market')}</span>
                    <span>{t('पल्ला', 'Min - Max')}</span>
                    <span>{t('सरासरी', 'Avg')}</span>
                    <span>{t('कृती', 'Actions')}</span>
                  </div>
                  {markets.map(m => (
                    <div className="table-row" key={m.id}>
                      <b>{m.crop} ({m.crop_en})</b>
                      <span>{m.market_name} · {m.district}</span>
                      <span>₹{m.min_price} - ₹{m.max_price}</span>
                      <b>₹{m.avg_price}</b>
                      <div style={{ display: 'flex', gap: 6 }}>
                        <button
                          type="button"
                          className="small-btn"
                          onClick={() => {
                            setMarketForm({
                              crop: m.crop, cropEn: m.crop_en, district: m.district, taluka: m.taluka,
                              marketName: m.market_name, minPrice: String(m.min_price), maxPrice: String(m.max_price), avgPrice: String(m.avg_price),
                            })
                            setMarketModal(m)
                          }}
                        >
                          {t('संपादित', 'Edit')}
                        </button>
                        <button type="button" className="small-btn" style={{ color: 'var(--red)' }} onClick={() => setMarketDeleteId(m.id)}>
                          {t('हटवा', 'Delete')}
                        </button>
                      </div>
                    </div>
                  ))}
                </div>
              )
            )}

            {page === 'content' && (
              contents.length === 0 ? <EmptyState icon={<Icon name="updates" size={28} />} title={t('कोणतीही घोषणा नाही', 'No content yet')} /> : (
                <div className="data-table admin-table wide">
                  <div className="table-head">
                    <span>{t('शीर्षक', 'Title')}</span>
                    <span>{t('वर्ग', 'Category')}</span>
                    <span>{t('स्थान', 'Location')}</span>
                    <span>{t('स्थिती', 'Published')}</span>
                    <span>{t('कृती', 'Actions')}</span>
                  </div>
                  {contents.map(c => (
                    <div className="table-row" key={c.id}>
                      <b>{c.title}</b>
                      <span>{c.category}</span>
                      <span>{c.location}</span>
                      <Badge tone={c.published ? 'green' : 'gray'}>{c.published ? t('प्रकाशित', 'Published') : t('मसुदा', 'Unpublished')}</Badge>
                      <div style={{ display: 'flex', gap: 6 }}>
                        <button
                          type="button"
                          className="small-btn"
                          onClick={() => {
                            setContentForm({ title: c.title, category: c.category, tone: c.tone, summary: c.summary, location: c.location, urgent: c.urgent, published: c.published })
                            setContentModal(c)
                          }}
                        >
                          {t('संपादित', 'Edit')}
                        </button>
                        <button
                          type="button"
                          className="small-btn"
                          onClick={() => (c.published ? setContentUnpublishTarget(c) : void applyPublishState(c, true))}
                        >
                          {c.published ? t('बंद करा', 'Unpublish') : t('प्रकाशित', 'Publish')}
                        </button>
                        <button type="button" className="small-btn" style={{ color: 'var(--red)' }} onClick={() => setContentDeleteId(c.id)}>
                          ✕
                        </button>
                      </div>
                    </div>
                  ))}
                </div>
              )
            )}
          </Card>

          <div className="pagination">
            <span>{t(`एकूण नोंदी: ${total}`, `Total: ${total}`)}</span>
            <div>
              <button type="button" disabled={pageNumber <= 1} onClick={() => { const p = pageNumber - 1; setPageNumber(p); void loadData(p) }}>
                {t('मागील', 'Prev')}
              </button>
              <button type="button" className="active">{pageNumber}</button>
              <button type="button" disabled={pageNumber * 15 >= total} onClick={() => { const p = pageNumber + 1; setPageNumber(p); void loadData(p) }}>
                {t('पुढील', 'Next')}
              </button>
            </div>
          </div>

          {page === 'content' && (
            <Card className="table-card" style={{ marginTop: 18 }} data-fc-enter>
              <div style={{ padding: '14px 17px', borderBottom: '1px solid var(--line)', display: 'flex', justifyContent: 'space-between', alignItems: 'center' }}>
                <strong>{t('शेतकरी मतदान व्यवस्थापन', 'Farmer Polls Management')}</strong>
                <span style={{ fontSize: 12, color: 'var(--muted)' }}>{t(`एकूण: ${polls.length}`, `Total: ${polls.length}`)}</span>
              </div>
              {polls.length === 0 ? (
                <EmptyState icon={<Icon name="scheme" size={28} />} title={t('मतदान उपलब्ध नाही', 'No polls yet')} />
              ) : (
                <div className="data-table admin-table wide">
                  <div className="table-head">
                    <span>{t('प्रश्न', 'Question')}</span>
                    <span>{t('जिल्हा', 'District')}</span>
                    <span>{t('मते', 'Votes')}</span>
                    <span>{t('स्थिती', 'Status')}</span>
                    <span>{t('कृती', 'Actions')}</span>
                  </div>
                  {polls.map(poll => (
                    <div className="table-row" key={poll.id}>
                      <b>{poll.question}</b>
                      <span>{poll.district}</span>
                      <span>{poll.totalVotes}</span>
                      <Badge tone={poll.closed ? 'gray' : 'green'}>{poll.closed ? t('बंद', 'Closed') : t('सक्रिय', 'Active')}</Badge>
                      <button
                        type="button"
                        className="small-btn"
                        onClick={() => (poll.closed ? void setPollClosed(poll, false) : setPollCloseTarget(poll))}
                      >
                        {poll.closed ? t('पुन्हा सुरू', 'Reopen') : t('बंद करा', 'Close')}
                      </button>
                    </div>
                  ))}
                </div>
              )}
            </Card>
          )}
        </>
      )}

      {viewUser && (
        <div className="modal-backdrop" onMouseDown={e => { if (e.target === e.currentTarget) setViewUser(null) }}>
          <section className="modal-card" role="dialog" aria-modal="true">
            <div className="modal-head">
              <h2>{viewUser.name}</h2>
              <button type="button" onClick={() => setViewUser(null)} aria-label={t('बंद करा', 'Close')}><Icon name="close" /></button>
            </div>
            <p>{t('मोबाईल', 'Mobile')}: {viewUser.mobile}</p>
            <p>{t('स्थान', 'Location')}: {[viewUser.taluka, viewUser.district].filter(Boolean).join(', ') || '—'}</p>
            <p>{t('स्थिती', 'Status')}: {viewUser.status}</p>
            {viewUser.status_reason && <p>{t('कारण', 'Reason')}: {viewUser.status_reason}</p>}
          </section>
        </div>
      )}

      <ConfirmDialog
        open={!!userToggleConfirm}
        title={userToggleConfirm?.status === 'ACTIVE' ? t('खाते निलंबित करायचे का?', 'Suspend Account?') : t('खाते सक्रिय करायचे का?', 'Activate Account?')}
        message={t(`${userToggleConfirm?.name || ''} यांच्या खात्याची स्थिती बदलण्यात येईल.`, `Change status for ${userToggleConfirm?.name || ''}.`)}
        danger={userToggleConfirm?.status === 'ACTIVE'}
        onConfirm={() => void confirmUserStatus()}
        onCancel={() => setUserToggleConfirm(null)}
      />

      <ConfirmDialog
        open={!!marketDeleteId}
        title={t('बाजारभाव नोंद हटवायची का?', 'Delete Market Price?')}
        message={t('ही बाजारभाव नोंद कायमची हटवली जाईल.', 'This price entry will be removed permanently.')}
        onConfirm={() => void deleteMarketRate()}
        onCancel={() => setMarketDeleteId(null)}
      />

      <ConfirmDialog
        open={!!contentDeleteId}
        title={t('घोषणा हटवायची का?', 'Delete Announcement?')}
        message={t('ही घोषणा सर्व शेतकऱ्यांच्या यादीतून हटवली जाईल.', 'This announcement will be deleted permanently.')}
        onConfirm={() => void deleteContent()}
        onCancel={() => setContentDeleteId(null)}
      />

      <ConfirmDialog
        open={!!contentUnpublishTarget}
        title={t('घोषणा अप्रकाशित करायची का?', 'Unpublish Announcement?')}
        message={t(`"${contentUnpublishTarget?.title || ''}" ही घोषणा शेतकऱ्यांना दिसणे थांबेल.`, `Unpublish "${contentUnpublishTarget?.title || ''}" so farmers no longer see it.`)}
        onConfirm={() => { if (contentUnpublishTarget) void applyPublishState(contentUnpublishTarget, false) }}
        onCancel={() => setContentUnpublishTarget(null)}
      />

      <ConfirmDialog
        open={!!pollCloseTarget}
        title={t('मतदान बंद करायचे का?', 'Close Poll?')}
        message={t('बंद केल्यानंतर शेतकरी या मतदानात नवीन मत नोंदवू शकणार नाहीत.', 'Farmers will no longer be able to vote once this poll is closed.')}
        onConfirm={() => { if (pollCloseTarget) void setPollClosed(pollCloseTarget, true) }}
        onCancel={() => setPollCloseTarget(null)}
      />

      {rejectTarget && (
        <div className="modal-backdrop" onMouseDown={e => { if (e.target === e.currentTarget) setRejectTarget(null) }}>
          <section className="modal-card" role="dialog" aria-modal="true">
            <div className="modal-head">
              <h2>{t('अहवाल नाकारण्याचे कारण', 'Required Rejection Reason')}</h2>
              <button type="button" onClick={() => setRejectTarget(null)} aria-label={t('बंद करा', 'Close')}><Icon name="close" /></button>
            </div>
            <form className="modal-form" onSubmit={e => void confirmReject(e)}>
              <label><span>{t('कारण *', 'Reason *')}</span><input value={rejectReason} onChange={e => setRejectReason(e.target.value)} required /></label>
              <div className="modal-actions">
                <button type="button" className="secondary-btn" onClick={() => setRejectTarget(null)}>{t('रद्द करा', 'Cancel')}</button>
                <button type="submit" className="primary-btn" style={{ background: 'var(--red)', borderColor: 'var(--red)' }}>{t('नाकारा', 'Reject')}</button>
              </div>
            </form>
          </section>
        </div>
      )}

      {marketModal && (
        <div className="modal-backdrop" onMouseDown={e => { if (e.target === e.currentTarget) setMarketModal(null) }}>
          <section className="modal-card" role="dialog" aria-modal="true">
            <div className="modal-head">
              <h2>{marketModal === 'new' ? t('नवीन बाजारभाव', 'Publish Market Price') : t('बाजारभाव संपादन', 'Edit Market Price')}</h2>
              <button type="button" onClick={() => setMarketModal(null)} aria-label={t('बंद करा', 'Close')}><Icon name="close" /></button>
            </div>
            <form className="modal-form" onSubmit={e => void saveMarketRate(e)}>
              <label><span>{t('पीक (मराठी) *', 'Crop (Marathi) *')}</span><input value={marketForm.crop} onChange={e => setMarketForm(f => ({ ...f, crop: e.target.value }))} required /></label>
              <label><span>{t('पीक (इंग्रजी)', 'Crop (English)')}</span><input value={marketForm.cropEn} onChange={e => setMarketForm(f => ({ ...f, cropEn: e.target.value }))} /></label>
              <label><span>{t('जिल्हा *', 'District *')}</span><input value={marketForm.district} onChange={e => setMarketForm(f => ({ ...f, district: e.target.value }))} required /></label>
              <label><span>{t('तालुका *', 'Taluka *')}</span><input value={marketForm.taluka} onChange={e => setMarketForm(f => ({ ...f, taluka: e.target.value }))} required /></label>
              <label><span>{t('बाजार *', 'APMC Market *')}</span><input value={marketForm.marketName} onChange={e => setMarketForm(f => ({ ...f, marketName: e.target.value }))} required /></label>
              <label><span>{t('किमान दर *', 'Min Price *')}</span><input type="number" min={1} value={marketForm.minPrice} onChange={e => setMarketForm(f => ({ ...f, minPrice: e.target.value }))} required /></label>
              <label><span>{t('सरासरी दर *', 'Avg Price *')}</span><input type="number" min={1} value={marketForm.avgPrice} onChange={e => setMarketForm(f => ({ ...f, avgPrice: e.target.value }))} required /></label>
              <label><span>{t('कमाल दर *', 'Max Price *')}</span><input type="number" min={1} value={marketForm.maxPrice} onChange={e => setMarketForm(f => ({ ...f, maxPrice: e.target.value }))} required /></label>
              <div className="modal-actions">
                <button type="button" className="secondary-btn" onClick={() => setMarketModal(null)}>{t('रद्द करा', 'Cancel')}</button>
                <button type="submit" className="primary-btn">{t('जतन करा', 'Save')}</button>
              </div>
            </form>
          </section>
        </div>
      )}

      {contentModal && (
        <div className="modal-backdrop" onMouseDown={e => { if (e.target === e.currentTarget) setContentModal(null) }}>
          <section className="modal-card" role="dialog" aria-modal="true">
            <div className="modal-head">
              <h2>{contentModal === 'new' ? t('नवीन घोषणा', 'Create Announcement') : t('घोषणा संपादन', 'Edit Announcement')}</h2>
              <button type="button" onClick={() => setContentModal(null)} aria-label={t('बंद करा', 'Close')}><Icon name="close" /></button>
            </div>
            <form className="modal-form" onSubmit={e => void saveContent(e)}>
              <label><span>{t('शीर्षक *', 'Title *')}</span><input value={contentForm.title} onChange={e => setContentForm(f => ({ ...f, title: e.target.value }))} required /></label>
              <label><span>{t('वर्ग *', 'Category *')}</span><input value={contentForm.category} onChange={e => setContentForm(f => ({ ...f, category: e.target.value }))} required /></label>
              <label><span>{t('स्थान *', 'Location *')}</span><input value={contentForm.location} onChange={e => setContentForm(f => ({ ...f, location: e.target.value }))} required /></label>
              <label><span>{t('तपशील *', 'Summary *')}</span><input value={contentForm.summary} onChange={e => setContentForm(f => ({ ...f, summary: e.target.value }))} required /></label>
              <label style={{ display: 'flex', flexDirection: 'row', justifyContent: 'space-between', alignItems: 'center' }}>
                <span>{t('तातडीची सूचना', 'Urgent Advisory')}</span>
                <input
                  type="checkbox"
                  checked={contentForm.urgent}
                  onChange={e => setContentForm(f => ({ ...f, urgent: e.target.checked }))}
                  style={{ width: 20, height: 20 }}
                />
              </label>
              <label style={{ display: 'flex', flexDirection: 'row', justifyContent: 'space-between', alignItems: 'center' }}>
                <span>{t('लगेच प्रकाशित करा', 'Publish Immediately')}</span>
                <input
                  type="checkbox"
                  checked={contentForm.published}
                  onChange={e => setContentForm(f => ({ ...f, published: e.target.checked }))}
                  style={{ width: 20, height: 20 }}
                />
              </label>
              <div className="modal-actions">
                <button type="button" className="secondary-btn" onClick={() => setContentModal(null)}>{t('रद्द करा', 'Cancel')}</button>
                <button type="submit" className="primary-btn">{t('जतन करा', 'Save')}</button>
              </div>
            </form>
          </section>
        </div>
      )}

      {pollModalOpen && (
        <div className="modal-backdrop" onMouseDown={e => { if (e.target === e.currentTarget) setPollModalOpen(false) }}>
          <section className="modal-card" role="dialog" aria-modal="true">
            <div className="modal-head">
              <h2>{t('नवीन मतदान तयार करा', 'Create Poll')}</h2>
              <button type="button" onClick={() => setPollModalOpen(false)} aria-label={t('बंद करा', 'Close')}><Icon name="close" /></button>
            </div>
            <form className="modal-form" onSubmit={e => void createPoll(e)}>
              <label>
                <span>{t('प्रश्न *', 'Question *')}</span>
                <input value={pollForm.question} onChange={e => setPollForm(f => ({ ...f, question: e.target.value }))} required />
              </label>
              <label>
                <span>{t('जिल्हा *', 'District *')}</span>
                <input value={pollForm.district} onChange={e => setPollForm(f => ({ ...f, district: e.target.value }))} required />
              </label>
              <label>
                <span>{t('पर्याय (प्रत्येक ओळीवर एक, किमान २) *', 'Options (one per line, min 2) *')}</span>
                <textarea
                  rows={4}
                  value={pollForm.optionsText}
                  onChange={e => setPollForm(f => ({ ...f, optionsText: e.target.value }))}
                  placeholder={t('होय\nनाही', 'Yes\nNo')}
                  required
                />
              </label>
              <div className="modal-actions">
                <button type="button" className="secondary-btn" onClick={() => setPollModalOpen(false)}>{t('रद्द करा', 'Cancel')}</button>
                <button type="submit" className="primary-btn">{t('जतन करा', 'Create')}</button>
              </div>
            </form>
          </section>
        </div>
      )}
    </div>
  )
}
