import { useEffect, useState, type FormEvent } from 'react'
import { Navigate, useLocation, useNavigate } from 'react-router-dom'
import { useAuth } from './AuthContext'
import { LoginView } from '../../LoginView'
import { useLocale } from '../i18n/index.tsx'

export function LoginPage() {
  const { user, role, requestOtp, verifyOtp } = useAuth()
  const navigate = useNavigate()
  const location = useLocation()
  const [mobile, setMobile] = useState('')
  const [otp, setOtp] = useState('')
  const [otpSent, setOtpSent] = useState(false)
  const [error, setError] = useState('')
  const [loading, setLoading] = useState(false)
  const [resendIn, setResendIn] = useState(0)
  const [locale, setLocale] = useState<'mr' | 'en'>(
    localStorage.getItem('farmer-connect-locale') === 'en' ? 'en' : 'mr',
  )
  const localeContext = useLocale()
  useEffect(() => {
    setLocale(localeContext.locale)
  }, [localeContext.locale])

  useEffect(() => {
    if (resendIn <= 0) return
    const timer = window.setTimeout(() => setResendIn(value => Math.max(0, value - 1)), 1000)
    return () => window.clearTimeout(timer)
  }, [resendIn])

  if (user && role) {
    return <Navigate to={`/${role === 'agent' ? 'agent' : role}/dashboard`} replace />
  }

  const sendOtp = async (event: FormEvent) => {
    event.preventDefault()
    setError('')
    setLoading(true)
    try {
      await requestOtp(mobile)
      setOtpSent(true)
      setResendIn(30)
    } catch (err) {
      setError(err instanceof Error ? err.message : 'OTP पाठवता आला नाही')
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
      const appRole = authenticated.role === 'FARMER' ? 'farmer'
        : authenticated.role === 'SHETSAHAKARI' ? 'agent'
        : 'admin'
      const requested = (location.state as { from?: string } | null)?.from
      navigate(requested && requested.startsWith(`/${appRole}`) ? requested : `/${appRole}/dashboard`, { replace: true })
    } catch (err) {
      setError(err instanceof Error ? err.message : 'लॉगिन अयशस्वी')
    } finally {
      setLoading(false)
    }
  }

  const resendOtp = async () => {
    if (resendIn > 0 || loading) return
    setError('')
    setLoading(true)
    try {
      await requestOtp(mobile)
      setResendIn(30)
    } catch (err) {
      setError(err instanceof Error ? err.message : 'OTP पुन्हा पाठवता आला नाही')
    } finally {
      setLoading(false)
    }
  }

  const changeNumber = () => {
    setOtp('')
    setOtpSent(false)
    setResendIn(0)
    setError('')
  }

  const toggleLocale = () => {
    const next = locale === 'mr' ? 'en' : 'mr'
    localeContext.setLocale(next)
  }

  return (
    <LoginView
      mobile={mobile}
      setMobile={setMobile}
      otp={otp}
      setOtp={setOtp}
      otpSent={otpSent}
      loading={loading}
      error={error}
      resendIn={resendIn}
      localeLabel={locale === 'mr' ? 'English' : 'मराठी'}
      locale={locale}
      onToggleLocale={toggleLocale}
      onSendOtp={sendOtp}
      onLogin={login}
      onResend={() => void resendOtp()}
      onChangeNumber={changeNumber}
    />
  )
}
