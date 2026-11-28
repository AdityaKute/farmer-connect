import { Navigate, Route, Routes, useNavigate } from 'react-router-dom'
import { AuthProvider, useAuth } from './auth/AuthContext'
import { LoginPage } from './auth/LoginPage'
import { ProtectedRoute } from './auth/ProtectedRoute'
import { NotFound } from './components/NotFound'
import { AdminLayout, AgentLayout, FarmerLayout } from './layouts/RoleLayout'
import { FarmerDashboard } from './features/farmer/pages/FarmerDashboard'
import { FarmerMarket } from './features/farmer/pages/FarmerMarket'
import { FarmerUpdates } from './features/farmer/pages/FarmerUpdates'
import { FarmerAi } from './features/farmer/pages/FarmerAi'
import { FarmerProfile } from './features/farmer/pages/FarmerProfile'
import { AgentDashboard } from './features/agent/pages/AgentDashboard'
import { AgentTasks } from './features/agent/pages/AgentTasks'
import { AgentSubmit } from './features/agent/pages/AgentSubmit'
import { AgentHistory } from './features/agent/pages/AgentHistory'
import { AgentProfile } from './features/agent/pages/AgentProfile'
import { AdminDashboard } from './features/admin/pages/AdminDashboard'
import { AdminManagement } from './features/admin/pages/AdminManagement'
import { LanguageSelect } from './features/onboarding/LanguageSelect'
import { FarmerRegister } from './features/auth/FarmerRegister'
import { AgentRegister } from './features/auth/AgentRegister'
import { AgentPending } from './features/auth/AgentPending'
import { FarmerPolls } from './features/farmer/pages/FarmerPolls'
import { FarmerFundraising } from './features/farmer/pages/FarmerFundraising'
import { LocaleProvider } from './i18n/index.tsx'

function RoleRoot() {
  const { role, isLoading } = useAuth()
  if (isLoading) return <div className="auth-loading">लोड होत आहे...</div>
  if (!role) {
    const langChosen = localStorage.getItem('farmer-connect-language-chosen')
    return <Navigate to={langChosen ? '/login' : '/language'} replace />
  }
  return <Navigate to={`/${role === 'agent' ? 'agent' : role}/dashboard`} replace />
}

export default function App() {
  return (
    <LocaleProvider>
    <AuthProvider>
      <Routes>
        <Route path="/language" element={<LanguageSelect/>}/>
        <Route path="/login" element={<LoginPage/>}/>
        <Route path="/register/farmer" element={<FarmerRegister/>}/>
        <Route path="/register/agent" element={<AgentRegister/>}/>
        <Route path="/register/agent/pending" element={<AgentPending/>}/>
        <Route path="/" element={<RoleRoot/>}/>

        <Route element={<ProtectedRoute roles={['farmer']}/>}>
          <Route element={<FarmerLayout/>}>
            <Route path="/farmer/dashboard" element={<FarmerDashboard/>}/>
            <Route path="/farmer/market" element={<FarmerMarket/>}/>
            <Route path="/farmer/updates" element={<FarmerUpdates/>}/>
            <Route path="/farmer/ai" element={<FarmerAi/>}/>
            <Route path="/farmer/polls" element={<FarmerPolls/>}/>
            <Route path="/farmer/fundraising" element={<FarmerFundraising/>}/>
            <Route path="/farmer/profile" element={<FarmerProfile/>}/>
          </Route>
        </Route>

        <Route element={<ProtectedRoute roles={['agent']}/>}>
          <Route element={<AgentLayout/>}>
            <Route path="/agent/dashboard" element={<AgentDashboard/>}/>
            <Route path="/agent/tasks" element={<AgentTasks/>}/>
            <Route path="/agent/reports/new" element={<AgentSubmit/>}/>
            <Route path="/agent/reports/history" element={<AgentHistory/>}/>
            <Route path="/agent/profile" element={<AgentProfile/>}/>
          </Route>
        </Route>

        <Route element={<ProtectedRoute roles={['admin']}/>}>
          <Route element={<AdminLayout/>}>
            <Route path="/admin/dashboard" element={<AdminDashboard/>}/>
            <Route path="/admin/users" element={<AdminManagement page="users"/>}/>
            <Route path="/admin/agents" element={<AdminManagement page="agents"/>}/>
            <Route path="/admin/reports" element={<AdminManagement page="reports"/>}/>
            <Route path="/admin/markets" element={<AdminManagement page="markets"/>}/>
            <Route path="/admin/content" element={<AdminManagement page="content"/>}/>
            <Route path="/admin/settings" element={<AdminManagement page="settings"/>}/>
          </Route>
        </Route>

        <Route path="/unauthorized" element={<UnauthorizedPage/>}/>
        <Route path="*" element={<NotFound/>}/>
      </Routes>
    </AuthProvider>
    </LocaleProvider>
  )
}

function UnauthorizedPage() {
  const { role } = useAuth()
  const navigate = useNavigate()
  return <main className="login-page"><section className="login-card card"><h1>प्रवेश नाही</h1><p className="muted">या पृष्ठासाठी तुमची भूमिका अनुमत नाही.</p><button className="primary-btn" onClick={()=>navigate(role ? `/${role === 'agent' ? 'agent' : role}/dashboard` : '/login')}>मागील पृष्ठ</button></section></main>
}
