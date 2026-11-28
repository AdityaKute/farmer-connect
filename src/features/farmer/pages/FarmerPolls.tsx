import { useState } from 'react'
import { Card, SectionTitle, EmptyState } from '../../../components/ui'
import { Icon } from '../../../components/AppIcons'

interface PollOption {
  id: string
  text: string
  votes: number
}

interface Poll {
  id: string
  question: string
  options: PollOption[]
  totalVotes: number
  daysLeft: number
  voted: boolean
  selectedOption: string | null
}

const INITIAL_POLLS: Poll[] = [
  {
    id: 'p1',
    question: 'या हंगामात सर्वाधिक नुकसान कशामुळे झाले?',
    options: [
      { id: 'o1', text: 'अतिवृष्टी', votes: 142 },
      { id: 'o2', text: 'दुष्काळ', votes: 89 },
      { id: 'o3', text: 'कीड', votes: 56 },
      { id: 'o4', text: 'बाजारभाव घट', votes: 73 },
    ],
    totalVotes: 360,
    daysLeft: 5,
    voted: false,
    selectedOption: null,
  },
  {
    id: 'p2',
    question: 'सरकारने कोणत्या सुविधेवर जास्त लक्ष द्यावे?',
    options: [
      { id: 'o5', text: 'कर्जमाफी', votes: 234 },
      { id: 'o6', text: 'सिंचन', votes: 187 },
      { id: 'o7', text: 'बाजार सुधारणा', votes: 145 },
    ],
    totalVotes: 566,
    daysLeft: 12,
    voted: false,
    selectedOption: null,
  },
  {
    id: 'p3',
    question: 'कृषी AI सहाय्यक किती उपयुक्त आहे?',
    options: [
      { id: 'o8', text: 'अत्यंत उपयुक्त', votes: 98 },
      { id: 'o9', text: 'बऱ्यापैकी उपयुक्त', votes: 134 },
      { id: 'o10', text: 'फारसे नाही', votes: 23 },
    ],
    totalVotes: 255,
    daysLeft: 3,
    voted: false,
    selectedOption: null,
  },
]

export function FarmerPolls() {
  const [polls, setPolls] = useState<Poll[]>(INITIAL_POLLS)

  const selectOption = (pollId: string, optionId: string) => {
    setPolls(prev => prev.map(p =>
      p.id === pollId && !p.voted
        ? { ...p, selectedOption: optionId }
        : p
    ))
  }

  const submitVote = (pollId: string) => {
    setPolls(prev => prev.map(p => {
      if (p.id !== pollId || !p.selectedOption || p.voted) return p
      return {
        ...p,
        voted: true,
        totalVotes: p.totalVotes + 1,
        options: p.options.map(opt =>
          opt.id === p.selectedOption
            ? { ...opt, votes: opt.votes + 1 }
            : opt
        ),
      }
    }))
  }

  return (
    <div className="content narrow-content fc-animate-in">
      <div className="page-heading">
        <div>
          <p className="eyebrow">शेतकरी मतदान</p>
          <h1>मतदान करा</h1>
        </div>
      </div>

      {polls.length === 0 ? (
        <EmptyState
          icon={<Icon name="updates" size={28}/>}
          title="कोणतेही मतदान नाही"
          body="सध्या कोणतेही सक्रिय मतदान उपलब्ध नाही."
        />
      ) : (
        <div className="fc-stagger" style={{ display: 'flex', flexDirection: 'column', gap: 16 }}>
          {polls.map(poll => (
            <Card key={poll.id} className="form-card">
              <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'flex-start', marginBottom: 16 }}>
                <h2 style={{ flex: 1, fontSize: 15, lineHeight: 1.4 }}>{poll.question}</h2>
                <span style={{
                  marginLeft: 12, fontSize: 12, color: poll.daysLeft <= 3 ? 'var(--red)' : 'var(--muted)',
                  fontWeight: 700, whiteSpace: 'nowrap',
                }}>
                  {poll.daysLeft} दिवस शिल्लक
                </span>
              </div>

              {!poll.voted ? (
                <>
                  <div style={{ display: 'grid', gap: 10, marginBottom: 16 }}>
                    {poll.options.map(opt => (
                      <label
                        key={opt.id}
                        style={{
                          display: 'flex', alignItems: 'center', gap: 12,
                          border: `1.5px solid ${poll.selectedOption === opt.id ? 'var(--green-700)' : 'var(--line)'}`,
                          borderRadius: 10, padding: '12px 14px', cursor: 'pointer',
                          background: poll.selectedOption === opt.id ? 'var(--green-50)' : 'white',
                          transition: 'all 150ms',
                        }}
                      >
                        <input
                          type="radio"
                          name={`poll-${poll.id}`}
                          value={opt.id}
                          checked={poll.selectedOption === opt.id}
                          onChange={() => selectOption(poll.id, opt.id)}
                          style={{ width: 18, height: 18, accentColor: 'var(--green-700)' }}
                        />
                        <span style={{ fontSize: 14, flex: 1 }}>{opt.text}</span>
                      </label>
                    ))}
                  </div>
                  <button
                    className="primary-btn"
                    type="button"
                    disabled={!poll.selectedOption}
                    onClick={() => submitVote(poll.id)}
                    style={{ width: '100%' }}
                  >
                    मत द्या
                  </button>
                </>
              ) : (
                <>
                  <p style={{ fontSize: 14, color: 'var(--green-700)', fontWeight: 700, marginBottom: 14 }}>
                    ✓ तुमचे मत नोंदले गेले
                  </p>
                  <div style={{ display: 'grid', gap: 12 }}>
                    {poll.options.map(opt => {
                      const pct = poll.totalVotes > 0 ? Math.round((opt.votes / poll.totalVotes) * 100) : 0
                      const isSelected = opt.id === poll.selectedOption
                      return (
                        <div key={opt.id}>
                          <div style={{ display: 'flex', justifyContent: 'space-between', fontSize: 14, marginBottom: 4 }}>
                            <span style={{ fontWeight: isSelected ? 700 : 400 }}>
                              {isSelected && '✓ '}{opt.text}
                            </span>
                            <span style={{ fontWeight: 700, color: 'var(--green-700)' }}>{pct}%</span>
                          </div>
                          <div className="poll-result-bar">
                            <div
                              className="poll-result-fill"
                              style={{ width: `${pct}%` }}
                              role="progressbar"
                              aria-valuenow={pct}
                              aria-valuemin={0}
                              aria-valuemax={100}
                            />
                          </div>
                          <p style={{ fontSize: 12, color: 'var(--muted)', marginTop: 2 }}>{opt.votes} मते</p>
                        </div>
                      )
                    })}
                  </div>
                  <p style={{ marginTop: 12, fontSize: 12, color: 'var(--muted)' }}>
                    एकूण मते: {poll.totalVotes}
                  </p>
                </>
              )}
            </Card>
          ))}
        </div>
      )}
    </div>
  )
}
