import { useMemo, useState } from 'react'
import { Icon } from '../../../components/AppIcons'
import { Badge, Card } from '../../../components/ui'

const titles: Record<string,string> = {
  users:'शेतकरी व्यवस्थापन',
  agents:'शेतसहकारी व्यवस्थापन',
  reports:'अहवाल मंजुरी',
  markets:'बाजार भाव व्यवस्थापन',
  content:'माहिती व्यवस्थापन',
  settings:'प्रणाली सेटिंग्ज',
}

export function AdminManagement({page}:{page:string}) {
  const [query,setQuery]=useState('')
  const [filter,setFilter]=useState('सर्व नोंदी')
  const [pageNumber,setPageNumber]=useState(1)
  const [addOpen,setAddOpen]=useState(false)
  const [message,setMessage]=useState('')
  const rows=[
    ['राजेश पाटील','राहुरी, अहमदनगर','+91 98••• ••210','आज, १०:४२','सत्यापित'],
    ['सुनील खरात','संगमनेर, अहमदनगर','+91 97••• ••481','आज, ०९:१८','प्रलंबित'],
    ['मीना शिंदे','नेवासा, अहमदनगर','+91 88••• ••925','काल','सत्यापित'],
    ['अजय पवार','श्रीरामपूर, अहमदनगर','+91 99••• ••072','२२ जुलै, २०२५','चिन्हांकित'],
  ]
  const filtered=useMemo(
    ()=>rows.filter(row=>(filter==='सर्व नोंदी'||row[4]===filter)&&row.join(' ').toLowerCase().includes(query.toLowerCase())),
    [query,filter],
  )

  return <div className="content admin-content">
    <div className="page-heading">
      <div><p className="eyebrow">प्रशासन</p><h1>{titles[page]||page}</h1></div>
      {page==='settings'
        ? <button className="primary-btn" onClick={()=>setMessage('सेटिंग्ज जतन केली.')}>सेटिंग्ज जतन करा</button>
        : <div className="filter-row"><label className="search-box"><Icon name="search" size={17}/><input value={query} onChange={event=>{setQuery(event.target.value);setPageNumber(1)}} placeholder="नोंदी शोधा..."/></label><button className="primary-btn" onClick={()=>setAddOpen(true)}>नवीन जोडा</button></div>}
    </div>
    {message&&<p className="profile-message" role="status">{message}</p>}
    {page==='settings'
      ? <Card className="settings-list">
          <button onClick={()=>setMessage('सहाय्य सेटिंग्ज उघडल्या.')}><div><b>सहाय्य सेटिंग्ज</b><small>वेळ आणि संपर्क माध्यमे</small></div><Icon name="chevron"/></button>
          <button onClick={()=>setMessage('पडताळणी मर्यादा उघडली.')}><div><b>अहवाल पडताळणी वेळ मर्यादा</b><small>मंजुरी मर्यादा आणि प्राधान्ये</small></div><Icon name="chevron"/></button>
          <button onClick={()=>setMessage('सूचना साचे उघडले.')}><div><b>सूचना</b><small>साचा आणि वितरण प्राधान्ये</small></div><Icon name="chevron"/></button>
        </Card>
      : <>
          <div className="chips">{['सर्व नोंदी','प्रलंबित','सत्यापित','चिन्हांकित'].map(item=><button className={filter===item?'active':''} key={item} onClick={()=>{setFilter(item);setPageNumber(1)}}>{item}</button>)}</div>
          <Card className="table-card">
            <div className="data-table admin-table wide">
              <div className="table-head"><span>नाव / नोंद</span><span>स्थान</span><span>संपर्क / स्रोत</span><span>शेवटची क्रिया</span><span>स्थिती</span></div>
              {filtered.length
                ? filtered.map(row=><div className="table-row" key={row[0]}><b>{row[0]}</b><span>{row[1]}</span><span>{row[2]}</span><span>{row[3]}</span><Badge tone={row[4]==='प्रलंबित'?'amber':row[4]==='चिन्हांकित'?'red':'green'}>{row[4]}</Badge></div>)
                : <div className="table-row"><b>नोंदी सापडल्या नाहीत</b></div>}
            </div>
          </Card>
          <div className="pagination"><span>{filtered.length?'१–४ नोंदी दाखवत आहे':'नोंदी नाहीत'}</span><div><button disabled={pageNumber===1} onClick={()=>setPageNumber(value=>Math.max(1,value-1))}>मागील</button>{[1,2,3].map(number=><button className={pageNumber===number?'active':''} key={number} onClick={()=>setPageNumber(number)}>{number}</button>)}<button onClick={()=>setPageNumber(value=>value+1)}>पुढील</button></div></div>
        </>}
    {addOpen&&<div className="modal-backdrop" onMouseDown={event=>{if(event.target===event.currentTarget)setAddOpen(false)}}><section className="modal-card" role="dialog" aria-modal="true"><div className="modal-head"><h2>नवीन नोंद</h2><button type="button" onClick={()=>setAddOpen(false)} aria-label="बंद करा"><Icon name="close"/></button></div><form className="modal-form" onSubmit={event=>{event.preventDefault();setAddOpen(false);setMessage('नवीन नोंद तयार केली.')}}><label><span>नाव / नोंद</span><input required/></label><label><span>स्थान</span><input required/></label><label><span>संपर्क / स्रोत</span><input/></label><div className="modal-actions"><button type="button" className="secondary-btn" onClick={()=>setAddOpen(false)}>रद्द करा</button><button className="primary-btn">जतन करा</button></div></form></section></div>}
  </div>
}
