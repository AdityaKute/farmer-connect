import { createContext, useContext, useEffect, useMemo, useState, type ReactNode } from 'react'
import {
  apiRequest,
  onApiSessionExpired,
  refreshSessionToken,
  requestOtp,
  setAccessToken,
  verifyOtp,
} from '../services/api'
import { normalizeRole, type AppRole, type AuthUser } from '../types/auth'

interface AuthContextValue {
  user: AuthUser | null
  role: AppRole | null
  isLoading: boolean
  needsOnboarding: boolean
  requestOtp: (mobile: string) => Promise<{ message: string; developmentOtp?: string }>
  verifyOtp: (mobile: string, otp: string) => Promise<AuthUser>
  registerFarmer: (payload: {
    name: string
    mobile: string
    district: string
    taluka: string
    village?: string
    crops?: string
    landAcres?: number
    irrigation?: string
  }) => Promise<AuthUser>
  updateProfile: (payload: Partial<AuthUser>) => Promise<AuthUser>
  logout: () => Promise<void>
}

const AuthContext = createContext<AuthContextValue | null>(null)

export function AuthProvider({ children }: { children: ReactNode }) {
  const [user, setUser] = useState<AuthUser | null>(null)
  const [isLoading, setIsLoading] = useState(true)
  const [needsOnboarding, setNeedsOnboarding] = useState(false)

  useEffect(() => {
    onApiSessionExpired(() => {
      setUser(null)
      setNeedsOnboarding(false)
    })
    return () => onApiSessionExpired(null)
  }, [])

  useEffect(() => {
    const restoreSession = async () => {
      try {
        const refreshed = await refreshSessionToken()
        if (!refreshed) {
          setUser(null)
          return
        }
        const profile = await apiRequest<AuthUser>('/api/auth/me')
        if (!normalizeRole(profile.role)) {
          setAccessToken(null)
          setUser(null)
        } else {
          setUser(profile)
        }
      } catch {
        setAccessToken(null)
        setUser(null)
      } finally {
        setIsLoading(false)
      }
    }
    void restoreSession()
  }, [])

  const login = async (mobile: string, otp: string) => {
    const result = await verifyOtp(mobile, otp)
    setAccessToken(result.token)
    if (result.refreshToken && typeof sessionStorage !== 'undefined') {
      sessionStorage.setItem('fc-refresh-token', result.refreshToken)
    }
    const authenticated: AuthUser = {
      id: result.id,
      name: result.name,
      mobile: result.mobile,
      role: result.role,
      district: result.district,
      taluka: result.taluka,
      village: result.village,
      crops: result.crops,
      landAcres: result.landAcres,
      irrigation: result.irrigation,
    }
    setUser(authenticated)
    setNeedsOnboarding(Boolean(result.isNewUser && normalizeRole(result.role) === 'farmer'))
    return authenticated
  }

  const registerFarmer = async (payload: {
    name: string
    mobile: string
    district: string
    taluka: string
    village?: string
    crops?: string
    landAcres?: number
    irrigation?: string
  }) => {
    const res = await apiRequest<{ token: string; user: AuthUser }>('/api/auth/register', {
      method: 'POST',
      body: JSON.stringify(payload),
    })
    if (res.token) setAccessToken(res.token)
    setUser(res.user)
    setNeedsOnboarding(false)
    return res.user
  }

  const updateProfile = async (payload: Partial<AuthUser>) => {
    const updated = await apiRequest<AuthUser>('/api/auth/me', {
      method: 'PATCH',
      body: JSON.stringify(payload),
    })
    setUser(updated)
    return updated
  }

  const logout = async () => {
    try {
      await apiRequest('/api/auth/logout', { method: 'POST' })
    } finally {
      setAccessToken(null)
      if (typeof sessionStorage !== 'undefined') {
        sessionStorage.removeItem('fc-refresh-token')
      }
      setUser(null)
      setNeedsOnboarding(false)
    }
  }

  const role = useMemo(() => (user ? normalizeRole(user.role) : null), [user])

  return (
    <AuthContext.Provider
      value={{
        user,
        role,
        isLoading,
        needsOnboarding,
        requestOtp,
        verifyOtp: login,
        registerFarmer,
        updateProfile,
        logout,
      }}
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
