import { en } from './en'
import { mr } from './mr'
import { createContext, useContext, useEffect, useMemo, useState, type ReactNode } from 'react'

export type Locale = 'mr' | 'en'

export const i18n = { mr, en } as const

export function getLocale(): Locale {
  const saved = localStorage.getItem('farmer-connect-locale')
  return saved === 'en' ? 'en' : 'mr'
}

export function setLocale(locale: Locale) {
  localStorage.setItem('farmer-connect-locale', locale)
}

export function formatDate(date: Date | string, locale: Locale, options?: Intl.DateTimeFormatOptions) {
  return new Intl.DateTimeFormat(locale === 'mr' ? 'mr-IN' : 'en-IN', options).format(
    typeof date === 'string' ? new Date(date) : date,
  )
}

export function formatNumber(value: number, locale: Locale, options?: Intl.NumberFormatOptions) {
  return new Intl.NumberFormat(locale === 'mr' ? 'mr-IN' : 'en-IN', options).format(value)
}

interface LocaleContextValue {
  locale: Locale
  setLocale: (locale: Locale) => void
  t: (marathi: string, english: string) => string
}

const LocaleContext = createContext<LocaleContextValue | null>(null)

export function LocaleProvider({ children }: { children: ReactNode }) {
  const [locale, updateLocale] = useState<Locale>(getLocale())

  const setLocale = (next: Locale) => {
    updateLocale(next)
    saveLocale(next)
  }

  useEffect(() => {
    saveLocale(locale)
    document.title = locale === 'mr' ? 'शेतकरी कनेक्ट' : 'Farmer Connect'
    applyLocaleText(locale)
    const observer = new MutationObserver(() => applyLocaleText(locale))
    observer.observe(document.body, { childList: true, subtree: true, characterData: true, attributes: true, attributeFilter: ['placeholder','aria-label'] })
    return () => observer.disconnect()
  }, [locale])

  const value = useMemo<LocaleContextValue>(() => ({
    locale,
    setLocale,
    t: (marathi, english) => locale === 'mr' ? marathi : english,
  }), [locale])

  return (
    <LocaleContext.Provider value={value}>
      {children}
    </LocaleContext.Provider>
  )
}

export function useLocale() {
  const context = useContext(LocaleContext)
  if (!context) throw new Error('useLocale must be used within LocaleProvider')
  return context
}

export function saveLocale(locale: Locale) {
  localStorage.setItem('farmer-connect-locale', locale)
  document.documentElement.lang = locale
}

