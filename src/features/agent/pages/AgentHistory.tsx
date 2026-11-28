import { Icon } from '../../../components/AppIcons'
import { Card } from '../../../components/ui'
import { useNavigate } from 'react-router-dom'
import { useState } from 'react'

export function AgentHistory() {
  const navigate=useNavigate()
  const [query,setQuery]=useState('')
  return <div className="content"><div className="page-heading"><div><p className="eyebrow">नियुक्त क्षेत्र · राहुरी</p><h1>सबमिशन इतिहास</h1></div><label className="search-box"><Icon name="search" size={17}/><input value={query} onChange={event=>setQuery(event.target.value)} placeholder="शोधा..."/></label></div><Card className="empty-state"><span><Icon name="history" size={32}/></span><h2>{query?`“${query}” साठी नोंद उपलब्ध नाही`:'सर्व काही अद्ययावत आहे'}</h2><p>{query?'वेगळा शब्द वापरून पुन्हा शोधा.':'नवीन नोंदी आल्यावर त्या येथे दिसतील.'}</p><button className="secondary-btn" onClick={()=>query?setQuery(''):navigate('/agent/reports/new')}>{query?'शोध साफ करा':'नवीन अहवाल नोंदवा'}</button></Card></div>
}
