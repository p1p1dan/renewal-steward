window.PrototypeData = {
  themes: {
    editorial: { index: '01 / 05', name: '静奢编辑', note: '纸感、留白与编辑排版，让财务工具更安静可信。' },
    console: { index: '02 / 05', name: '暗夜指挥', note: '高密度、强状态与数据可视化，适合专注监控。' },
    swiss: { index: '03 / 05', name: '瑞士极简', note: '去装饰、强网格与清晰规则，让信息自己说话。' },
    glass: { index: '04 / 05', name: '柔光浮岛', note: '柔色、景深与友好反馈，降低管理资产的压迫感。' },
    sticker: { index: '05 / 05', name: '奶油贴纸', note: '奶油底色、手绘描边与软萌表情，让资产管理轻松一点。' }
  },
  nav: [
    { id: 'dashboard', label: '总览', icon: 'grid' },
    { id: 'assets', label: '帐盘', icon: 'box' },
    { id: 'ledger', label: '流水', icon: 'receipt' },
    { id: 'settings', label: '我的', icon: 'user' }
  ],
  inventory: [
    { label: '团队', count: 2, icon: 'users', code: 'TM' },
    { label: '服务器', count: 2, icon: 'server', code: 'SV' },
    { label: '域名', count: 3, icon: 'globe', code: 'DM' },
    { label: '静态 IP', count: 3, icon: 'ip', code: 'IP' },
    { label: '订阅', count: 0, icon: 'subscription', code: 'SB' },
    { label: '信用卡', count: 2, icon: 'card', code: 'CC' }
  ],
  todos: [
    { id: 'domain-kaze', type: '域名', title: 'kaze-lab.jp', subtitle: 'お名前.com · 年付', date: '2026-12-04', days: '已逾期 3 天', status: 'overdue', fee: 'JP¥1,580', icon: 'globe' },
    { id: 'team-kaze', type: '团队', title: 'hello@kaze-lab.jp', subtitle: 'Claude Team · 2 个席位', date: '2026-12-04', days: '已逾期 3 天', status: 'overdue', fee: '$30.00', icon: 'users' },
    { id: 'ip-us', type: '静态 IP', title: '198.51.100.88', subtitle: 'RackNerd · Los Angeles', date: '2026-12-11', days: '剩 4 天', status: 'due', fee: '$36.00', icon: 'ip' },
    { id: 'team-nami', type: '团队', title: 'team@nami-studio.net', subtitle: 'Claude Team · 5 个席位', date: '2026-12-13', days: '剩 6 天', status: 'due', fee: '$150.00', icon: 'users' },
    { id: 'server-tokyo', type: '服务器', title: '东京主节点', subtitle: 'Vultr · 4 vCPU / 8 GB', date: '2026-12-18', days: '剩 11 天', status: 'due', fee: '$48.00', icon: 'server' },
    { id: 'ip-tokyo', type: '静态 IP', title: '203.0.113.20', subtitle: 'Vultr · Tokyo', date: '2026-12-18', days: '剩 11 天', status: 'due', fee: '$3.00', icon: 'ip' }
  ],
  teams: [
    { title: 'team@nami-studio.net', subtitle: '5 个席位 · 美国日常卡', fee: '$150.00 / 月', days: '剩 6 天', status: 'due', icon: 'users' },
    { title: 'hello@kaze-lab.jp', subtitle: '2 个席位 · 日本 JCB', fee: '$30.00 / 月', days: '已逾期 3 天', status: 'overdue', icon: 'users' }
  ],
  ledger: [
    { id: 1, date: '12 月 2 日', title: '购买洛杉矶静态 IP', meta: '支出 · 按笔 · 购买', category: '购买', direction: '支出', cny: 241.45, original: '$36.00', icon: 'ip' },
    { id: 2, date: '12 月 5 日', title: 'A 客户合同第二期', meta: '收入 · 按笔 · 客户收款', category: '客户收款', direction: '收入', cny: 32193.12, original: '$4,800.00', icon: 'trend' },
    { id: 3, date: '11 月 22 日', title: '大阪 IP 月租', meta: '支出 · 周期性 · 续费', category: '续费', direction: '支出', cny: 33.54, original: 'JP¥800', icon: 'ip' },
    { id: 4, date: '11 月 18 日', title: '续费东京主节点', meta: '支出 · 周期性 · 续费', category: '续费', direction: '支出', cny: 321.93, original: '$48.00', icon: 'server' },
    { id: 5, date: '11 月 13 日', title: '续费 Claude Team team@nami-studio.net', meta: '支出 · 周期性 · 续费', category: '续费', direction: '支出', cny: 1006.04, original: '$150.00', icon: 'users' },
    { id: 6, date: '11 月 9 日', title: 'B 客户维护费', meta: '收入 · 按笔 · 客户收款', category: '客户收款', direction: '收入', cny: 13414.72, original: 'JP¥320,000', icon: 'trend' },
    { id: 7, date: '10 月 28 日', title: '续费 nami-studio.net', meta: '支出 · 周期性 · 续费', category: '续费', direction: '支出', cny: 70.02, original: '$10.44', icon: 'globe' }
  ],
  addItems: [
    { label: '添加管理员账户', icon: 'users' },
    { label: '添加席位邮箱', icon: 'mail' },
    { label: '添加我加入的席位', icon: 'user' },
    { label: '添加服务器', icon: 'server' },
    { label: '添加域名', icon: 'globe' },
    { label: '添加静态 IP', icon: 'ip' },
    { label: '添加订阅', icon: 'subscription' },
    { label: '记一笔', icon: 'receipt' },
    { label: '添加信用卡', icon: 'card' }
  ]
};
