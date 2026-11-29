import { useEffect, useRef, useState, type FormEvent } from 'react'
import { Icon } from '../../../components/AppIcons'
import { Card, ConfirmDialog, ErrorState, SkeletonBox } from '../../../components/ui'
import { useLocale } from '../../../i18n/index.tsx'
import { apiRequest, ApiError } from '../../../services/api'
import { usePageEntrance } from '../../../motion/useGsap'
import { useReducedMotion } from '../../../motion/ReducedMotionContext'

interface ConversationRow {
  id: string
  title: string
}

interface MessageRow {
  id: string
  role: 'user' | 'assistant'
  content: string
}

export function FarmerAi() {
  const { locale, t } = useLocale()
  const { reducedMotion } = useReducedMotion()
  const scopeRef = useRef<HTMLDivElement>(null)
  const timerRef = useRef<number | null>(null)

  const [loading, setLoading] = useState(true)
  const [error, setError] = useState('')
  const [configured, setConfigured] = useState(true)
  const [conversations, setConversations] = useState<ConversationRow[]>([])
  const [activeId, setActiveId] = useState<string | null>(null)
  const [messages, setMessages] = useState<MessageRow[]>([])
  const [input, setInput] = useState('')
  const [sending, setSending] = useState(false)
  const [streamingId, setStreamingId] = useState<string | null>(null)
  const [visibleWords, setVisibleWords] = useState('')
  const [confirmDeleteId, setConfirmDeleteId] = useState<string | null>(null)

  usePageEntrance(scopeRef, [loading])

  useEffect(() => {
    return () => {
      if (timerRef.current !== null) window.clearInterval(timerRef.current)
    }
  }, [])

  const loadConversations = async () => {
    setLoading(true)
    setError('')
    try {
      const res = await apiRequest<{ configured: boolean; items: ConversationRow[] }>('/api/ai/conversations')
      setConfigured(res.configured !== false)
      const list = Array.isArray(res?.items) ? res.items : []
      setConversations(list)
      const nextActive = activeId && list.some(c => c.id === activeId) ? activeId : list[0]?.id || null
      setActiveId(nextActive)
      if (nextActive) {
        const msgRes = await apiRequest<{ items: MessageRow[] }>(`/api/ai/conversations/${nextActive}/messages`)
        setMessages(Array.isArray(msgRes?.items) ? msgRes.items : [])
      } else {
        setMessages([])
      }
    } catch (err) {
      setError(err instanceof ApiError ? err.localized(locale) : t('सहाय्यक लोड करता आला नाही.', 'Unable to load Farm AI.'))
    } finally {
      setLoading(false)
    }
  }

  useEffect(() => {
    void loadConversations()
  }, [])

  const selectConversation = async (id: string) => {
    setActiveId(id)
    try {
      const res = await apiRequest<{ items: MessageRow[] }>(`/api/ai/conversations/${id}/messages`)
      setMessages(Array.isArray(res?.items) ? res.items : [])
    } catch {
      setMessages([])
    }
  }

  const createNewChat = async () => {
    try {
      const created = await apiRequest<ConversationRow>('/api/ai/conversations', {
        method: 'POST',
        body: JSON.stringify({ title: t('नवीन चर्चा', 'New Chat') }),
      })
      setConversations(prev => [created, ...prev])
      setActiveId(created.id)
      setMessages([])
    } catch {
      // ignore
    }
  }

  const deleteChat = async () => {
    if (!confirmDeleteId) return
    const target = confirmDeleteId
    setConfirmDeleteId(null)
    try {
      await apiRequest(`/api/ai/conversations/${target}`, { method: 'DELETE' })
      await loadConversations()
    } catch {
      // ignore
    }
  }

  const startStream = (msg: MessageRow) => {
    if (timerRef.current !== null) window.clearInterval(timerRef.current)
    if (reducedMotion || !msg.content) {
      setStreamingId(null)
      setVisibleWords('')
      return
    }
    const words = msg.content.split(' ')
    let idx = 1
    setStreamingId(msg.id)
    setVisibleWords(words[0] || '')
    timerRef.current = window.setInterval(() => {
      idx++
      if (idx >= words.length) {
        if (timerRef.current !== null) window.clearInterval(timerRef.current)
        timerRef.current = null
        setStreamingId(null)
        setVisibleWords('')
      } else {
        setVisibleWords(words.slice(0, idx).join(' '))
      }
    }, 35)
  }

  const sendMessage = async (event?: FormEvent, preset?: string) => {
    event?.preventDefault()
    const content = (preset ?? input).trim()
    if (!content || sending || !configured) return
    if (!preset) setInput('')
    setSending(true)

    try {
      let convId = activeId
      if (!convId) {
        const created = await apiRequest<ConversationRow>('/api/ai/conversations', {
          method: 'POST',
          body: JSON.stringify({ title: content.slice(0, 32) }),
        })
        convId = created.id
        setConversations(prev => [created, ...prev])
        setActiveId(convId)
      }

      const res = await apiRequest<{ userMessage: MessageRow; assistantMessage: MessageRow }>(
        `/api/ai/conversations/${convId}/messages`,
        {
          method: 'POST',
          body: JSON.stringify({ content }),
        },
      )
      setMessages(prev => [...prev, res.userMessage, res.assistantMessage])
      startStream(res.assistantMessage)
    } catch (err) {
      if (err instanceof ApiError && err.code === 'AI_NOT_CONFIGURED') {
        setConfigured(false)
      } else {
        setError(err instanceof ApiError ? err.localized(locale) : t('संदेश पाठवता आला नाही.', 'Failed to send prompt.'))
      }
    } finally {
      setSending(false)
    }
  }

  return (
    <div ref={scopeRef} className="content chat-page">
      <div className="chat-shell" data-fc-enter>
        <div className="chat-header">
          <div className="ai-orb"><Icon name="ai" /></div>
          <div>
            <h2>{t('शेत AI सहाय्यक', 'Farm AI Assistant')}</h2>
            <span><i /> {configured ? t('सक्रिय', 'Ready') : t('कॉन्फिगर केलेले नाही', 'Not configured')}</span>
          </div>
          <div style={{ display: 'flex', gap: 8 }}>
            <button type="button" className="small-btn" onClick={() => void createNewChat()}>
              + {t('नवीन चर्चा', 'New chat')}
            </button>
            {activeId && (
              <button
                type="button"
                className="icon-btn"
                aria-label={t('चर्चा हटवा', 'Delete conversation')}
                onClick={() => setConfirmDeleteId(activeId)}
              >
                <Icon name="close" size={16} />
              </button>
            )}
          </div>
        </div>

        {conversations.length > 0 && (
          <div className="chips" style={{ padding: '8px 16px', margin: 0, borderBottom: '1px solid var(--line)' }}>
            {conversations.map(conv => (
              <button
                type="button"
                key={conv.id}
                className={conv.id === activeId ? 'active' : ''}
                onClick={() => void selectConversation(conv.id)}
              >
                {conv.title}
              </button>
            ))}
          </div>
        )}

        <div className="messages">
          {loading ? (
            <SkeletonBox height={140} />
          ) : error ? (
            <ErrorState message={error} onRetry={() => void loadConversations()} />
          ) : !configured ? (
            <Card style={{ padding: 24, background: 'var(--tint-amber-bg)' }}>
              <h3>{t('शेत AI सेवा अद्याप कॉन्फिगर केलेली नाही', 'Farm AI service is not configured')}</h3>
              <p className="muted" style={{ marginTop: 8 }}>
                {t(
                  'सर्व्हरवर AI_API_KEY व AI_PROVIDER सेट केल्यानंतर थेट पीक सल्ला सुरू होईल.',
                  'Configure AI_API_KEY and AI_PROVIDER on the backend server to unlock live agronomy advice.',
                )}
              </p>
            </Card>
          ) : messages.length === 0 ? (
            <div className="suggestions" style={{ marginLeft: 0 }}>
              <p>{t('सुचवलेले प्रश्न', 'Suggested prompts')}</p>
              {[
                t('सोयाबीनवरील चक्री भुंग्यासाठी काय फवारणी करावी?', 'How to treat soybean stem borer?'),
                t('राहुरी आणि अहमदनगर आजचा बाजारभाव सांगा.', "Share today's rates in Rahuri and Ahmednagar."),
              ].map(question => (
                <button key={question} type="button" onClick={() => void sendMessage(undefined, question)}>
                  <span>{question}</span>
                  <Icon name="chevron" size={14} />
                </button>
              ))}
            </div>
          ) : (
            messages.map(msg =>
              msg.role === 'user' ? (
                <div className="user-message" key={msg.id}>{msg.content}</div>
              ) : (
                <div className="assistant-message" key={msg.id}>
                  <div className="mini-ai"><Icon name="ai" size={15} /></div>
                  <div>
                    <p>{msg.id === streamingId ? visibleWords : msg.content}</p>
                  </div>
                </div>
              ),
            )
          )}
        </div>

        <form className="chat-input" onSubmit={e => void sendMessage(e)}>
          <input
            value={input}
            onChange={e => setInput(e.target.value)}
            disabled={!configured || sending}
            placeholder={t('तुमचा शेतीविषयक प्रश्न येथे लिहा...', 'Ask a farming question...')}
          />
          <button className="send-btn" type="submit" aria-label={t('पाठवा', 'Send')} disabled={!configured || !input.trim() || sending}>
            <Icon name="arrow" />
          </button>
        </form>
        <p className="ai-disclaimer">
          {t('AI सल्ल्यासोबत स्थानिक कृषी तज्ज्ञांचा सल्ला घ्या.', 'Disclaimer: verify chemical dosages with local agriculture officers.')}
        </p>
      </div>

      <ConfirmDialog
        open={!!confirmDeleteId}
        title={t('चर्चा हटवायची का?', 'Delete conversation?')}
        message={t('ही चर्चा आणि त्यातील सर्व संदेश कायमचे हटवले जातील.', 'This conversation and all messages will be permanently removed.')}
        confirmLabel={t('हटवा', 'Delete')}
        onConfirm={() => void deleteChat()}
        onCancel={() => setConfirmDeleteId(null)}
      />
    </div>
  )
}
