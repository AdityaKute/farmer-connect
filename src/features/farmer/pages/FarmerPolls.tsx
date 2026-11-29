import { useEffect, useRef, useState } from 'react'
import { Card, EmptyState, ErrorState, SkeletonBox } from '../../../components/ui'
import { Icon } from '../../../components/AppIcons'
import { useLocale } from '../../../i18n/index.tsx'
import { apiRequest, ApiError, type PaginatedResult } from '../../../services/api'
import { usePageEntrance } from '../../../motion/useGsap'

interface PollOption {
  id: string
  label: string
  votes: number
}

interface Poll {
  id: string
  question: string
  district: string
  daysLeft: number
  closed: boolean
  voted: boolean
  selectedOptionId?: string | null
  totalVotes: number
  options: PollOption[]
}

export function FarmerPolls() {
  const { locale, t } = useLocale()
  const scopeRef = useRef<HTMLDivElement>(null)

  const [polls, setPolls] = useState<Poll[]>([])
  const [selected, setSelected] = useState<Record<string, string>>({})
  const [page, setPage] = useState(1)
  const [total, setTotal] = useState(0)
  const [loading, setLoading] = useState(true)
  const [submittingId, setSubmittingId] = useState<string | null>(null)
  const [error, setError] = useState('')

  const loadPolls = async (targetPage: number) => {
    setLoading(true)
    setError('')
    try {
      const res = await apiRequest<PaginatedResult<Poll>>(`/api/polls?page=${targetPage}&page_size=10`)
      const list = Array.isArray(res?.items) ? res.items : []
      setPolls(targetPage === 1 ? list : prev => [...prev, ...list])
      setPage(res?.page || targetPage)
      setTotal(res?.total || list.length)
    } catch (err) {
      setError(err instanceof ApiError ? err.localized(locale) : t('मतदान लोड करता आले नाही.', 'Unable to load polls.'))
    } finally {
      setLoading(false)
    }
  }

  useEffect(() => {
    void loadPolls(1)
  }, [])

  usePageEntrance(scopeRef, [loading])

  const submitVote = async (pollId: string) => {
    const optionId = selected[pollId]
    if (!optionId) return
    setSubmittingId(pollId)
    try {
      const updated = await apiRequest<Poll>(`/api/polls/${pollId}/vote`, {
        method: 'POST',
        body: JSON.stringify({ optionId }),
      })
      setPolls(prev => prev.map(p => (p.id === pollId ? { ...p, ...updated } : p)))
    } catch (err) {
      setError(err instanceof ApiError ? err.localized(locale) : t('मत नोंदवता आले नाही.', 'Failed to vote.'))
    } finally {
      setSubmittingId(null)
    }
  }

  return (
    <div ref={scopeRef} className="content narrow-content">
      <div className="page-heading" data-fc-enter>
        <div>
          <p className="eyebrow">{t('शेतकरी मतदान', 'Farmer Polls')}</p>
          <h1>{t('मतदान करा', 'Community Polls')}</h1>
        </div>
      </div>

      {loading ? (
        <div style={{ display: 'grid', gap: 12 }}>
          <SkeletonBox height={160} />
          <SkeletonBox height={160} />
        </div>
      ) : error && polls.length === 0 ? (
        <ErrorState message={error} onRetry={() => void loadPolls(1)} />
      ) : polls.length === 0 ? (
        <EmptyState
          icon={<Icon name="updates" size={28} />}
          title={t('कोणतेही मतदान नाही', 'No active polls')}
          body={t('सध्या कोणतेही सक्रिय मतदान उपलब्ध नाही.', 'There are no open polls right now.')}
        />
      ) : (
        <div style={{ display: 'flex', flexDirection: 'column', gap: 16 }} data-fc-enter>
          {polls.map(poll => {
            const showResults = poll.voted || poll.closed
            const choice = poll.selectedOptionId || selected[poll.id]
            return (
              <Card key={poll.id} className="form-card">
                <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'flex-start', marginBottom: 14, gap: 12 }}>
                  <h2 style={{ flex: 1, fontSize: 17, lineHeight: 1.45 }}>{poll.question}</h2>
                  <span style={{ fontSize: 12, color: poll.closed ? 'var(--red)' : 'var(--muted)', fontWeight: 700, whiteSpace: 'nowrap' }}>
                    {poll.closed ? t('मतदान बंद', 'Closed') : t(`${poll.daysLeft} दिवस बाकी`, `${poll.daysLeft}d left`)}
                  </span>
                </div>

                {!showResults ? (
                  <>
                    <div style={{ display: 'grid', gap: 10, marginBottom: 16 }}>
                      {poll.options.map(opt => (
                        <label
                          key={opt.id}
                          style={{
                            display: 'flex', alignItems: 'center', gap: 12, minHeight: 48,
                            border: `1.5px solid ${choice === opt.id ? 'var(--green-700)' : 'var(--line)'}`,
                            borderRadius: 10, padding: '10px 14px', cursor: 'pointer',
                            background: choice === opt.id ? 'var(--green-50)' : 'var(--white)',
                          }}
                        >
                          <input
                            type="radio"
                            name={`poll-${poll.id}`}
                            value={opt.id}
                            checked={choice === opt.id}
                            onChange={() => setSelected(prev => ({ ...prev, [poll.id]: opt.id }))}
                            style={{ width: 18, height: 18, accentColor: 'var(--green-700)' }}
                          />
                          <span style={{ fontSize: 15, flex: 1 }}>{opt.label}</span>
                        </label>
                      ))}
                    </div>
                    <button
                      className="primary-btn"
                      type="button"
                      disabled={!choice || submittingId === poll.id}
                      onClick={() => void submitVote(poll.id)}
                      style={{ width: '100%' }}
                    >
                      {t('मत द्या', 'Submit Vote')}
                    </button>
                  </>
                ) : (
                  <div style={{ display: 'grid', gap: 12 }}>
                    {poll.options.map(opt => {
                      const pct = poll.totalVotes > 0 ? Math.min(100, Math.round((opt.votes / poll.totalVotes) * 100)) : 0
                      const isMine = opt.id === poll.selectedOptionId
                      return (
                        <div key={opt.id}>
                          <div style={{ display: 'flex', justifyContent: 'space-between', fontSize: 14, marginBottom: 4 }}>
                            <span style={{ fontWeight: isMine ? 700 : 500 }}>{isMine && '✓ '}{opt.label}</span>
                            <span style={{ fontWeight: 700, color: 'var(--green-700)' }}>{pct}%</span>
                          </div>
                          <div className="poll-result-bar" role="progressbar" aria-valuenow={pct} aria-valuemin={0} aria-valuemax={100}>
                            <div className="poll-result-fill" style={{ width: `${pct}%` }} />
                          </div>
                          <p style={{ fontSize: 12, color: 'var(--muted)' }}>{opt.votes} {t('मते', 'votes')}</p>
                        </div>
                      )
                    })}
                    <p style={{ fontSize: 12, color: 'var(--muted)' }}>
                      {t(`एकूण मते: ${poll.totalVotes}`, `Total votes: ${poll.totalVotes}`)}
                    </p>
                  </div>
                )}
              </Card>
            )
          })}

          {polls.length < total && (
            <button type="button" className="secondary-btn" onClick={() => void loadPolls(page + 1)}>
              {t('अधिक पहा', 'Load More')}
            </button>
          )}
        </div>
      )}
    </div>
  )
}
