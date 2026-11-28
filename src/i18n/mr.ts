export const mr = {
  appName: 'शेतकरी कनेक्ट',
  roles: {
    farmer: 'शेतकरी',
    agent: 'शेतसहकारी',
    admin: 'प्रशासक',
  },
  roleLabels: {
    farmerApplication: 'शेतकरी अॅप',
    fieldOperations: 'क्षेत्रीय कार्यक्षेत्र',
    internalWorkspace: 'प्रशासन कार्यक्षेत्र',
  },
  navigation: {
    farmer: {
      home: 'मुख्यपृष्ठ',
      market: 'बाजार',
      updates: 'अपडेट्स',
      ai: 'कृषी एआई',
      profile: 'प्रोफाइल',
    },
    agent: {
      home: 'मुख्यपृष्ठ',
      tasks: 'कामे',
      submit: 'अहवाल नोंदवा',
      history: 'इतिहास',
      profile: 'प्रोफाइल',
    },
    admin: {
      dashboard: 'डॅशबोर्ड',
      users: 'शेतकरी',
      agents: 'शेतसहकारी',
      reports: 'अहवाल',
      markets: 'बाजार',
      content: 'माहिती',
      settings: 'सेटिंग्ज',
    },
  },
  chrome: {
    language: 'मराठी',
    supportTitle: 'मदत हवी आहे?',
    supportHours: 'सहाय्य सकाळी ८ ते रात्री ८',
  },
  common: {
    loading: 'लोड होत आहे...',
    retry: 'पुन्हा प्रयत्न करा',
    empty: 'माहिती उपलब्ध नाही',
    error: 'काहीतरी चूक झाली',
  },
} as const
