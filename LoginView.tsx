import { FormEvent, type ReactNode, useEffect, useRef } from 'react'
import './login.css'

type LoginViewProps = {
  mobile: string
  setMobile: (value: string) => void
  otp: string
  setOtp: (value: string) => void
  otpSent: boolean
  devOtp?: string
  loading: boolean
  error?: string | null
  resendIn: number
  localeLabel: string
  onToggleLocale: () => void
  onSendOtp: (event: FormEvent) => void
  onLogin: (event: FormEvent) => void
  onResend: () => void
  onChangeNumber: () => void
  locale?: 'mr' | 'en'
  registerLink?: ReactNode
}

export function LoginView({
  mobile,
  setMobile,
  otp,
  setOtp,
  otpSent,
  devOtp,
  loading,
  error,
  resendIn,
  localeLabel,
  onToggleLocale,
  onSendOtp,
  onLogin,
  onResend,
  onChangeNumber,
  locale = 'mr',
  registerLink,
}: LoginViewProps) {
  const inputRef = useRef<HTMLInputElement>(null)

  useEffect(() => {
    inputRef.current?.focus()
  }, [otpSent])

  const mobileValid = /^[6-9]\d{9}$/.test(mobile)
  const otpValid = /^\d{6}$/.test(otp)
  const maskedMobile =
    mobile.length >= 10
      ? `+91 ${mobile.slice(0, 2)}••• ••${mobile.slice(-3)}`
      : `+91 ${mobile}`
  const text = (mr: string, en: string) => (locale === 'mr' ? mr : en)

  return (
    <main className="login-page">
      <div className="login-shell">
        <header className="login-top">
          <div className="login-brand">
            <img src="/Farmer-favicon.ico" alt="" width={44} height={44} />
            <span>
              {text('शेतकरी', 'Farmer')} <b>{text('कनेक्ट', 'Connect')}</b>
            </span>
          </div>
          <button type="button" className="login-lang" onClick={onToggleLocale}>
            {localeLabel}
          </button>
        </header>

        <section className="login-card" aria-labelledby="login-title">
          <ol className="login-steps" aria-hidden="true">
            <li className="is-active" />
            <li className={otpSent ? 'is-active' : ''} />
          </ol>

          <h1 id="login-title">
            {otpSent ? text('OTP टाका', 'Enter OTP') : text('लॉगिन', 'Login')}
          </h1>
          <p className="login-sub">
            {otpSent ? (
              <>
                {text('६ अंकी OTP', '6-digit OTP')} <strong>{maskedMobile}</strong>{' '}
                {text('वर पाठवला आहे.', 'has been sent.')}
              </>
            ) : (
              text(
                'फोन नंबरवर OTP वापरून सुरक्षित प्रवेश करा.',
                'Log in securely using the OTP sent to your phone number.',
              )
            )}
          </p>

          {!otpSent ? (
            <form onSubmit={onSendOtp} noValidate>
              <label className="login-field" htmlFor="mobile">
                <span>{text('मोबाइल नंबर', 'Mobile number')}</span>
                <div className={`login-input-group${error ? ' has-error' : ''}`}>
                  <span className="login-prefix">+91</span>
                  <input
                    id="mobile"
                    ref={inputRef}
                    value={mobile}
                    onChange={e => setMobile(e.target.value.replace(/\D/g, '').slice(0, 10))}
                    type="tel"
                    inputMode="numeric"
                    autoComplete="tel-national"
                    placeholder={text('१० अंकी नंबर', '10-digit number')}
                    maxLength={10}
                    aria-invalid={!!error}
                    aria-describedby={error ? 'login-error' : 'mobile-help'}
                    required
                  />
                </div>
                <small id="mobile-help">
                  {text('आम्ही SMS द्वारे OTP पाठवू.', 'We will send an OTP via SMS.')}
                </small>
              </label>

              <button className="login-btn" type="submit" disabled={!mobileValid || loading}>
                {loading ? (
                  <>
                    <span className="login-spinner" />
                    {text('पाठवत आहे…', 'Sending…')}
                  </>
                ) : (
                  text('OTP पाठवा', 'Send OTP')
                )}
              </button>
            </form>
          ) : (
            <form onSubmit={onLogin} noValidate>
              {devOtp && (
                <p style={{ marginBottom: 12, fontSize: 13, fontWeight: 700, color: 'var(--green-700)' }}>
                  Dev OTP: {devOtp}
                </p>
              )}
              <label className="login-field" htmlFor="otp">
                <span>{text('OTP', 'OTP')}</span>
                <input
                  id="otp"
                  ref={inputRef}
                  className={`login-otp${error ? ' has-error' : ''}`}
                  value={otp}
                  onChange={e => setOtp(e.target.value.replace(/\D/g, '').slice(0, 6))}
                  type="text"
                  inputMode="numeric"
                  autoComplete="one-time-code"
                  placeholder="••••••"
                  maxLength={6}
                  aria-invalid={!!error}
                  aria-describedby={error ? 'login-error' : undefined}
                  required
                />
              </label>

              <button className="login-btn" type="submit" disabled={!otpValid || loading}>
                {loading ? (
                  <>
                    <span className="login-spinner" />
                    {text('तपासत आहे…', 'Verifying…')}
                  </>
                ) : (
                  text('लॉगिन करा', 'Login')
                )}
              </button>

              <div className="login-actions">
                <button type="button" className="login-link" onClick={onChangeNumber}>
                  {text('नंबर बदला', 'Change number')}
                </button>
                <button
                  type="button"
                  className="login-link"
                  onClick={onResend}
                  disabled={resendIn > 0 || loading}
                >
                  {resendIn > 0
                    ? `${resendIn} ${text('सेकंदांत पुन्हा पाठवा', 's resend')}`
                    : text('OTP पुन्हा पाठवा', 'Resend OTP')}
                </button>
              </div>
            </form>
          )}

          {error && (
            <p id="login-error" className="login-error" role="alert">
              <svg viewBox="0 0 20 20" width="16" height="16" aria-hidden="true">
                <path
                  fill="currentColor"
                  d="M10 1.8a8.2 8.2 0 1 0 0 16.4 8.2 8.2 0 0 0 0-16.4Zm-.9 4.4h1.8v5H9.1v-5Zm0 6.6h1.8v1.8H9.1v-1.8Z"
                />
              </svg>
              {error}
            </p>
          )}

          {registerLink && (
            <p style={{ marginTop: 18, textAlign: 'center', fontSize: 14 }}>
              {registerLink}
            </p>
          )}
        </section>

        <p className="login-foot">
          {text(
            'पुढे जाऊन तुम्ही आमच्या अटी व गोपनीयता धोरणास सहमती देता.',
            'By continuing, you agree to our terms and privacy policy.',
          )}
        </p>
      </div>
    </main>
  )
}
