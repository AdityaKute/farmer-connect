import { createContext, useContext, useEffect, useMemo, useState, type ReactNode } from 'react'
import { apiRequest, requestOtp, verifyOtp } from '../services/api'
import { normalizeRole, type AppRole, type AuthUser } from '../types/auth'

interface AuthContextValue {
  user: AuthUser | null
  role: AppRole | null
  isLoading: boolean
  requestOtp: (mobile: string) => Promise<{ message: string; developmentOtp?: string }>
  verifyOtp: (mobile: string, otp: string) => Promise<AuthUser>
  logout: () => Promise<void>
}

const AuthContext = createContext<AuthContextValue | null>(null)

export function AuthProvider({ children }: { children: ReactNode }) {
  const [user, setUser] = useState<AuthUser | null>(null)
  const [isLoading, setIsLoading] = useState(true)

  useEffect(() => {
    const restoreSession = async () => {
      const token = localStorage.getItem('farmer-connect-token')
      if (!token) {
        setIsLoading(false)
        return
      }
      try {
        const profile = await apiRequest<AuthUser & { role: string }>('/api/auth/me')
        setUser({ ...profile, role: profile.role as AuthUser['role'] })
      } catch {
        localStorage.removeItem('farmer-connect-token')
        setUser(null)
      } finally {
        setIsLoading(false)
      }
    }
    void restoreSession()
  }, [])

  const login = async (mobile: string, otp: string) => {
    const result = await verifyOtp(mobile, otp)
    localStorage.setItem('farmer-connect-token', result.token)
    const authenticated = {
      name: result.name,
      mobile: result.mobile,
      role: result.role as AuthUser['role'],
    }
    setUser(authenticated)
    return authenticated
  }

  const logout = async () => {
    try {
      await apiRequest('/api/auth/logout', { method: 'POST' })
    } finally {
      localStorage.removeItem('farmer-connect-token')
      setUser(null)
    }
  }

  const role = useMemo(() => (user ? normalizeRole(user.role) : null), [user])

  return (
    <AuthContext.Provider
      value={{ user, role, isLoading, requestOtp, verifyOtp: login, logout }}
    >
      {children}
    </AuthContext.Provider>
  )
}

export function useAuth() {
  const context = useContext(AuthContext)
  if (!context) throw new Error('useAuth must be used within AuthProvider')
  return context
}
