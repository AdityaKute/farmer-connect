import { useEffect, useState, type ReactNode } from 'react'
import { NavLink, Outlet, useNavigate } from 'react-router-dom'
import { Icon, type IconName } from '../components/AppIcons'
import { Logo } from '../components/ui'
import { useAuth } from '../auth/AuthContext'
import type { AppRole } from '../types/auth'
import { apiRequest } from '../services/api'
import { useLocale } from '../i18n/index.tsx'

const navigation: Record<AppRole, { label: string; icon: IconName; to: string }[]> = {
  farmer: [
    { label: 'मुख्यपृष्ठ', icon: 'home', to: '/farmer/dashboard' },
    { label: 'बाजार', icon: 'market', to: '/farmer/market' },
    { label: 'अपडेट्स', icon: 'updates', to: '/farmer/updates' },
    { label: 'कृषी AI', icon: 'ai', to: '/farmer/ai' },
    { label: 'प्रोफाइल', icon: 'profile', to: '/farmer/profile' },
  ],
  agent: [
    { label: 'मुख्यपृष्ठ', icon: 'home', to: '/agent/dashboard' },
    { label: 'कामे', icon: 'tasks', to: '/agent/tasks' },
    { label: 'अहवाल नोंदवा', icon: 'submit', to: '/agent/reports/new' },
    { label: 'इतिहास', icon: 'history', to: '/agent/reports/history' },
    { label: 'प्रोफाइल', icon: 'profile', to: '/agent/profile' },
  ],
  admin: [
    { label: 'डॅशबोर्ड', icon: 'home', to: '/admin/dashboard' },
    { label: 'शेतकरी', icon: 'users', to: '/admin/users' },
    { label: 'शेतसहकारी', icon: 'profile', to: '/admin/agents' },
    { label: 'अहवाल', icon: 'reports', to: '/admin/reports' },
    { label: 'बाजार', icon: 'market', to: '/admin/markets' },
    { label: 'माहिती', icon: 'updates', to: '/admin/content' },
    { label: 'सेटिंग्ज', icon: 'settings', to: '/admin/settings' },
  ],
}

