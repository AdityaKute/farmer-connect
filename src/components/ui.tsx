import { useEffect, type HTMLAttributes, type ReactNode } from 'react'
import { Icon } from './AppIcons'
import { useLocale } from '../i18n/index.tsx'

/* ── Logo ──────────────────────────────────────────────────────────────── */
export function Logo({ compact = false }: { compact?: boolean }) {
  const { t } = useLocale()
  return (
    <div className="logo">
      <img className="logo-mark" src="/Farmer-favicon.ico" alt="" width="36" height="36" />
      {!compact && (
        <span>
          {t('शेतकरी', 'Farmer')} <b>{t('कनेक्ट', 'Connect')}</b>
        </span>
      )}
    </div>
  )
}

/* ── Card ──────────────────────────────────────────────────────────────── */
export function Card({
  children,
  className = '',
  ...rest
}: { children: ReactNode; className?: string } & HTMLAttributes<HTMLElement>) {
  return (
    <section className={`card ${className}`} {...rest}>
      {children}
    </section>
  )
}

/* ── Badge ─────────────────────────────────────────────────────────────── */
export function Badge({
  children,
  tone = 'green',
}: {
  children: ReactNode
  tone?: 'green' | 'amber' | 'red' | 'blue' | 'gray'
}) {
  return <span className={`badge badge-${tone}`}>{children}</span>
}

/* ── SectionTitle ──────────────────────────────────────────────────────── */
export function SectionTitle({
  title,
  action,
  onAction,
}: {
  title: string
  action?: string
  onAction?: () => void
}) {
  return (
    <div className="section-title">
      <h2>{title}</h2>
      {action && (
        <button className="text-button" type="button" onClick={onAction}>
          {action} <Icon name="chevron" size={15} />
        </button>
      )}
    </div>
  )
}

/* ── SkeletonBox ───────────────────────────────────────────────────────── */
export function SkeletonBox({
  width = '100%',
  height = 20,
  className = '',
}: {
  width?: string | number
  height?: string | number
  className?: string
}) {
  return (
    <div
      className={`skeleton-box ${className}`}
      style={{ width, height }}
      aria-hidden="true"
    />
  )
}

/* ── EmptyState ────────────────────────────────────────────────────────── */
export function EmptyState({
  icon,
  title,
  body,
  action,
  onAction,
}: {
  icon: ReactNode
  title: string
  body?: string
  action?: string
  onAction?: () => void
}) {
  return (
    <div className="fc-empty-state" role="status">
      <div className="fc-empty-icon">{icon}</div>
      <h3>{title}</h3>
      {body && <p>{body}</p>}
      {action && onAction && (
        <button className="primary-btn" type="button" onClick={onAction} style={{ marginTop: 8 }}>
          {action}
        </button>
      )}
    </div>
  )
}

/* ── ErrorState ────────────────────────────────────────────────────────── */
export function ErrorState({
  message,
  onRetry,
}: {
  message: string
  onRetry?: () => void
}) {
  const { t } = useLocale()
  return (
    <div className="fc-error-state" role="alert">
      <div className="fc-error-icon">
        <Icon name="alert" size={28} />
      </div>
      <h3>{t('काहीतरी चुकले', 'Something went wrong')}</h3>
      <p>{message}</p>
      {onRetry && (
        <button className="secondary-btn" type="button" onClick={onRetry} style={{ marginTop: 8 }}>
          {t('पुन्हा प्रयत्न करा', 'Try again')}
        </button>
      )}
    </div>
  )
}

/* ── Toast ─────────────────────────────────────────────────────────────── */
export function Toast({
  message,
  type = 'info',
}: {
  message: string
  type?: 'success' | 'error' | 'info'
}) {
  return (
    <div className={`fc-toast ${type}`} role="status" aria-live="polite">
      {message}
    </div>
  )
}

/* ── BottomSheet ───────────────────────────────────────────────────────── */
export function BottomSheet({
  open,
  onClose,
  title,
  children,
}: {
  open: boolean
  onClose: () => void
  title?: string
  children: ReactNode
}) {
  const { t } = useLocale()
  useEffect(() => {
    if (!open) return
    const onKey = (e: KeyboardEvent) => {
      if (e.key === 'Escape') onClose()
    }
    window.addEventListener('keydown', onKey)
    return () => window.removeEventListener('keydown', onKey)
  }, [open, onClose])

  if (!open) return null
  return (
    <div
      className="fc-sheet-backdrop"
      role="dialog"
      aria-modal="true"
      aria-label={title}
      onClick={e => {
        if (e.target === e.currentTarget) onClose()
      }}
    >
      <div className="fc-sheet">
        <div className="fc-sheet-handle" />
        {title && (
          <div className="fc-sheet-title">
            <span>{title}</span>
            <button type="button" onClick={onClose} aria-label={t('बंद करा', 'Close')}>
              <Icon name="close" size={20} />
            </button>
          </div>
        )}
        <div style={{ padding: '16px 20px' }}>{children}</div>
      </div>
    </div>
  )
}

/* ── ConfirmDialog (accessible destructive action confirmation) ─────────── */
export function ConfirmDialog({
  open,
  title,
  message,
  confirmLabel,
  danger = true,
  loading = false,
  onConfirm,
  onCancel,
}: {
  open: boolean
  title: string
  message: string
  confirmLabel?: string
  danger?: boolean
  loading?: boolean
  onConfirm: () => void
  onCancel: () => void
}) {
  const { t } = useLocale()
  useEffect(() => {
    if (!open) return
    const onKey = (e: KeyboardEvent) => {
      if (e.key === 'Escape' && !loading) onCancel()
    }
    window.addEventListener('keydown', onKey)
    return () => window.removeEventListener('keydown', onKey)
  }, [open, loading, onCancel])

  if (!open) return null
  return (
    <div
      className="modal-backdrop"
      onMouseDown={e => {
        if (e.target === e.currentTarget && !loading) onCancel()
      }}
    >
      <section className="modal-card" role="alertdialog" aria-modal="true" aria-labelledby="confirm-title">
        <div className="modal-head">
          <h2 id="confirm-title">{title}</h2>
          <button type="button" disabled={loading} onClick={onCancel} aria-label={t('बंद करा', 'Close')}>
            <Icon name="close" />
          </button>
        </div>
        <p style={{ fontSize: 15, color: 'var(--muted)', lineHeight: 1.55, marginBottom: 20 }}>
          {message}
        </p>
        <div className="modal-actions">
          <button type="button" className="secondary-btn" disabled={loading} onClick={onCancel}>
            {t('रद्द करा', 'Cancel')}
          </button>
          <button
            type="button"
            className="primary-btn"
            disabled={loading}
            style={danger ? { background: 'var(--red)', borderColor: 'var(--red)' } : undefined}
            onClick={onConfirm}
          >
            {loading ? t('प्रक्रिया सुरू...', 'Working...') : (confirmLabel || t('पुष्टी करा', 'Confirm'))}
          </button>
        </div>
      </section>
    </div>
  )
}
