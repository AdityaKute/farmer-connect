import { Suspense, lazy } from 'react'
import { Navigate, Route, Routes, useNavigate } from 'react-router-dom'
import { AuthProvider, useAuth } from './auth/AuthContext'
import { LoginPage } from './auth/LoginPage'
import { ProtectedRoute } from './auth/ProtectedRoute'
import { NotFound } from './components/NotFound'
import { FarmerLayout, AdminLayout } from './layouts/RoleLayout'
import { FarmerDashboard } from './features/farmer/pages/FarmerDashboard'
import { FarmerMarket } from './features/farmer/pages/FarmerMarket'
import { FarmerUpdates } from './features/farmer/pages/FarmerUpdates'
import { FarmerAi } from './features/farmer/pages/FarmerAi'
import { FarmerProfile } from './features/farmer/pages/FarmerProfile'
import { FarmerPolls } from './features/farmer/pages/FarmerPolls'
import { FarmerFundraising } from './features/farmer/pages/FarmerFundraising'
import { LanguageSelect } from './features/onboarding/LanguageSelect'
import { FarmerRegister } from './features/auth/FarmerRegister'
import { LocaleProvider, useLocale } from './i18n/index.tsx'
import { ReducedMotionProvider } from './motion/ReducedMotionContext'

const AdminDashboard = lazy(() =>
  import('./features/admin/pages/AdminDashboard').then(m => ({ default: m.AdminDashboard })),
)
const AdminManagement = lazy(() =>
  import('./features/admin/pages/AdminManagement').then(m => ({ default: m.AdminManagement })),
)

function RoleRoot() {
  const { role, isLoading, needsOnboarding, user } = useAuth()
  const { t } = useLocale()
  if (isLoading) return <div className="auth-loading">{t('लोड होत आहे...', 'Loading...')}</div>
  if (!role) {
    const langChosen = localStorage.getItem('farmer-connect-language-chosen')
    return <Navigate to={langChosen ? '/login' : '/language'} replace />
  }
  if (needsOnboarding && role === 'farmer' && user) {
    return <Navigate to={`/register/farmer?mobile=${encodeURIComponent(user.mobile)}`} replace />
  }
  return <Navigate to={`/${role}/dashboard`} replace />
}

function AdminLoadingFallback() {
  const { t } = useLocale()
  return <div className="auth-loading">{t('प्रशासन पॅनेल लोड होत आहे...', 'Loading admin portal...')}</div>
}

export default function App() {
  return (
    <ReducedMotionProvider>
      <LocaleProvider>
        <AuthProvider>
          <Routes>
            <Route path="/language" element={<LanguageSelect />} />
            <Route path="/login" element={<LoginPage />} />
            <Route path="/register/farmer" element={<FarmerRegister />} />
            <Route path="/" element={<RoleRoot />} />

            <Route element={<ProtectedRoute roles={['farmer']} />}>
              <Route element={<FarmerLayout />}>
                <Route path="/farmer/dashboard" element={<FarmerDashboard />} />
                <Route path="/farmer/market" element={<FarmerMarket />} />
                <Route path="/farmer/updates" element={<FarmerUpdates />} />
                <Route path="/farmer/ai" element={<FarmerAi />} />
                <Route path="/farmer/polls" element={<FarmerPolls />} />
                <Route path="/farmer/fundraising" element={<FarmerFundraising />} />
                <Route path="/farmer/profile" element={<FarmerProfile />} />
              </Route>
            </Route>

            <Route element={<ProtectedRoute roles={['admin']} />}>
              <Route element={<AdminLayout />}>
                <Route
                  path="/admin/dashboard"
                  element={
                    <Suspense fallback={<AdminLoadingFallback />}>
                      <AdminDashboard />
                    </Suspense>
                  }
                />
                <Route
                  path="/admin/users"
                  element={
                    <Suspense fallback={<AdminLoadingFallback />}>
                      <AdminManagement page="users" />
                    </Suspense>
                  }
                />
                <Route
                  path="/admin/reports"
                  element={
                    <Suspense fallback={<AdminLoadingFallback />}>
                      <AdminManagement page="reports" />
                    </Suspense>
                  }
                />
                <Route
                  path="/admin/markets"
                  element={
                    <Suspense fallback={<AdminLoadingFallback />}>
                      <AdminManagement page="markets" />
                    </Suspense>
                  }
                />
                <Route
                  path="/admin/content"
                  element={
                    <Suspense fallback={<AdminLoadingFallback />}>
                      <AdminManagement page="content" />
                    </Suspense>
                  }
                />
                <Route
                  path="/admin/settings"
                  element={
                    <Suspense fallback={<AdminLoadingFallback />}>
                      <AdminManagement page="settings" />
                    </Suspense>
                  }
                />
              </Route>
            </Route>

            <Route path="/unauthorized" element={<UnauthorizedPage />} />
            <Route path="*" element={<NotFound />} />
          </Routes>
        </AuthProvider>
      </LocaleProvider>
    </ReducedMotionProvider>
  )
}

function UnauthorizedPage() {
  const { role } = useAuth()
  const { t } = useLocale()
  const navigate = useNavigate()
  return (
    <main className="login-page">
      <section className="login-card card">
        <h1>{t('प्रवेश नाही', 'Access Denied')}</h1>
        <p className="muted">
          {t('या पृष्ठासाठी तुमची भूमिका अनुमत नाही.', 'Your role does not have permission for this page.')}
        </p>
        <button
          className="primary-btn"
          style={{ marginTop: 16 }}
          onClick={() => navigate(role ? `/${role}/dashboard` : '/login')}
        >
          {t('मागील पृष्ठ', 'Go Back')}
        </button>
      </section>
    </main>
  )
}
