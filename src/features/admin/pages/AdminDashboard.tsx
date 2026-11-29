import { useEffect, useRef, useState } from 'react'
import { useNavigate } from 'react-router-dom'
import { Icon } from '../../../components/AppIcons'
import { Badge, Card, ErrorState, SectionTitle, SkeletonBox } from '../../../components/ui'
import { formatDate, useLocale } from '../../../i18n/index.tsx'
import { apiRequest, ApiError, getAccessToken } from '../../../services/api'
import { useCountUpValue, usePageEntrance } from '../../../motion/useGsap'

interface AdminDashboardData {
  stats: {
    totalFarmers: number
    pendingReports: number
    approvalsToday: number
    activeMarkets: number
    totalPolls: number
    coverageDistricts: number
  }
  health: {
    status: string
    database: string
    checkedAt: string
  }
  activityChart: Array<{ label: string; count: number }>
  recentActivity: Array<{
    id: string
    title: string
    location: string
    status: string
    report_type: string
  }>
}

export function AdminDashboard() {
  const navigate = useNavigate()
  const { locale, t } = useLocale()
  const scopeRef = useRef<HTMLDivElement>(null)

  const [data, setData] = useState<AdminDashboardData | null>(null)
  const [fromDate, setFromDate] = useState('')
  const [toDate, setToDate] = useState('')
  const [loading, setLoading] = useState(true)
  const [error, setError] = useState('')

  const load = async () => {
    setLoading(true)
    setError('')
    try {
      const res = await apiRequest<AdminDashboardData>('/api/admin/dashboard')
      setData(res)
    } catch (err) {
      setError(err instanceof ApiError ? err.localized(locale) : t('डॅशबोर्ड लोड करता आला नाही.', 'Unable to load admin dashboard.'))
    } finally {
      setLoading(false)
    }
  }

  useEffect(() => {
    void load()
  }, [])

  usePageEntrance(scopeRef, [loading])

  const totalFarmers = useCountUpValue(data?.stats.totalFarmers ?? 0)
  const pendingReports = useCountUpValue(data?.stats.pendingReports ?? 0)
  const approvalsToday = useCountUpValue(data?.stats.approvalsToday ?? 0)
  const coverage = useCountUpValue(data?.stats.coverageDistricts ?? 0)

  const exportCsv = async () => {
    try {
      const qs = new URLSearchParams()
      if (fromDate) qs.set('from', fromDate)
      if (toDate) qs.set('to', toDate)
      const token = getAccessToken()
      const res = await fetch(`/api/admin/reports/export.csv?${qs}`, {
        headers: token ? { Authorization: `Bearer ${token}` } : {},
      })
      if (!res.ok) return
      const blob = await res.blob()
      const url = URL.createObjectURL(blob)
      const link = document.createElement('a')
      link.href = url
      link.download = 'farmer-connect-reports.csv'
      link.click()
      URL.revokeObjectURL(url)
    } catch {
      // ignore
    }
  }

  const maxActivity = Math.max(1, ...(data?.activityChart || []).map(a => a.count))

  return (
    <div ref={scopeRef} className="content admin-content">
      <div className="page-heading" data-fc-enter>
        <div>
          <p className="eyebrow">{t('प्रशासन कार्यक्षेत्र', 'Web Admin Workspace')}</p>
          <h1>{t('डॅशबोर्ड आढावा', 'Dashboard Overview')}</h1>
        </div>
        <div className="filter-row" style={{ flexWrap: 'wrap' }}>
          <input type="date" aria-label={t('पासून तारीख', 'From date')} className="select-btn" value={fromDate} onChange={e => setFromDate(e.target.value)} />
          <input type="date" aria-label={t('पर्यंत तारीख', 'To date')} className="select-btn" value={toDate} onChange={e => setToDate(e.target.value)} />
          <button className="primary-btn" type="button" onClick={() => void exportCsv()}>
            {t('CSV निर्यात करा', 'Export CSV')}
          </button>
        </div>
      </div>

      {loading ? (
        <div style={{ display: 'grid', gap: 16 }}>
          <div className="stat-grid admin-stats">
            <SkeletonBox height={90} />
            <SkeletonBox height={90} />
            <SkeletonBox height={90} />
            <SkeletonBox height={90} />
          </div>
          <SkeletonBox height={220} />
        </div>
      ) : error ? (
        <ErrorState message={error} onRetry={() => void load()} />
      ) : (
        <>
          <div className="stat-grid admin-stats" data-fc-enter>
            {[
              [t('सक्रिय शेतकरी', 'Active Farmers'), totalFarmers, 'users'],
              [t('प्रलंबित अहवाल', 'Pending Reports'), pendingReports, 'reports'],
              [t('आजची मंजुरी', 'Approvals Today'), approvalsToday, 'check'],
              [t('सक्रिय जिल्हे', 'District Coverage'), coverage, 'pin'],
            ].map(([label, val, icon]) => (
              <Card className="admin-stat" key={String(label)}>
                <div>
                  <span>{label}</span>
                  <strong>{val}</strong>
                </div>
                <span className="stat-icon"><Icon name={icon as never} /></span>
              </Card>
            ))}
          </div>

          <div className="admin-grid" data-fc-enter>
            <Card>
              <SectionTitle title={t('मागील ७ दिवसांची नोंदणी स्थिती', '7-Day Activity')} />
              <div className="chart">
                <div className="bars">
                  {(data?.activityChart || []).map(pt => (
                    <div className="bar-wrap" key={pt.label}>
                      <div
                        className="bar"
                        style={{ height: `${Math.max(12, Math.round((pt.count / maxActivity) * 90))}%` }}
                        title={`${pt.label}: ${pt.count}`}
                      />
                      <span>{pt.label}</span>
                    </div>
                  ))}
                </div>
              </div>
            </Card>

            <Card>
              <SectionTitle title={t('प्रणाली आरोग्य तपासणी (/health)', 'System Health (/health)')} />
              <div className="health-score">
                <Icon name={data?.health.database === 'up' ? 'check' : 'alert'} size={24} />
                <div>
                  <b>{data?.health.database === 'up' ? t('सर्व सेवा सुरू आहेत', 'All Systems Operational') : t('डेटाबेस अडचण', 'Database Degraded')}</b>
                  <span>
                    {data?.health.checkedAt
                      ? formatDate(data.health.checkedAt, locale, { timeStyle: 'short' })
                      : '—'}
                  </span>
                </div>
              </div>
              <div className="info-row"><span>{t('डेटाबेस स्थिती', 'PostgreSQL')}</span><b>{data?.health.database || 'up'}</b></div>
              <div className="info-row"><span>{t('सक्रिय बाजार', 'Active Markets')}</span><b>{data?.stats.activeMarkets ?? 0}</b></div>
              <div className="info-row"><span>{t('सक्रिय मतदान', 'Active Polls')}</span><b>{data?.stats.totalPolls ?? 0}</b></div>
            </Card>
          </div>

          <Card data-fc-enter>
            <SectionTitle title={t('अलीकडील अहवाल रांग', 'Recent Submission Queue')} action={t('सर्व पहा', 'Manage Queue')} onAction={() => navigate('/admin/reports')} />
            <div className="data-table admin-table">
              <div className="table-head">
                <span>{t('अहवाल', 'Title')}</span>
                <span>{t('प्रकार', 'Type')}</span>
                <span>{t('स्थान', 'Location')}</span>
                <span>{t('स्थिती', 'Status')}</span>
              </div>
              {(data?.recentActivity || []).map(row => (
                <div className="table-row" key={row.id}>
                  <b>{row.title}</b>
                  <span>{row.report_type}</span>
                  <span>{row.location || '—'}</span>
                  <Badge tone={row.status === 'APPROVED' ? 'green' : row.status === 'REJECTED' ? 'red' : 'amber'}>{row.status}</Badge>
                </div>
              ))}
            </div>
          </Card>
        </>
      )}
    </div>
  )
}