export function RoleLayout({ role }: { role: AppRole }) {
  const { user, logout } = useAuth()
  const { locale, setLocale, t } = useLocale()
  const navigate = useNavigate()
  const [mobileMenu, setMobileMenu] = useState(false)
  const [notificationsOpen, setNotificationsOpen] = useState(false)
  const [notifications, setNotifications] = useState<Array<{ id: number; title: string; message: string; read: boolean }>>([])
  const [unreadCount, setUnreadCount] = useState(0)
  const items = navigation[role]

  useEffect(() => {
    if (!notificationsOpen) return
    apiRequest<Array<{ id: number; title: string; message: string; read: boolean }>>('/api/notifications')
      .then(items => {
        setNotifications(items)
        setUnreadCount(items.filter(item => !item.read).length)
      })
      .catch(() => setNotifications([]))
  }, [notificationsOpen])

  const toggleLocale = () => {
    const next = locale === 'mr' ? 'en' : 'mr'
    setLocale(next)
    localStorage.setItem('farmer-connect-locale', next)
  }
  const initials = user?.name
    ? user.name.trim().split(/\s+/).slice(0, 2).map(part => part[0]).join('').toUpperCase()
    : role === 'admin' ? 'AD' : role === 'agent' ? 'सु' : 'रा'
  const roleBadge = role === 'admin'
    ? [t('प्रशासन कार्यक्षेत्र','Administration'), t('प्रशासक','Admin')]
    : role === 'agent'
      ? [t('क्षेत्रीय कार्यक्षेत्र','Field operations'), t('शेतसहकारी','ShetSahakari')]
      : [t('शेतकरी अॅप','Farmer application'), t('शेतकरी','Farmer')]

  const labelMap: Record<string,string> = locale === 'en' ? {
    'मुख्यपृष्ठ':'Home','बाजार':'Market','अपडेट्स':'Updates','कृषी AI':'Farm AI','प्रोफाइल':'Profile',
    'कामे':'Tasks','अहवाल नोंदवा':'Submit','इतिहास':'History','डॅशबोर्ड':'Dashboard','शेतकरी':'Users',
    'शेतसहकारी':'Agents','अहवाल':'Reports','माहिती':'Content','सेटिंग्ज':'Settings',
  } : {}

  const navItems = (mobile = false) => items.map(item => (
    <NavLink
      key={item.to}
      to={item.to}
      className={({ isActive }) => isActive ? 'active' : ''}
      onClick={() => mobile && setMobileMenu(false)}
    >
      <Icon name={item.icon}/>
      <span>{labelMap[item.label] || item.label}</span>
      {!mobile && <i/>}
    </NavLink>
  ))

  return (
    <div className={`app role-${role}`}>
      <aside className={`sidebar ${mobileMenu ? 'open' : ''}`}>
        <div className="sidebar-head">
          <Logo/>
          <button className="close-menu" onClick={() => setMobileMenu(false)} aria-label="मेनू बंद करा"><Icon name="close"/></button>
        </div>
        <div className="role-badge"><span>{roleBadge[0]}</span><b>{roleBadge[1]}</b></div>
        <nav>{navItems()}</nav>
        <div className="sidebar-help"><Icon name="ai"/><div><b>{t('मदत हवी आहे?','Need help?')}</b><span>{t('सहाय्य सकाळी ८ ते रात्री ८','Support available 8am–8pm')}</span></div></div>
        <button className="sidebar-user" onClick={() => navigate(`/${role}/profile`)} title={t('प्रोफाइल','Profile')}>
          <div className="avatar small">{initials}</div>
          <div><b>{user?.name || roleBadge[1]}</b><span>{roleBadge[1]} {t('खाते','account')}</span></div>
          <Icon name="chevron" size={15}/>
        </button>
        <button className="sidebar-logout" onClick={() => void logout()} type="button">{t('लॉगआउट','Logout')}</button>
      </aside>
      {mobileMenu && <button className="scrim" onClick={() => setMobileMenu(false)} aria-label="मेनू बंद करा"/>}
      <main>
        <header className="topbar">
          <button className="menu-btn" onClick={() => setMobileMenu(true)} aria-label="मेनू उघडा"><Icon name="menu"/></button>
          <div className="mobile-logo"><Logo/></div>
          <div className="top-actions">
            <button className="language" type="button" onClick={toggleLocale}>{locale === 'mr' ? 'मराठी' : 'English'} <Icon name="chevron" size={13}/></button>
            <button className="notification" type="button" aria-label={t('सूचना','Notifications')} onClick={() => setNotificationsOpen(value => !value)}><Icon name="bell"/>{unreadCount > 0 && <i/>}</button>
            <div className="top-avatar">{initials}</div>
          </div>
        </header>
        {notificationsOpen && <div className="notification-panel">
          <div className="notification-panel-head"><b>{t('सूचना','Notifications')}</b><button type="button" onClick={() => setNotificationsOpen(false)} aria-label={t('सूचना बंद करा','Close notifications')}><Icon name="close" size={18}/></button></div>
          {notifications.length === 0 ? <p className="notification-empty">{t('कोणत्याही नवीन सूचना नाहीत.','There are no new notifications.')}</p> : notifications.map(item =>
            <button
              type="button"
              className={`notification-item${item.read ? '' : ' unread'}`}
              key={item.id}
              onClick={() => {
                setNotifications(items => items.map(current => current.id === item.id ? { ...current, read: true } : current))
                setUnreadCount(count => Math.max(0, count - (item.read ? 0 : 1)))
              }}
            >
              <b>{item.title}</b><span>{item.message}</span>
            </button>
          )}
        </div>}
        <Outlet/>
      </main>
      {role !== 'admin' && <nav className="bottom-nav">{navItems(true)}</nav>}
    </div>
  )
}

export function FarmerLayout(): ReactNode { return <RoleLayout role="farmer"/> }
export function AgentLayout(): ReactNode { return <RoleLayout role="agent"/> }
export function AdminLayout(): ReactNode { return <RoleLayout role="admin"/> }
