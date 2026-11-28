import { Icon } from '../../../components/AppIcons'
import { Card } from '../../../components/ui'
import { useNavigate } from 'react-router-dom'
import { useState } from 'react'

export function AgentTasks() {
  const navigate=useNavigate()
  const [query,setQuery]=useState('')
  return <div className="content"><div className="page-heading"><div><p className="eyebrow">नियुक्त क्षेत्र · राहुरी</p><h1>माझी कामे</h1></div><label className="search-box"><Icon name="search" size={17}/><input value={query} onChange={event=>setQuery(event.target.value)} placeholder="शोधा..."/></label></div>{query?<Card className="empty-state"><span><Icon name="search" size={32}/></span><h2>“{query}” साठी नोंद सापडली नाही</h2><p>वेगळा शब्द वापरून पुन्हा शोधा.</p><button className="secondary-btn" onClick={()=>setQuery('')}>शोध साफ करा</button></Card>:<Card className="empty-state"><span><Icon name="tasks" size={32}/></span><h2>सर्व काही अद्ययावत आहे</h2><p>नवीन नोंदी आल्यावर त्या येथे दिसतील.</p><button className="secondary-btn" onClick={()=>navigate('/agent/reports/history')}>मागील नोंदी पहा</button></Card>}</div>
}
