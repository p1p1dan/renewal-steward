window.Views = (() => {
  const D = window.PrototypeData;
  const esc = (value = '') => String(value).replace(/[&<>'"]/g, char => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', "'": '&#39;', '"': '&quot;' })[char]);
  const currencyMeta = {
    '人民币': { rate: 1, symbol: '¥', decimals: 2 },
    '美元': { rate: 6.7069, symbol: '$', decimals: 2 },
    '加元': { rate: 4.6788, symbol: 'C$', decimals: 2 },
    '日元': { rate: .041921, symbol: 'JP¥', decimals: 0 }
  };
  const money = (cny, currency = '人民币', signed = false) => {
    const meta = currencyMeta[currency];
    const value = cny / meta.rate;
    const number = Math.abs(value).toLocaleString('zh-CN', { minimumFractionDigits: meta.decimals, maximumFractionDigits: meta.decimals });
    return `${signed ? (value >= 0 ? '+' : '-') : ''}${meta.symbol}${number}`;
  };
  const brand = () => `<div class="brand"><img class="brand-logo" src="../assets/icon/app_icon.png" alt="续费管家标志"><div><span class="brand-name">续费管家</span><span class="brand-subtitle">RENEWAL STEWARD</span></div></div>`;
  const navItems = (state, mobile = false) => D.nav.map(item => `<button class="nav-item ${state.page === item.id ? 'active' : ''}" type="button" data-page="${item.id}" aria-current="${state.page === item.id ? 'page' : 'false'}">${icon(item.icon, mobile ? 20 : 19)}<span>${item.label}</span></button>`).join('');
  const mobileBrand = () => `<div class="mobile-brand">${brand()}<button class="icon-button" type="button" data-page="todos" aria-label="查看全部待办">${icon('bell', 20)}</button></div>`;
  const pageMeta = state => {
    if (state.page === 'todos') return { kicker: 'ACTION REQUIRED / 06', title: '全部待办', subtitle: '按到期时间排序，优先处理已逾期项目。', action: '' };
    if (state.page === 'assets') return { kicker: 'INVENTORY / 12', title: '帐盘', subtitle: '管理员账户、席位与数字资产，统一归处。', action: '添加' };
    if (state.page === 'ledger') return { kicker: 'LEDGER / 2026', title: '流水', subtitle: '每一笔收支都有来处，也都有去向。', action: '记一笔' };
    if (state.page === 'settings') return { kicker: 'PREFERENCES / LOCAL', title: '我的', subtitle: '显示、隐私、备份与同步设置。', action: '' };
    return { kicker: 'OVERVIEW / 2026.12.07', title: '续费与收支，尽在掌握。', subtitle: '2026 年 12 月 7 日 · 查看近期续费与本月收支', action: '添加' };
  };
  const pageHeading = state => {
    const meta = pageMeta(state);
    const action = meta.action ? `<button class="button button-primary page-action-${meta.action === '添加' ? 'add' : 'ledger'}" type="button" data-action="${meta.action === '记一笔' ? 'add-ledger' : 'open-add'}">${icon('plus', 17)}<span>${meta.action}</span></button>` : '';
    return `<section class="page-heading"><div><div class="page-kicker">${meta.kicker}</div><h1>${meta.title}</h1><p>${meta.subtitle}</p></div>${action}</section>`;
  };
  const sparkline = () => `<svg class="sparkline" viewBox="0 0 400 60" preserveAspectRatio="none" aria-label="近期收支趋势"><path class="area" d="M0 49 L0 40 L35 43 L70 31 L105 36 L140 20 L175 26 L210 18 L245 30 L280 13 L315 19 L350 8 L400 13 L400 60 L0 60Z"/><path class="line" d="M0 40 L35 43 L70 31 L105 36 L140 20 L175 26 L210 18 L245 30 L280 13 L315 19 L350 8 L400 13"/></svg>`;
  const allLedger = state => [...(state.demo ? D.ledger : []), ...state.extraLedger];
  const totals = state => {
    const entries = allLedger(state);
    const expense = entries.filter(item => item.direction === '支出').reduce((sum, item) => sum + item.cny, 0);
    const income = entries.filter(item => item.direction === '收入').reduce((sum, item) => sum + item.cny, 0);
    return { expense, income, balance: income - expense };
  };
  const statusBadge = item => `<span class="status-badge status-${item.status}">${item.days}</span>`;
  const todoRow = item => `<button class="todo-row" type="button" data-detail="${item.id}"><span class="resource-icon">${icon(item.icon, 19)}</span><span class="resource-main"><span class="resource-title">${esc(item.title)}</span><span class="resource-subtitle">${esc(item.subtitle)}</span></span><span class="resource-end"><span class="resource-fee">${item.fee}</span>${statusBadge(item)}</span></button>`;
  const inventory = state => D.inventory.map(item => ({ ...item, count: (state.demo ? item.count : 0) + (state.addedCounts[item.label] || 0) }));
  const inventoryItem = item => `<button class="inventory-item" type="button" data-inventory="${item.label}"><span class="inventory-icon">${icon(item.icon, 18)}</span><span class="inventory-bottom"><span class="inventory-label">${item.label}</span><span class="inventory-count">${String(item.count).padStart(2, '0')}</span></span></button>`;
  const sectionHeading = (title, index, action = '') => `<div class="section-heading"><h2>${title}</h2>${action || `<span class="section-index">${index}</span>`}</div>`;
  const dashboard = state => {
    const sum = totals(state);
    const todos = state.demo ? D.todos : [];
    return `${pageHeading(state)}<div class="dashboard-grid">
      <section class="panel attention-panel">
        <div class="attention-top"><span class="attention-label">${icon('bell', 17)}需要留意</span><span class="attention-code">RENEWAL / 14D</span></div>
        <div class="attention-main"><h2 class="attention-title"><strong>${todos.filter(item => item.status === 'overdue').length}</strong> 项已逾期</h2><p class="attention-subtitle">${todos.filter(item => item.status === 'due').length} 项将在 14 天内到期</p></div>
        <div class="attention-footer"><button class="button button-quiet" type="button" data-page="todos">查看全部待办${icon('arrow', 16)}</button><div class="mini-statuses"><span class="mini-status">${todos.filter(item => item.status === 'overdue').length} 项已逾期</span><span class="mini-status">${todos.filter(item => item.status === 'due').length} 项即将到期</span></div></div>
      </section>
      <section class="panel finance-panel">
        <div class="panel-header"><span class="panel-title">本月（${state.currency}）</span><span class="panel-meta">DEC 2026</span></div>
        <div class="primary-metric"><div class="metric-label">支出</div><div class="metric-value">${money(sum.expense, state.currency)}</div></div>
        ${sparkline()}
        <div class="metric-grid"><div><div class="metric-label">收入</div><div class="metric-value">${money(sum.income, state.currency)}</div></div><div><div class="metric-label">结余</div><div class="metric-value positive">${money(sum.balance, state.currency, true)}</div></div></div>
      </section>
      <section class="panel inventory-panel">${sectionHeading('帐盘入口', '06 CATEGORIES')}<div class="inventory-grid">${inventory(state).map(inventoryItem).join('')}</div></section>
      <section class="panel todo-panel">${sectionHeading('待办', `${String(todos.length).padStart(2, '0')} ITEMS`, todos.length ? `<button class="button button-quiet" type="button" data-page="todos">查看全部待办${icon('arrow', 15)}</button>` : '')}<div class="todo-list">${todos.length ? todos.map(todoRow).join('') : '<div class="empty-search">最近没有即将到期的项目。</div>'}</div></section>
    </div>`;
  };
  const todosPage = state => {
    const todos = state.demo ? D.todos : [];
    return `${pageHeading(state)}<section class="panel todo-panel"><div class="todo-list">${todos.length ? todos.map(todoRow).join('') : '<div class="empty-search">最近没有即将到期的项目。</div>'}</div></section>`;
  };
  const teamRow = (item, index) => `<button class="todo-row" type="button" data-team="${index}"><span class="resource-icon">${icon(item.icon, 19)}</span><span class="resource-main"><span class="resource-title">${esc(item.title)}</span><span class="resource-subtitle">${esc(item.subtitle)} · ${item.fee}</span></span><span class="resource-end">${statusBadge(item)}</span></button>`;
  const hubRow = item => `<button class="hub-row" type="button" data-inventory="${item.label}"><span class="resource-icon">${icon(item.icon, 17)}</span><span class="resource-title">${item.label}</span><span class="hub-count">${String(item.count).padStart(2, '0')}</span>${icon('chevron', 15)}</button>`;
  const searchResults = state => {
    const query = state.query.trim().toLowerCase();
    const records = state.demo ? [...D.todos.filter(item => item.type !== '团队').map(item => ({ ...item, kind: item.type })), ...D.teams.map((item, index) => ({ ...item, id: `team-${index}`, kind: '团队' }))] : [];
    const hits = records.filter(item => `${item.title} ${item.subtitle} ${item.kind}`.toLowerCase().includes(query));
    return `<section class="panel asset-team-panel">${sectionHeading('搜索结果', `${hits.length} 条`)}${hits.length ? `<div class="team-list">${hits.map(item => item.id.startsWith('team-') ? teamRow(item, Number(item.id.split('-')[1])) : todoRow(item)).join('')}</div>` : '<div class="empty-search">没有匹配的记录。</div>'}</section>`;
  };
  const selectedInventory = state => {
    const label = state.selectedInventory;
    const items = state.demo ? D.todos.filter(item => item.type === label) : [];
    return `<section class="panel asset-team-panel">${sectionHeading(label, `${items.length} 条`, `<button class="button button-quiet" type="button" data-action="clear-inventory">查看全部${icon('arrow', 15)}</button>`)}${items.length ? `<div class="team-list">${items.map(todoRow).join('')}</div>` : '<div class="empty-search">还没有记录。可以点击添加。</div>'}</section>`;
  };
  const assets = state => {
    let content;
    if (state.query.trim()) content = searchResults(state);
    else if (state.selectedInventory) content = selectedInventory(state);
    else content = `<div class="assets-layout"><section class="panel asset-team-panel">${sectionHeading('我管理的团队', '02 TEAMS', `<button class="button button-quiet" type="button" data-inventory="团队">查看全部${icon('arrow', 15)}</button>`)}<div class="team-list">${state.demo ? D.teams.map(teamRow).join('') : '<div class="empty-search">还没有管理员账户。有收据的账户可以在这里添加</div>'}</div></section><section class="panel asset-hub-panel">${sectionHeading('资产分类', '06 CATEGORIES')}<div class="hub-list">${inventory(state).map(hubRow).join('')}</div></section></div>`;
    return `${pageHeading(state)}<div class="search-box">${icon('search', 19)}<input class="search-input" type="search" data-input="search" value="${esc(state.query)}" placeholder="搜索管理员账户、席位、服务器、域名…" aria-label="搜索管理员账户、席位、服务器、域名"></div>${content}`;
  };
  const chip = (kind, value, current) => `<button class="chip ${current === value ? 'active' : ''}" type="button" data-filter="${kind}" data-value="${value}" aria-pressed="${current === value}">${value}</button>`;
  const ledgerRow = (item, state) => `<button class="ledger-row" type="button" data-ledger-detail="${item.id}"><span class="ledger-date">${item.date}</span><span class="resource-icon">${icon(item.icon, 18)}</span><span class="resource-main"><span class="resource-title">${esc(item.title)}</span><span class="resource-subtitle">${esc(item.meta)}</span></span><span class="ledger-amount ${item.direction === '收入' ? 'positive' : ''}">${item.direction === '收入' ? '+' : '-'}${money(item.cny, state.currency)}<span class="original-amount">${item.original}</span></span></button>`;
  const filteredLedger = state => allLedger(state).filter(item => {
    if (state.filters.range === '自定义') return false;
    if (state.filters.range === '本月' && !item.date.startsWith('12') && !item.custom) return false;
    if (state.filters.direction !== '全部方向' && item.direction !== state.filters.direction) return false;
    if (state.filters.category !== '全部分类' && item.category !== state.filters.category) return false;
    return true;
  });
  const ledger = state => {
    const sum = totals(state);
    const entries = filteredLedger(state);
    return `${pageHeading(state)}
      <section class="panel ledger-summary"><div class="ledger-summary-intro"><span class="panel-title">本月</span><p>展示币种：${state.currency}</p></div><div class="ledger-stat"><div class="metric-label">支出</div><div class="metric-value">${money(sum.expense, state.currency)}</div></div><div class="ledger-stat"><div class="metric-label">收入</div><div class="metric-value">${money(sum.income, state.currency)}</div></div><div class="ledger-stat"><div class="metric-label">结余</div><div class="metric-value positive">${money(sum.balance, state.currency, true)}</div></div></section>
      <section class="panel filter-panel"><div class="filter-row"><span class="filter-label">时间</span>${chip('range', '本月', state.filters.range)}${chip('range', '本年', state.filters.range)}${chip('range', '自定义', state.filters.range)}</div><div class="filter-row"><span class="filter-label">方向</span>${['全部方向', '支出', '收入'].map(value => chip('direction', value, state.filters.direction)).join('')}</div><div class="filter-row"><span class="filter-label">分类</span>${['全部分类', '续费', '购买', '客户收款'].map(value => chip('category', value, state.filters.category)).join('')}<button class="chip" type="button" data-action="manage-categories">管理分类</button></div></section>
      <section class="panel ledger-list">${entries.length ? entries.map(item => ledgerRow(item, state)).join('') : `<div class="empty-search"><p>这组筛选没有记录</p><button class="button button-secondary" type="button" data-action="clear-filters">清除筛选</button></div>`}</section>`;
  };
  const settingRow = ({ label, description = '', leading = '', trailing = '', action = '', data = '' }) => `<button class="setting-row" type="button" ${action ? `data-action="${action}"` : ''} ${data}><span class="setting-leading">${leading}<span class="setting-copy"><strong>${label}</strong>${description ? `<small>${description}</small>` : ''}</span></span>${trailing || icon('chevron', 15)}</button>`;
  const toggle = on => `<span class="toggle ${on ? 'on' : ''}" role="switch" aria-checked="${on}"></span>`;
  const radio = selected => `<span class="radio-dot ${selected ? 'selected' : ''}"></span>`;
  const settings = state => `${pageHeading(state)}<div class="settings-grid">
    <div class="settings-column">
      <section class="panel settings-card"><div class="settings-card-header"><h2>展示币种与汇率</h2><p>金额按当前汇率换算，原币记录始终保留。</p></div>${Object.keys(currencyMeta).map(label => settingRow({ label, trailing: radio(state.currency === label), data: `data-currency="${label}"` })).join('')}</section>
      <section class="panel settings-card"><div class="settings-card-header"><h2>视图</h2></div>${['跟随系统', '浅色', '深色'].map(label => settingRow({ label, trailing: radio(state.appearance === label), data: `data-appearance="${label}"` })).join('')}</section>
      <section class="panel settings-card"><div class="settings-card-header"><h2>演示数据</h2></div>${settingRow({ label: '载入演示数据', description: '关闭将只删除演示记录。', trailing: toggle(state.demo), data: 'data-setting="demo"' })}</section>
      <section class="panel settings-card"><div class="settings-card-header"><h2>检查更新</h2><p>续费管家 1.6.0</p></div>${settingRow({ label: '检查更新', leading: icon('sync', 18), action: 'check-update' })}</section>
    </div>
    <div class="settings-column">
      <section class="panel settings-card"><div class="settings-card-header"><h2>PIN 与本地通知</h2></div>${settingRow({ label: '启用 PIN 锁', description: 'PIN 只存在本机。', leading: icon('lock', 18), trailing: toggle(state.settings.pin), data: 'data-setting="pin"' })}${settingRow({ label: '本地通知提醒', description: '在到期前于本机提醒。', leading: icon('bell', 18), trailing: toggle(state.settings.notifications), data: 'data-setting="notifications"' })}</section>
      <section class="panel settings-card"><div class="settings-card-header"><h2>JSON 备份与恢复</h2></div>${settingRow({ label: '备份到文件', description: '包含全部资源与关联关系。', leading: icon('download', 18), action: 'export' })}${settingRow({ label: '从文件恢复', description: '可选择覆盖全部数据，或合并追加。', leading: icon('upload', 18), action: 'restore' })}</section>
      <section class="panel settings-card"><div class="settings-card-header"><h2>自托管同步</h2><p>数据只发送到你自己的服务器。</p></div>${settingRow({ label: '修改同步设置', leading: icon('sync', 18), action: 'sync-settings' })}${settingRow({ label: state.syncing ? '正在同步…' : '立即同步', description: '上次同步：2026-12-07 09:42', leading: icon('sync', 18), action: 'sync-now' })}</section>
    </div>
  </div>`;
  const content = state => {
    if (state.page === 'assets') return assets(state);
    if (state.page === 'ledger') return ledger(state);
    if (state.page === 'settings') return settings(state);
    if (state.page === 'todos') return todosPage(state);
    return dashboard(state);
  };
  const render = state => `<div class="app-shell"><aside class="sidebar">${brand()}<div class="nav-label">工作区</div><nav class="side-nav" aria-label="主导航">${navItems(state)}</nav><button class="button button-primary sidebar-add" type="button" data-action="open-add">${icon('plus', 17)}<span>添加</span></button><div class="sidebar-bottom"><div class="local-note"><div class="local-note-icon">${icon('shield', 20)}</div><strong>本地优先</strong><p>数据由你掌握，只有主动配置同步才会离开设备。</p></div></div></aside><div class="content-shell"><header class="topbar"><div class="breadcrumb"><span>工作区</span>${icon('chevron', 12)}<strong>${state.page === 'todos' ? '全部待办' : D.nav.find(item => item.id === state.page)?.label || '总览'}</strong></div><div class="topbar-actions"><span class="sync-state"><span class="sync-dot"></span>本地数据已保存</span><button class="icon-button" type="button" data-page="todos" aria-label="查看全部待办">${icon('bell', 18)}</button></div></header><main class="main-content">${mobileBrand()}${content(state)}</main><nav class="mobile-nav" aria-label="移动端主导航">${navItems(state, true)}</nav></div></div>`;
  const modal = state => {
    const current = state.modal;
    if (!current) return '';
    const header = title => `<div class="modal-header"><h2>${title}</h2><button class="icon-button" type="button" data-action="close-modal" aria-label="关闭">${icon('close', 18)}</button></div>`;
    let body = '';
    let title = current.type;
    if (current.type === 'add') {
      title = '添加';
      body = `<div class="add-grid">${D.addItems.map(item => `<button class="add-item" type="button" data-add-label="${item.label}">${icon(item.icon, 18)}<span>${item.label}</span></button>`).join('')}</div>`;
    } else if (current.type === 'add-form') {
      title = current.label;
      const ledgerForm = current.label === '记一笔';
      body = `<form data-form="add"><div class="form-field"><label for="record-name">${ledgerForm ? '备注' : '名称'}</label><input id="record-name" name="name" autocomplete="off" placeholder="${ledgerForm ? '例如：续费东京主节点' : '输入名称'}"></div>${ledgerForm ? '<div class="form-field"><label for="record-amount">金额（人民币）</label><input id="record-amount" name="amount" type="number" min="0.01" step="0.01" inputmode="decimal" placeholder="0.00"></div><div class="form-field"><label for="record-direction">方向</label><select id="record-direction" name="direction"><option>支出</option><option>收入</option></select></div>' : ''}<div class="form-error" data-form-error></div><div class="modal-actions"><button class="button button-secondary" type="button" data-action="close-modal">取消</button><button class="button button-primary" type="submit">确定</button></div></form>`;
    } else if (current.type === 'detail') {
      const item = D.todos.find(entry => entry.id === current.id);
      if (!item) return '';
      title = item.type;
      body = `<div class="detail-hero"><div class="resource-title">${esc(item.title)}</div><div class="resource-subtitle">${esc(item.subtitle)}</div></div><div class="detail-grid"><div class="detail-cell"><span>到期日</span><strong>${item.date}</strong></div><div class="detail-cell"><span>费用</span><strong>${item.fee}</strong></div><div class="detail-cell"><span>状态</span><strong>${item.days}</strong></div><div class="detail-cell"><span>分类</span><strong>${item.type}</strong></div></div><div class="modal-actions"><button class="button button-secondary" type="button" data-action="close-modal">关闭</button><button class="button button-primary" type="button" data-action="add-ledger">记一笔</button></div>`;
    } else if (current.type === 'team') {
      const item = D.teams[current.index];
      if (!item) return '';
      title = '团队';
      body = `<div class="detail-hero"><div class="resource-title">${esc(item.title)}</div><div class="resource-subtitle">${esc(item.subtitle)}</div></div><div class="detail-grid"><div class="detail-cell"><span>费用</span><strong>${item.fee}</strong></div><div class="detail-cell"><span>状态</span><strong>${item.days}</strong></div></div><div class="modal-actions"><button class="button button-secondary" type="button" data-action="close-modal">关闭</button><button class="button button-primary" type="button" data-action="add-ledger">记一笔</button></div>`;
    } else if (current.type === 'ledger-detail') {
      const item = allLedger(state).find(entry => String(entry.id) === String(current.id));
      if (!item) return '';
      title = '流水详情';
      body = `<div class="detail-hero"><div class="resource-title">${esc(item.title)}</div><div class="resource-subtitle">${esc(item.meta)}</div></div><div class="detail-grid"><div class="detail-cell"><span>日期</span><strong>${item.date}</strong></div><div class="detail-cell"><span>金额</span><strong>${item.direction === '收入' ? '+' : '-'}${money(item.cny, state.currency)}</strong></div><div class="detail-cell"><span>原币</span><strong>${item.original}</strong></div><div class="detail-cell"><span>分类</span><strong>${item.category}</strong></div></div><div class="modal-actions"><button class="button button-secondary" type="button" data-action="close-modal">关闭</button></div>`;
    } else if (current.type === 'custom-range') {
      title = '自定义';
      body = `<form data-form="range"><div class="form-field"><label for="range-start">开始日期</label><input id="range-start" name="start" type="date" value="2026-12-01"></div><div class="form-field"><label for="range-end">结束日期</label><input id="range-end" name="end" type="date" value="2026-12-07"></div><div class="form-error" data-form-error></div><div class="modal-actions"><button class="button button-secondary" type="button" data-action="close-modal">取消</button><button class="button button-primary" type="submit">确定</button></div></form>`;
    } else if (current.type === 'categories') {
      title = '管理分类';
      body = `<div class="hub-list">${['续费', '购买', '客户收款'].map((label, index) => `<div class="hub-row"><span class="resource-icon">${icon('receipt', 17)}</span><span class="resource-title">${label}</span><span class="hub-count">${[4, 1, 2][index]}</span></div>`).join('')}</div><div class="modal-actions"><button class="button button-secondary" type="button" data-action="close-modal">关闭</button></div>`;
    } else if (current.type === 'restore') {
      title = '从文件恢复';
      body = `<div class="form-field"><label for="restore-file">选择 JSON 备份文件</label><input id="restore-file" type="file" accept=".json,application/json"></div><div class="form-error" data-form-error></div><div class="modal-actions"><button class="button button-secondary" type="button" data-action="close-modal">取消</button><button class="button button-secondary" type="button" data-action="confirm-restore" data-mode="合并">合并</button><button class="button button-primary" type="button" data-action="confirm-restore" data-mode="覆盖">覆盖</button></div>`;
    } else if (current.type === 'sync-settings') {
      title = '修改同步设置';
      body = `<form data-form="sync"><div class="form-field"><label for="sync-url">服务器地址</label><input id="sync-url" name="url" type="url" placeholder="https://renewal.example.com"></div><div class="form-field"><label for="sync-token">API 密钥</label><input id="sync-token" name="token" type="password" placeholder="与服务器 API_TOKEN 相同"></div><div class="form-error" data-form-error></div><div class="modal-actions"><button class="button button-secondary" type="button" data-action="close-modal">取消</button><button class="button button-primary" type="submit">完成</button></div></form>`;
    }
    return `<div class="modal-backdrop" data-action="backdrop"><section class="modal" role="dialog" aria-modal="true" aria-label="${title}">${header(title)}<div class="modal-body">${body}</div></section></div>`;
  };
  return { render, modal, money };
})();
