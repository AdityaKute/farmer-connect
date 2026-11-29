import { useEffect, useState, type ReactNode } from 'react'
import { NavLink, Outlet, useNavigate } from 'react-router-dom'
import { Icon, type IconName } from '../components/AppIcons'
import { Logo } from '../components/ui'
import { useAuth } from '../auth/AuthContext'
import type { AppRole } from '../types/auth'
import { apiRequest, type PaginatedResult } from '../services/api'
import { useLocale } from '../i18n/index.tsx'
import { useReducedMotion } from '../motion/ReducedMotionContext'

interface NavItem {
  mr: string
  en: string
  icon: IconName
  to: string
  bottomNav?: boolean
}

const navigation: Record<AppRole, NavItem[]> = {
  farmer: [
    { mr: 'मुख्यपृष्ठ', en: 'Home', icon: 'home', to: '/farmer/dashboard', bottomNav: true },
    { mr: 'बाजार', en: 'Market', icon: 'market', to: '/farmer/market', bottomNav: true },
    { mr: 'अपडेट्स', en: 'Updates', icon: 'updates', to: '/farmer/updates', bottomNav: true },
    { mr: 'शेत AI', en: 'Farm AI', icon: 'ai', to: '/farmer/ai', bottomNav: true },
    { mr: 'मतदान', en: 'Polls', icon: 'tasks', to: '/farmer/polls' },
    { mr: 'मदत निधी', en: 'Relief Fund', icon: 'scheme', to: '/farmer/fundraising' },
    { mr: 'प्रोफाइल', en: 'Profile', icon: 'profile', to: '/farmer/profile', bottomNav: true },
  ],
  admin: [
    { mr: 'डॅशबोर्ड', en: 'Dashboard', icon: 'home', to: '/admin/dashboard' },
    { mr: 'शेतकरी', en: 'Users', icon: 'users', to: '/admin/users' },
    { mr: 'अहवाल', en: 'Reports', icon: 'reports', to: '/admin/reports' },
    { mr: 'बाजार', en: 'Markets', icon: 'market', to: '/admin/markets' },
    { mr: 'माहिती', en: 'Content', icon: 'updates', to: '/admin/content' },
    { mr: 'सेटिंग्ज', en: 'Settings', icon: 'settings', to: '/admin/settings' },
  ],
}

interface NotificationRow {
  id: string
  title: string
  message: string
  read: boolean
}

