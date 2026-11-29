import { useEffect, useRef, useState } from 'react'
import { BottomSheet, Card, EmptyState, ErrorState, SkeletonBox } from '../../../components/ui'
import { Icon } from '../../../components/AppIcons'
import { formatDate, useLocale } from '../../../i18n/index.tsx'
import { apiRequest, ApiError } from '../../../services/api'
import { usePageEntrance } from '../../../motion/useGsap'

interface Campaign {
  id: string
  title: string
  beneficiary: string
  location: string
  story: string
  goal_amount: number
  raised_amount: number
  contributor_count: number
  verified: boolean
}

interface ContributionOrderResponse {
  contributionId: string
  orderId: string
  status: 'PENDING' | 'SUCCESS' | 'FAILED'
  amount: number
  paymentMethod: string
  gateway: string
  receiptCode: string
  campaignTitle: string
  timestamp: string
}

interface ReceiptResponse {
  id: string
  campaign_title: string
  amount: number
  payment_method: string
  status: string
  receipt_code: string
  order_id?: string
  gateway?: string
  created_at: string
}

const AMOUNT_CHIPS = [100, 250, 500, 1000]

function formatIndian(n: number): string {
  return Math.round(n).toLocaleString('en-IN')
}

export function FarmerFundraising() {
  const { locale, t } = useLocale()
  const scopeRef = useRef<HTMLDivElement>(null)

  const [campaigns, setCampaigns] = useState<Campaign[]>([])
  const [paymentConfigured, setPaymentConfigured] = useState(true)
  const [loading, setLoading] = useState(true)
  const [error, setError] = useState('')
  const [page, setPage] = useState(1)
  const [total, setTotal] = useState(0)

  const [selectedCampaign, setSelectedCampaign] = useState<Campaign | null>(null)
  const [amount, setAmount] = useState<number | null>(250)
  const [custom, setCustom] = useState('')
  const [method, setMethod] = useState<'UPI' | 'CARD'>('UPI')
  const [submitting, setSubmitting] = useState(false)
  const [gatewayError, setGatewayError] = useState('')
  const [order, setOrder] = useState<ContributionOrderResponse | null>(null)
  const [receipt, setReceipt] = useState<ReceiptResponse | null>(null)

  const loadCampaigns = async (targetPage: number) => {
    setLoading(true)
    setError('')
    try {
      const res = await apiRequest<{
        items: Campaign[]
        page: number
        page_size: number
        total: number
        paymentConfigured?: boolean
      }>(`/api/campaigns?page=${targetPage}&page_size=10`)
      const list = Array.isArray(res?.items) ? res.items : []
      setCampaigns(targetPage === 1 ? list : prev => [...prev, ...list])
      setPage(res?.page || targetPage)
      setTotal(res?.total || list.length)
      if (res?.paymentConfigured === false) {
        setPaymentConfigured(false)
      }
    } catch (err) {
      setError(err instanceof ApiError ? err.localized(locale) : t('मोहिमा लोड करता आल्या नाहीत.', 'Failed to load campaigns.'))
    } finally {
      setLoading(false)
    }
  }

  useEffect(() => {
    void loadCampaigns(1)
  }, [])

  usePageEntrance(scopeRef, [loading])

  const finalAmount = amount ?? (custom ? parseInt(custom, 10) || 0 : 0)

  const openCampaign = async (camp: Campaign) => {
    setSelectedCampaign(camp)
    setOrder(null)
    setReceipt(null)
    setGatewayError('')
    setAmount(250)
    setCustom('')
    try {
      const detail = await apiRequest<{ campaign: Campaign; paymentConfigured?: boolean }>(`/api/campaigns/${camp.id}`)
      if (detail?.campaign) setSelectedCampaign(detail.campaign)
      if (detail?.paymentConfigured === false) setPaymentConfigured(false)
    } catch {
      // keep card item
    }
  }

  const submitContribution = async () => {
    if (!selectedCampaign || finalAmount < 50 || submitting) return
    setSubmitting(true)
    setGatewayError('')
    try {
      const res = await apiRequest<ContributionOrderResponse>(
        `/api/campaigns/${selectedCampaign.id}/contributions`,
        {
          method: 'POST',
          body: JSON.stringify({ amount: finalAmount, paymentMethod: method }),
        },
      )
      setOrder(res)
    } catch (err) {
      if (err instanceof ApiError && err.code === 'PAYMENT_NOT_CONFIGURED') {
        setPaymentConfigured(false)
        setGatewayError(
          t(
            'पेमेंट गेटवे (PAYMENT_KEY_ID / PAYMENT_KEY_SECRET) सर्व्हरवर अद्याप कॉन्फिगर केलेले नाही.',
            'Payment gateway credentials (PAYMENT_KEY_ID / PAYMENT_KEY_SECRET) are not configured on the server.',
          ),
        )
      } else {
        setGatewayError(err instanceof ApiError ? err.localized(locale) : t('योगदान ऑर्डर अयशस्वी झाले.', 'Failed to create contribution order.'))
      }
    } finally {
      setSubmitting(false)
    }
  }

  const loadReceipt = async (contributionId: string) => {
    try {
      const data = await apiRequest<ReceiptResponse>(`/api/contributions/${contributionId}/receipt`)
      setReceipt(data)
    } catch (err) {
      setGatewayError(err instanceof ApiError ? err.localized(locale) : t('पावती लोड करता आली नाही.', 'Unable to fetch receipt.'))
    }
  }

  return (
    <div ref={scopeRef} className="content narrow-content">
      <div className="page-heading" data-fc-enter>
        <div>
          <p className="eyebrow">{t('सामूहिक मदत निधी', 'Relief Campaigns')}</p>
          <h1>{t('शेतकरी निधी संकलन', 'Farmer Relief Fund')}</h1>
        </div>
      </div>

      {!paymentConfigured && (
        <Card style={{ padding: 16, marginBottom: 16, background: 'var(--tint-amber-bg)' }} data-fc-enter>
          <b>{t('पेमेंट गेटवे कॉन्फिगर केलेले नाही', 'Payment gateway not configured')}</b>
          <p className="muted" style={{ marginTop: 4 }}>
            {t(
              'प्रत्यक्ष व्यवहार सुरू करण्यासाठी सर्व्हरवर PAYMENT_KEY_ID, PAYMENT_KEY_SECRET आणि PAYMENT_WEBHOOK_SECRET सेट करा.',
              'Configure PAYMENT_KEY_ID, PAYMENT_KEY_SECRET, and PAYMENT_WEBHOOK_SECRET on the backend to process contributions.',
            )}
          </p>
        </Card>
      )}

      {loading ? (
        <div style={{ display: 'grid', gap: 14 }}>
          <SkeletonBox height={160} />
          <SkeletonBox height={160} />
        </div>
      ) : error && campaigns.length === 0 ? (
        <ErrorState message={error} onRetry={() => void loadCampaigns(1)} />
      ) : campaigns.length === 0 ? (
        <EmptyState icon={<Icon name="seed" size={28} />} title={t('कोणतीही मोहीम नाही', 'No active campaigns')} />
      ) : (
        <div style={{ display: 'flex', flexDirection: 'column', gap: 16 }} data-fc-enter>
          {campaigns.map(camp => {
            const pct = camp.goal_amount > 0 ? Math.min(100, Math.round((camp.raised_amount / camp.goal_amount) * 100)) : 0
            return (
              <Card key={camp.id} className="form-card">
                <h3 style={{ fontSize: 17, marginBottom: 4 }}>{camp.title}</h3>
                <p style={{ fontSize: 13, color: 'var(--muted)', marginBottom: 8 }}>
                  {camp.beneficiary} · {camp.location}
                </p>
                <p style={{ fontSize: 14, color: 'var(--ink)', lineHeight: 1.55 }}>{camp.story}</p>

                <div style={{ marginTop: 14 }}>
                  <div style={{ display: 'flex', justifyContent: 'space-between', fontSize: 14, marginBottom: 6 }}>
                    <span style={{ fontWeight: 700, color: 'var(--green-700)' }}>₹{formatIndian(camp.raised_amount)}</span>
                    <span style={{ color: 'var(--muted)' }}>{t(`ध्येय ₹${formatIndian(camp.goal_amount)}`, `Goal ₹${formatIndian(camp.goal_amount)}`)}</span>
                  </div>
                  <div className="fc-progress-bar" role="progressbar" aria-valuenow={pct} aria-valuemin={0} aria-valuemax={100}>
                    <div className="fc-progress-fill" style={{ '--progress-target': `${pct}%` } as React.CSSProperties} />
                  </div>
                  <div style={{ display: 'flex', justifyContent: 'space-between', fontSize: 12, color: 'var(--muted)' }}>
                    <span>{pct}%</span>
                    <span>{camp.contributor_count} {t('योगदानकर्ते', 'contributors')}</span>
                  </div>
                </div>

                <button
                  className="primary-btn"
                  type="button"
                  style={{ width: '100%', marginTop: 14 }}
                  onClick={() => void openCampaign(camp)}
                >
                  {t('मदत करा', 'Contribute')}
                </button>
              </Card>
            )
          })}

          {campaigns.length < total && (
            <button type="button" className="secondary-btn" onClick={() => void loadCampaigns(page + 1)}>
              {t('अधिक पहा', 'Load More')}
            </button>
          )}
        </div>
      )}

      <BottomSheet
        open={!!selectedCampaign}
        onClose={() => {
          setSelectedCampaign(null)
          setOrder(null)
          setReceipt(null)
        }}
        title={receipt ? t('मदत पावती', 'Contribution Receipt') : selectedCampaign?.title}
      >
        {selectedCampaign && (
          receipt ? (
            <div style={{ display: 'grid', gap: 10 }}>
              <p style={{ fontSize: 13, color: 'var(--muted)' }}>{receipt.campaign_title}</p>
              <strong style={{ fontSize: 28, color: 'var(--green-700)' }}>₹{formatIndian(receipt.amount)}</strong>
              <p>{t('स्थिती', 'Status')}: <b>{receipt.status}</b> ({receipt.payment_method})</p>
              <p>{t('पावती क्रमांक', 'Receipt Code')}: <code>{receipt.receipt_code}</code></p>
              {receipt.order_id && <p>{t('ऑर्डर क्रमांक', 'Order ID')}: <code>{receipt.order_id}</code></p>}
              <p style={{ fontSize: 12, color: 'var(--muted)' }}>
                {formatDate(receipt.created_at, locale, { dateStyle: 'medium', timeStyle: 'short' })}
              </p>
              <button
                type="button"
                className="primary-btn"
                onClick={() => {
                  setSelectedCampaign(null)
                  setReceipt(null)
                  setOrder(null)
                }}
              >
                {t('बंद करा', 'Close')}
              </button>
            </div>
          ) : order ? (
            <div style={{ display: 'grid', gap: 12 }}>
              <strong style={{ fontSize: 24, color: 'var(--green-700)' }}>₹{formatIndian(order.amount)}</strong>
              <p>{t('ऑर्डर क्रमांक', 'Gateway Order')}: <code>{order.orderId}</code></p>
              <p>{t('स्थिती', 'Status')}: <b>{order.status}</b> ({order.gateway})</p>
              <button type="button" className="primary-btn" onClick={() => void loadReceipt(order.contributionId)}>
                {t('पावती पहा', 'View Official Receipt')}
              </button>
            </div>
          ) : (
            <div style={{ display: 'grid', gap: 14 }}>
              <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: 10 }}>
                {AMOUNT_CHIPS.map(chip => (
                  <button
                    key={chip}
                    type="button"
                    onClick={() => { setAmount(chip); setCustom('') }}
                    style={{
                      minHeight: 48, border: `2px solid ${amount === chip ? 'var(--green-700)' : 'var(--line)'}`,
                      borderRadius: 10, background: amount === chip ? 'var(--green-50)' : 'var(--white)',
                      fontWeight: 800,
                    }}
                  >
                    ₹{formatIndian(chip)}
                  </button>
                ))}
              </div>
              <label style={{ display: 'grid', gap: 6, fontSize: 14, fontWeight: 700 }}>
                {t('इतर रक्कम (₹५०+)', 'Custom amount (₹50+)')}
                <input
                  type="number"
                  min={50}
                  value={custom}
                  onChange={e => { setCustom(e.target.value); setAmount(null) }}
                  style={{ height: 48, border: '1.5px solid var(--line)', borderRadius: 9, padding: '0 12px' }}
                />
              </label>
              <label style={{ display: 'grid', gap: 6, fontSize: 14, fontWeight: 700 }}>
                {t('पेमेंट पद्धत', 'Payment method')}
                <select
                  value={method}
                  onChange={e => setMethod(e.target.value as 'UPI' | 'CARD')}
                  style={{ height: 48, border: '1.5px solid var(--line)', borderRadius: 9, padding: '0 12px', background: 'var(--white)' }}
                >
                  <option value="UPI">UPI</option>
                  <option value="CARD">Card</option>
                </select>
              </label>
              {gatewayError && <p className="login-error" role="alert">{gatewayError}</p>}
              <button
                type="button"
                className="primary-btn"
                disabled={finalAmount < 50 || submitting}
                onClick={() => void submitContribution()}
              >
                {submitting
                  ? t('ऑर्डर तयार होत आहे...', 'Creating order...')
                  : t(`₹${formatIndian(finalAmount)} मदत करा`, `Contribute ₹${formatIndian(finalAmount)}`)}
              </button>
            </div>
          )
        )}
      </BottomSheet>
    </div>
  )
}
