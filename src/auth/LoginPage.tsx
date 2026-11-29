import { useEffect, useState, type FormEvent } from 'react'
import { Link, Navigate, useLocation, useNavigate } from 'react-router-dom'
import { useAuth } from './AuthContext'
import { ApiError } from '../services/api'
import { LoginView } from '../../LoginView'
import { useLocale } from '../i18n/index.tsx'

export function LoginPage() {
  const { user, role, requestOtp, verifyOtp, needsOnboarding } = useAuth()
  const navigate = useNavigate()
  const location = useLocation()
  const { locale, setLocale, t } = useLocale()
  const [mobile, setMobile] = useState('')
  const [otp, setOtp] = useState('')
  const [otpSent, setOtpSent] = useState(false)
  const [devOtp, setDevOtp] = useState('')
  const [error, setError] = useState('')
  const [loading, setLoading] = useState(false)
  const [resendIn, setResendIn] = useState(0)

  useEffect(() => {
    if (resendIn <= 0) return
    const timer = window.setTimeout(() => setResendIn(value => Math.max(0, value - 1)), 1000)
    return () => window.clearTimeout(timer)
  }, [resendIn])

  if (user && role) {
    if (needsOnboarding && role === 'farmer') {
      return <Navigate to={`/register/farmer?mobile=${encodeURIComponent(user.mobile)}`} replace />
    }
    return <Navigate to={`/${role}/dashboard`} replace />
  }

  const formatErr = (err: unknown, fallback: string) => {
    if (err instanceof ApiError) return err.localized(locale)
    return err instanceof Error ? err.message : fallback
  }

  const sendOtp = async (event: FormEvent) => {
    event.preventDefault()
    setError('')
    setLoading(true)
    try {
      const res = await requestOtp(mobile)
      setDevOtp(res.developmentOtp || '')
      setOtpSent(true)
      setResendIn(30)
    } catch (err) {
      setError(formatErr(err, t('OTP पाठवता आला नाही', 'Failed to send OTP')))
    } finally {
      setLoading(false)
    }
  }

  const login = async (event: FormEvent) => {
    event.preventDefault()
    setError('')
    setLoading(true)
    try {
      const authenticated = await verifyOtp(mobile, otp)
      const appRole = authenticated.role === 'ADMIN' ? 'admin' : 'farmer'
      const requested = (location.state as { from?: string } | null)?.from
      navigate(
        requested && requested.startsWith(`/${appRole}`)
          ? requested
          : `/${appRole}/dashboard`,
        { replace: true },
      )
    } catch (err) {
      setError(formatErr(err, t('लॉगिन अयशस्वी', 'Login failed')))
    } finally {
      setLoading(false)
    }
  }

  const resendOtp = async () => {
    if (resendIn > 0 || loading) return
    setError('')
    setLoading(true)
    try {
      const res = await requestOtp(mobile)
      setDevOtp(res.developmentOtp || '')
      setResendIn(30)
    } catch (err) {
      setError(formatErr(err, t('OTP पुन्हा पाठवता आला नाही', 'Failed to resend OTP')))
    } finally {
      setLoading(false)
    }
  }

  const changeNumber = () => {
    setOtp('')
    setDevOtp('')
    setOtpSent(false)
    setResendIn(0)
    setError('')
  }

  return (
    <LoginView
      mobile={mobile}
      setMobile={setMobile}
      otp={otp}
      setOtp={setOtp}
      otpSent={otpSent}
      devOtp={devOtp}
      loading={loading}
      error={error}
      resendIn={resendIn}
      localeLabel={locale === 'mr' ? 'English' : 'मराठी'}
      locale={locale}
      onToggleLocale={() => setLocale(locale === 'mr' ? 'en' : 'mr')}
      onSendOtp={sendOtp}
      onLogin={login}
      onResend={() => void resendOtp()}
      onChangeNumber={changeNumber}
      registerLink={
        <Link to="/register/farmer" style={{ color: 'var(--green-700)', fontWeight: 700 }}>
          {t('नवीन शेतकरी नोंदणी करा', 'New farmer? Register')}
        </Link>
      }
    />
  )
}
