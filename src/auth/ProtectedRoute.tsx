import { Navigate, Outlet, useLocation } from 'react-router-dom'
import { useAuth } from './AuthContext'
import type { AppRole } from '../types/auth'

export function ProtectedRoute({ roles }: { roles?: AppRole[] }) {
  const { user, role, isLoading } = useAuth()
  const location = useLocation()

  if (isLoading) return <div className="auth-loading">लोड होत आहे...</div>
  if (!user) return <Navigate to="/login" replace state={{ from: location.pathname }} />
  if (roles && role && !roles.includes(role)) {
    return <Navigate to={`/${role === 'agent' ? 'agent' : role}/dashboard`} replace />
  }
  return <Outlet />
}