export function RoleLayout({ role }: { role: AppRole }) {
  const { user, logout } = useAuth()
  const { locale, setLocale, t } = useLocale()
  const { userReducedMotion, setUserReducedMotion } = useReducedMotion()
  const navigate = useNavigate()
  const [mobileMenu, setMobileMenu] = useState(false)
  const [notificationsOpen, setNotificationsOpen] = useState(false)
  const [notifications, setNotifications] = useState<NotificationRow[]>([])
  const [unreadCount, setUnreadCount] = useState(0)

  const items = navigation[role]
  const mobileBottomItems = items.filter(i => i.bottomNav)

  const fetchNotifications = async () => {
    try {
      const res = await apiRequest<PaginatedResult<NotificationRow>>('/api/notifications?page=1&page_size=20')
      const rows = Array.isArray(res?.items) ? res.items : []
      setNotifications(rows)
      setUnreadCount(rows.filter(item => !item.read).length)
    } catch {
      setNotifications([])
    }
  }

  useEffect(() => {
    if (!user) return
    void fetchNotifications()
  }, [user])

  useEffect(() => {
    if (!notificationsOpen) return
    void fetchNotifications()
    const onKey = (e: KeyboardEvent) => {
      if (e.key === 'Escape') setNotificationsOpen(false)
    }
    window.addEventListener('keydown', onKey)
    return () => window.removeEventListener('keydown', onKey)
  }, [notificationsOpen])

  useEffect(() => {
    if (!mobileMenu) return
    const onKey = (e: KeyboardEvent) => {
      if (e.key === 'Escape') setMobileMenu(false)
    }
    window.addEventListener('keydown', onKey)
    return () => window.removeEventListener('keydown', onKey)
  }, [mobileMenu])

  const markRead = async (id: string) => {
    const wasUnread = notifications.some(n => n.id === id && !n.read)
    setNotifications(prev => prev.map(n => (n.id === id ? { ...n, read: true } : n)))
    if (wasUnread) setUnreadCount(c => Math.max(0, c - 1))
    try {
      await apiRequest(`/api/notifications/${id}/read`, { method: 'PATCH' })
    } catch {
      // optimistic update kept cleanly
    }
  }

  const markAllRead = async () => {
    setNotifications(prev => prev.map(n => ({ ...n, read: true })))
    setUnreadCount(0)
    try {
      await apiRequest('/api/notifications/read-all', { method: 'POST' })
    } catch {
      // ignore
    }
  }

  const initials = user?.name
    ? user.name.trim().split(/\s+/).slice(0, 2).map(part => part[0]).join('').toUpperCase()
    : role === 'admin' ? 'AD' : 'रा'

  const roleBadge = role === 'admin'
    ? [t('प्रशासन कार्यक्षेत्र', 'Administration'), t('प्रशासक', 'Admin')]
    : [t('शेतकरी अॅप', 'Farmer application'), t('शेतकरी', 'Farmer')]

  const renderLinks = (list: NavItem[], mobile = false) =>
    list.map(item => (
      <NavLink
        key={item.to}
        to={item.to}
        className={({ isActive }) => (isActive ? 'active' : '')}
        onClick={() => mobile && setMobileMenu(false)}
      >
        <Icon name={item.icon} />
        <span>{locale === 'en' ? item.en : item.mr}</span>
        {!mobile && <i />}
      </NavLink>
    ))

  return (
    <div className={`app role-${role}`}>
      <aside className={`sidebar ${mobileMenu ? 'open' : ''}`}>
        <div className="sidebar-head">
          <Logo />
          <button
            type="button"
            className="close-menu"
            onClick={() => setMobileMenu(false)}
            aria-label={t('मेनू बंद करा', 'Close menu')}
          >
            <Icon name="close" />
          </button>
        </div>
        <div className="role-badge">
          <span>{roleBadge[0]}</span>
          <b>{roleBadge[1]}</b>
        </div>
        <nav aria-label={t('मुख्य नेव्हिगेशन', 'Primary navigation')}>{renderLinks(items)}</nav>
        <div className="sidebar-help">
          <Icon name="ai" />
          <div>
            <b>{t('मदत हवी आहे?', 'Need help?')}</b>
            <span>{t('सहाय्य सकाळी ८ ते रात्री ८', 'Support available 8am–8pm')}</span>
          </div>
        </div>
        <button
          type="button"
          className="sidebar-user"
          onClick={() => {
            setMobileMenu(false)
            navigate(role === 'admin' ? '/admin/settings' : '/farmer/profile')
          }}
        >
          <div className="avatar small">{initials}</div>
          <div>
            <b>{user?.name || roleBadge[1]}</b>
            <span>{roleBadge[1]} {t('खाते', 'account')}</span>
          </div>
          <Icon name="chevron" size={15} />
        </button>
        <button className="sidebar-logout" onClick={() => void logout()} type="button">
          {t('लॉगआउट', 'Logout')}
        </button>
      </aside>
      {mobileMenu && (
        <button
          type="button"
          className="scrim"
          onClick={() => setMobileMenu(false)}
          aria-label={t('मेनू बंद करा', 'Close menu')}
        />
      )}
      <main>
        <header className="topbar">
          <button
            type="button"
            className="menu-btn"
            onClick={() => setMobileMenu(true)}
            aria-label={t('मेनू उघडा', 'Open menu')}
          >
            <Icon name="menu" />
          </button>
          <div className="mobile-logo">
            <Logo />
          </div>
          <div className="top-actions">
            <button
              className="language"
              type="button"
              onClick={() => setUserReducedMotion(!userReducedMotion)}
              aria-pressed={userReducedMotion}
              title={t('कमी अ‍ॅनिमेशन', 'Reduced motion')}
            >
              {userReducedMotion ? t('मोशन: बंद', 'Motion: Off') : t('मोशन: चालू', 'Motion: On')}
            </button>
            <button className="language" type="button" onClick={() => setLocale(locale === 'mr' ? 'en' : 'mr')}>
              {locale === 'mr' ? 'मराठी' : 'English'} <Icon name="chevron" size={13} />
            </button>
            <button
              className="notification"
              type="button"
              aria-label={t('सूचना', 'Notifications')}
              onClick={() => setNotificationsOpen(value => !value)}
            >
              <Icon name="bell" />
              {unreadCount > 0 && <i aria-label={`${unreadCount}`} />}
            </button>
            <div className="top-avatar">{initials}</div>
          </div>
        </header>
        {notificationsOpen && (
          <div className="notification-panel" role="dialog" aria-label={t('सूचना', 'Notifications')}>
            <div className="notification-panel-head">
              <b>{t('सूचना', 'Notifications')} ({unreadCount})</b>
              <div style={{ display: 'flex', gap: 8, alignItems: 'center' }}>
                {unreadCount > 0 && (
                  <button
                    type="button"
                    style={{ fontSize: 12, color: 'var(--green-700)', fontWeight: 700 }}
                    onClick={() => void markAllRead()}
                  >
                    {t('सर्व वाचलेले करा', 'Mark all read')}
                  </button>
                )}
                <button
                  type="button"
                  onClick={() => setNotificationsOpen(false)}
                  aria-label={t('सूचना बंद करा', 'Close notifications')}
                >
                  <Icon name="close" size={18} />
                </button>
              </div>
            </div>
            {notifications.length === 0 ? (
              <p className="notification-empty">
                {t('कोणत्याही नवीन सूचना नाहीत.', 'There are no new notifications.')}
              </p>
            ) : (
              notifications.map(item => (
                <button
                  type="button"
                  className={`notification-item${item.read ? '' : ' unread'}`}
                  key={item.id}
                  onClick={() => void markRead(item.id)}
                >
                  <b>{item.title}</b>
                  <span>{item.message}</span>
                </button>
              ))
            )}
          </div>
        )}
        <Outlet />
      </main>
      {role === 'farmer' && (
        <nav className="bottom-nav" aria-label={t('तळ नेव्हिगेशन', 'Bottom navigation')}>
          {renderLinks(mobileBottomItems, true)}
        </nav>
      )}
    </div>
  )
}

export function FarmerLayout(): ReactNode {
  return <RoleLayout role="farmer" />
}

export function AdminLayout(): ReactNode {
  return <RoleLayout role="admin" />
}