const translations: Record<string,string> = {
  'मुख्यपृष्ठ':'Home','बाजार':'Market','अपडेट्स':'Updates','कृषी AI':'Farm AI','प्रोफाइल':'Profile',
  'मुख्यपृष्ठ':'Home','कामे':'Tasks','अहवाल नोंदवा':'Submit report','इतिहास':'History',
  'डॅशबोर्ड':'Dashboard','शेतकरी':'Users','शेतसहकारी':'ShetSahakari','अहवाल':'Reports',
  'माहिती':'Content','सेटिंग्ज':'Settings','शेतकरी कनेक्ट':'Farmer Connect','कनेक्ट':'Connect',
  'लॉगिन':'Login','मोबाइल नंबर':'Mobile number','OTP पाठवा':'Send OTP','लॉगिन करा':'Login',
  'नंबर बदला':'Change number','OTP पुन्हा पाठवा':'Resend OTP','बंद करा':'Close',
  'संपादित करा':'Edit','जतन करा':'Save','रद्द करा':'Cancel','सूचना':'Notifications',
  'लॉगआउट':'Logout','मदत हवी आहे?':'Need help?','सहाय्य सकाळी ८ ते रात्री ८':'Support available 8am–8pm',
  'खाते आणि प्राधान्ये':'Account and preferences','माझे प्रोफाइल':'My profile',
  'वैयक्तिक माहिती':'Personal information','गाव':'Village','राज्य':'State','भाषा':'Language','मराठी':'Marathi',
  'शेती माहिती':'Farm information','पिके':'Crops','जमीन':'Land','सिंचन':'Irrigation',
  'सूचना सेटिंग्ज':'Notification settings','हवामान, बाजार भाव आणि कीड सूचना':'Weather, market prices and pest alerts',
  'खाते सेटिंग्ज':'Account settings','मोबाईल नंबर, सुरक्षा आणि गोपनीयता':'Mobile number, security and privacy',
  'सत्यापित खाते':'Verified account','नियुक्त क्षेत्र':'Assigned area','फोन':'Phone','तालुका':'Taluka','जिल्हा':'District',
  'बाजार भाव':'Market prices','आजचे दर पहा':'View today’s prices','पीक सूचना':'Crop alerts','निविष्ठा':'Inputs',
  'साठा उपलब्ध':'Stock available','सरकारी योजना':'Government schemes','नवीन अहवाल':'New report',
  'आजची कामे':'Today’s tasks','पूर्ण':'Completed','प्रलंबित':'Pending','कामगिरी':'Performance',
  'आजची कामे':'Today’s tasks','साप्ताहिक प्रगती':'Weekly progress','उत्कृष्ट कामगिरी':'Excellent performance',
  'अलीकडील सबमिशन':'Recent submissions','सुरू करा':'Start','मागील नोंदी पहा':'View previous records',
  'सबमिशन इतिहास':'Submission history','सर्व काही अद्ययावत आहे':'Everything is up to date',
  'नवीन नोंदी आल्यावर त्या येथे दिसतील.':'New entries will appear here.',
  'नवीन माहिती नोंदवा':'Record new information','बाजार भाव अहवाल':'Market price report','मसुदा':'Draft',
  'बाजार आणि पीक':'Market and crop','बाजार / एपीएमसी *':'Market / APMC *','पीक *':'Crop *',
  'आजचे दर':'Today’s prices','किमान दर *':'Minimum price *','कमाल दर *':'Maximum price *','सरासरी दर *':'Average price *',
  'आवक (क्विंटल)':'Arrivals (quintals)','मागणी':'Demand','जास्त':'High','पुरावा आणि माहिती':'Proof and information',
  'बाजार फलकाचा फोटो जोडा':'Add a photo of the market board','अतिरिक्त नोंद':'Additional note',
  'मसुदा जतन करा':'Save draft','पडताळणीसाठी पाठवा':'Submit for verification','अहवाल पाठवला!':'Report submitted!',
  'तुमचा अहवाल पडताळणीसाठी पाठवला आहे.':'Your report was submitted for verification.',
  'कृषी अपडेट्स':'Agricultural updates','स्थानिक आणि सत्यापित':'Local and verified','सर्व':'All',
  'हवामान':'Weather','पीक':'Crop','रोग व कीड':'Pest and disease','पाणी':'Water','बातम्या':'News',
  'पूर्ण वाचा':'Read fully','कृषी एआई सहाय्यक':'Agricultural AI assistant','तुमच्या शेतीसाठी तयार':'Ready for your farm',
  'सुचवलेले प्रश्न':'Suggested questions','तुमचा प्रश्न येथे लिहा...':'Write your question here...',
  'बाजार भाव कल':'Market price trend','तपशील':'Details','सर्व बाजार':'All markets',
  'गेल्या ७ दिवसांचा कल':'Last 7-day trend','बाजार तुलना':'Market comparison','सत्यापित':'Verified','अद्ययावत':'Updated',
  'जवळचे बाजार भाव':'Nearby market prices','तुमच्या परिसरातील अपडेट्स':'Updates in your area','सर्व अपडेट्स':'All updates',
  'प्रश्न विचारा':'Ask a question','शुभ सकाळ':'Good morning','माझे गाव':'My village',
  'आजचे हवामान':'Today’s weather','ढगाळ':'Cloudy','पावसाची शक्यता':'Chance of rain','आर्द्रता':'Humidity','वारा':'Wind',
  'पावसाचा अंदाज:':'Rain forecast:',
  'डॅशबोर्ड आढावा':'Dashboard overview','अहवाल निर्यात करा':'Export report','सक्रिय शेतकरी':'Active farmers',
  'क्षेत्रीय शेतसहकारी':'Field agents','प्रलंबित अहवाल':'Pending reports','आजचे अहवाल':'Reports today',
  'अहवाल पाठवण्याची माहिती':'Submission activity','प्रकारानुसार अहवाल':'Reports by category','एकूण':'Total',
  'बाजार भाव':'Market rates','पीक स्थिती':'Crop conditions','इतर':'Other','सर्व सेवा सुरू आहेत':'All systems operational',
  'प्रणालीची स्थिती':'System health','प्रणाली प्रतिसाद':'API response','पडताळणी वेळ':'Verification SLA','सक्रिय जिल्हे':'Active districts',
  'शेतकरी व्यवस्थापन':'Farmer management','शेतसहकारी व्यवस्थापन':'ShetSahakari management','अहवाल मंजुरी':'Report approval',
  'बाजार भाव व्यवस्थापन':'Market price management','माहिती व्यवस्थापन':'Content management','प्रणाली सेटिंग्ज':'System settings',
  'नोंदी शोधा...':'Search records...','नवीन जोडा':'Add new','सर्व नोंदी':'All records','चिन्हांकित':'Flagged',
  'नाव / नोंद':'Name / Record','स्थान':'Location','संपर्क / स्रोत':'Contact / Source','शेवटची क्रिया':'Last activity','स्थिती':'Status',
  'मागील':'Previous','पुढील':'Next','प्रशासन':'Administration','सेटिंग्ज जतन करा':'Save settings',
  'सहाय्य सेटिंग्ज':'Support settings','वेळ आणि संपर्क माध्यमे':'Hours and contact channels',
  'अहवाल पडताळणी वेळ मर्यादा':'Report verification SLA','मंजुरी मर्यादा आणि प्राधान्ये':'Approval thresholds and priorities',
  'सूचना साचा':'Notification templates','साचा आणि वितरण प्राधान्ये':'Templates and delivery preferences',
  'राहुरी व जवळचे बाजार':'Rahuri and nearby markets','आजचा सरासरी भाव':'Today’s average price','प्रति क्विंटल':'Per quintal','किमान':'Minimum','कमाल':'Maximum','कालपेक्षा ↑ २.४%':'Up 2.4% from yesterday',
  'सोयाबीन':'Soybean','कांदा':'Onion','बाजरी':'Pearl millet','सोयाबीन बाजार भाव':'Soybean market prices','सोयाबीन भाव कल':'Soybean price trend',
  'शुभ सकाळ':'Good morning','नमस्कार, राजेश!':'Hello, Rajesh!','नमस्कार, सुनील!':'Hello, Sunil!','नियुक्त क्षेत्र: राहुरी तालुका':'Assigned area: Rahuri taluka',
  'आजचे कामे':'Today’s tasks','आजचे कामे':'Today’s tasks','पूर्ण':'Completed','कामगिरी':'Performance','मंजूर':'Approved','तपासणीत':'Under review',
  'उच्च प्राधान्य':'High priority','नियमित':'Regular','वेळेवर पूर्ण':'On time','अचूकता':'Accuracy','४.५ एकर':'4.5 acres','विहीर, ठिबक':'Well, drip','सदस्य क्रमांक उपलब्ध नाही':'Member number unavailable',
  'सूचना सेटिंग्ज':'Notification settings','खाते सेटिंग्ज':'Account settings','प्रोफाइल संपादित करा':'Edit profile','फोन':'Phone','क्षेत्रीय अधिकारी प्रोफाइल':'Field officer profile','राहुरी एपीएमसी':'Rahuri APMC','अहमदनगर एपीएमसी':'Ahmednagar APMC','श्रीरामपूर एपीएमसी':'Shrirampur APMC',
  'नवीन अहवाल':'New report','खत साठा पडताळणी':'Verify fertilizer stock','राहुरी बाजार समिती':'Rahuri market committee','तांभेरे गाव':'Tambhere village','वांबोरी':'Vambori',
  'अहवाल पाठवला!':'Report submitted!','अहवाल पाठवला':'Report submitted','नवीन अहवाल':'New report','अहवाल इतिहास':'Report history',
  'दर अधिकृत एपीएमसी व सत्यापित शेतसहकारी अहवालांवर आधारित आहेत.':'Rates are based on official APMC data and verified ShetSahakari reports.',
  'शेवटचे अपडेट: आज, १०:४०':'Last updated: today, 10:40',
  '२५ किमी':'25 km','१० किमी':'10 km','५० किमी':'50 km','१०० किमी':'100 km',
  '₹४,८६०':'₹4,860','₹४,६२०':'₹4,620','₹५,०८०':'₹5,080','₹२,१५०':'₹2,150','₹२,४१०':'₹2,410','₹४,९४०':'₹4,940','₹४,७८०':'₹4,780',
  'सोम':'Mon','मंगळ':'Tue','बुध':'Wed','गुरु':'Thu','शुक्र':'Fri','शनि':'Sat','आज':'Today',
  '१ तासापूर्वी':'1 hour ago','३ तासांपूर्वी':'3 hours ago','५ तासांपूर्वी':'5 hours ago','काल':'Yesterday',
  '२ नवीन सूचना':'2 new alerts','३ नवीन योजना':'3 new schemes','साठा उपलब्ध':'Stock available',
  'मुळा उजवा कालवा उद्या सुरू':'Mulacha Right Canal starts tomorrow','सकाळी ६ ते रात्री ८ वाजेपर्यंत सिंचनासाठी पाणी सोडण्यात येईल.':'Water will be released for irrigation from 6 AM to 8 PM.',
  'सोयाबीनवर चक्री भुंगा आढळला':'Soybean stem borer detected','राहुरी तालुक्यातील ३ गावांत प्रादुर्भाव. पिकांची त्वरित पाहणी करा.':'Outbreak reported in 3 villages in Rahuri taluka. Inspect crops immediately.',
  'उपाय पहा':'View remedies','तपशील':'Details','राहुरी विभाग':'Rahuri division','८ किमी परिसर':'Area 8 km away',
  'नमस्कार राजेश! आज मी तुम्हाला कशी मदत करू शकतो?':'Hello Rajesh! How can I help you with your farm today?',
  'सकाळी १०:४२':'10:42 AM','स्थानिक हवामानावर आधारित':'Based on local weather',
  'तुमच्या राहुरी परिसरात आज सायंकाळी ४ नंतर मध्यम पावसाची ६८% शक्यता आहे. आज फवारणी पुढे ढकलणे योग्य ठरेल.':'There is a 68% chance of moderate rain in Rahuri after 4 PM today. It is advisable to postpone spraying.',
}

function reverseTranslations() {
  return Object.fromEntries(Object.entries(translations).map(([mr,en]) => [en,mr]))
}

export function applyLocaleText(locale: Locale) {
  if (typeof document === 'undefined') return
  const map = locale === 'mr' ? reverseTranslations() : translations

  const walk = (root: Node) => {
    const walker = document.createTreeWalker(root, NodeFilter.SHOW_TEXT)
    const nodes: Text[] = []
    let node: Text | null
    while ((node = walker.nextNode() as Text | null)) nodes.push(node)
    for (const textNode of nodes) {
      const value = textNode.nodeValue?.trim()
      if (value && map[value]) textNode.nodeValue = textNode.nodeValue.replace(value, map[value])
    }
  }

  walk(document.body)
  document.querySelectorAll('input, textarea').forEach(element => {
    const input = element as HTMLInputElement | HTMLTextAreaElement
    if (input.placeholder) input.placeholder = map[input.placeholder] || input.placeholder
  })
  document.querySelectorAll('[aria-label]').forEach(element => {
    const label = element.getAttribute('aria-label')
    if (label && map[label]) element.setAttribute('aria-label', map[label])
  })
}
