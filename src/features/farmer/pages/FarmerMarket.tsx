import { Icon } from '../../../components/AppIcons'
import { Badge, Card, SectionTitle } from '../../../components/ui'
import { useState } from 'react'

export function FarmerMarket() {
  const [crop,setCrop] = useState('सोयाबीन')
  const [radius,setRadius] = useState('२५')
  const [cropOpen,setCropOpen] = useState(false)
  const [radiusOpen,setRadiusOpen] = useState(false)
  return <div className="content">
    <div className="page-heading"><div><p className="eyebrow">राहुरी व जवळचे बाजार</p><h1>बाजार भाव</h1></div><div className="filter-row"><button className="select-btn" onClick={()=>setCropOpen(value=>!value)}>{crop} <Icon name="chevron" size={14}/></button><button className="select-btn" onClick={()=>setRadiusOpen(value=>!value)}>{radius} किमी <Icon name="chevron" size={14}/></button></div></div>
    {(cropOpen||radiusOpen)&&<div className="filter-popover"><div><b>{cropOpen?'पीक निवडा':'अंतर निवडा'}</b>{cropOpen?['सोयाबीन','कांदा','बाजरी'].map(item=><button type="button" key={item} onClick={()=>{setCrop(item);setCropOpen(false)}}>{item}</button>):['१०','२५','५०','१००'].map(item=><button type="button" key={item} onClick={()=>{setRadius(item);setRadiusOpen(false)}}>{item} किमी</button>)}</div></div>}
    <Card className="price-hero"><div><span>आजचा सरासरी भाव</span><strong>₹४,८६०</strong><small>प्रति क्विंटल</small></div><div className="range"><div><span>किमान</span><b>₹४,६२०</b></div><div><span>कमाल</span><b>₹५,०८०</b></div><Badge tone="green">कालपेक्षा ↑ २.४%</Badge></div></Card>
    <div className="dashboard-grid"><Card><SectionTitle title="गेल्या ७ दिवसांचा कल"/><div className="chart"><div className="chart-head"><div><b>₹4,860</b><span>/ क्विंटल</span></div><Badge tone="green">↑ 2.4%</Badge></div><div className="bars">{[38,46,42,57,53,68,76].map((height,i)=><div className="bar-wrap" key={i}><div className="bar" style={{height:`${height}%`}}/><span>{['सोम','मंगळ','बुध','गुरु','शुक्र','शनि','आज'][i]}</span></div>)}</div></div></Card>
      <Card><SectionTitle title="बाजार तुलना"/>{[
        ['राहुरी APMC','८ किमी','₹४,८६०','सत्यापित'],['अहमदनगर APMC','२३ किमी','₹४,९४०','सत्यापित'],['श्रीरामपूर APMC','३१ किमी','₹४,७८०','अद्ययावत'],
      ].map((x,i)=><div className="compare-row" key={x[0]}><span className="rank">{i+1}</span><div><b>{x[0]}</b><small>{x[1]}</small></div><strong>{x[2]}</strong><Badge tone={i<2?'green':'gray'}>{x[3]}</Badge></div>)}</Card>
    </div>
    <div className="source-note"><Icon name="check" size={17}/><span>दर अधिकृत एपीएमसी व सत्यापित शेतसहकारी अहवालांवर आधारित आहेत.</span><small>शेवटचे अपडेट: आज, १०:४०</small></div>
  </div>
}
