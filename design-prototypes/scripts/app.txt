(() => {
  const D = window.PrototypeData;
  const params = new URLSearchParams(window.location.search);
  const requestedTheme = params.get('theme');
  const requestedPage = params.get('page');
  const state = {
    theme: D.themes[requestedTheme] ? requestedTheme : 'editorial',
    viewport: params.get('viewport') === 'mobile' ? 'mobile' : 'desktop',
    page: [...D.nav.map(item => item.id), 'todos'].includes(requestedPage) ? requestedPage : 'dashboard',
    currency: '人民币',
    appearance: '浅色',
    demo: true,
    query: '',
    selectedInventory: '',
    filters: { range: '本月', direction: '全部方向', category: '全部分类' },
    settings: { pin: false, notifications: true },
    extraLedger: [],
    addedCounts: {},
    modal: null,
    syncing: false
  };
  const app = document.getElementById('app');
  const modalRoot = document.getElementById('modal-root');
  const toast = document.getElementById('toast');
  let toastTimer;
  let restoreFile = null;

  function render(options = {}) {
    document.body.dataset.theme = state.theme;
    document.body.dataset.viewport = state.viewport;
    document.querySelectorAll('button[data-theme]').forEach(button => button.setAttribute('aria-pressed', String(button.dataset.theme === state.theme)));
    document.querySelectorAll('button[data-viewport]').forEach(button => button.setAttribute('aria-pressed', String(button.dataset.viewport === state.viewport)));
    document.getElementById('theme-index').textContent = D.themes[state.theme].index;
    document.getElementById('theme-note').textContent = D.themes[state.theme].note;
    app.innerHTML = Views.render(state);
    modalRoot.innerHTML = Views.modal(state);
    document.body.style.overflow = state.modal ? 'hidden' : '';
    if (options.focusSearch) {
      const input = document.querySelector('[data-input="search"]');
      if (input) {
        input.focus();
        input.setSelectionRange(input.value.length, input.value.length);
      }
    } else if (state.modal) {
      requestAnimationFrame(() => document.querySelector('.modal input:not([type="file"]), .modal select')?.focus());
    }
  }

  function showToast(message) {
    clearTimeout(toastTimer);
    toast.textContent = message;
    toast.classList.add('show');
    toastTimer = setTimeout(() => toast.classList.remove('show'), 2400);
  }

  function closeModal() {
    state.modal = null;
    restoreFile = null;
    render();
  }

  function setPage(page) {
    state.page = page;
    state.modal = null;
    if (page !== 'assets') {
      state.query = '';
      state.selectedInventory = '';
    }
    render();
  }

  function exportBackup() {
    const payload = {
      exportedAt: '2026-12-07T10:00:00+08:00',
      app: '续费管家',
      version: '1.6.0',
      demo: state.demo,
      inventory: state.demo ? D.inventory : [],
      todos: state.demo ? D.todos : [],
      ledger: [...(state.demo ? D.ledger : []), ...state.extraLedger]
    };
    const blob = new Blob([JSON.stringify(payload, null, 2)], { type: 'application/json' });
    const url = URL.createObjectURL(blob);
    const link = document.createElement('a');
    link.href = url;
    link.download = '续费管家备份-2026-12-07.json';
    link.click();
    setTimeout(() => URL.revokeObjectURL(url), 1000);
    showToast('备份到文件成功');
  }

  document.addEventListener('click', event => {
    if (event.target.classList.contains('modal-backdrop')) {
      closeModal();
      return;
    }
    const button = event.target.closest('button');
    if (!button) return;
    if (button.dataset.theme) {
      state.theme = button.dataset.theme;
      state.appearance = state.theme === 'console' ? '深色' : '浅色';
      render();
      return;
    }
    if (button.dataset.viewport) {
      state.viewport = button.dataset.viewport;
      render();
      return;
    }
    if (button.dataset.page) {
      setPage(button.dataset.page);
      return;
    }
    if (button.dataset.inventory) {
      state.page = 'assets';
      state.query = '';
      state.selectedInventory = button.dataset.inventory;
      render();
      return;
    }
    if (button.dataset.detail) {
      state.modal = { type: 'detail', id: button.dataset.detail };
      render();
      return;
    }
    if (button.dataset.team !== undefined) {
      state.modal = { type: 'team', index: Number(button.dataset.team) };
      render();
      return;
    }
    if (button.dataset.ledgerDetail) {
      state.modal = { type: 'ledger-detail', id: button.dataset.ledgerDetail };
      render();
      return;
    }
    if (button.dataset.addLabel) {
      state.modal = { type: 'add-form', label: button.dataset.addLabel };
      render();
      return;
    }
    if (button.dataset.filter) {
      const kind = button.dataset.filter;
      const value = button.dataset.value;
      if (kind === 'range' && value === '自定义') state.modal = { type: 'custom-range' };
      else state.filters[kind] = value;
      render();
      return;
    }
    if (button.dataset.currency) {
      state.currency = button.dataset.currency;
      render();
      showToast(`展示币种已切换为${state.currency}`);
      return;
    }
    if (button.dataset.appearance) {
      state.appearance = button.dataset.appearance;
      if (state.appearance === '深色') state.theme = 'console';
      if (state.appearance === '浅色') state.theme = 'editorial';
      if (state.appearance === '跟随系统') state.theme = window.matchMedia('(prefers-color-scheme: dark)').matches ? 'console' : 'editorial';
      render();
      return;
    }
    if (button.dataset.setting) {
      const key = button.dataset.setting;
      if (key === 'demo') {
        state.demo = !state.demo;
        state.selectedInventory = '';
        showToast(state.demo ? '已载入演示数据' : '已移除演示数据');
      } else {
        state.settings[key] = !state.settings[key];
        showToast(`${key === 'pin' ? '启用 PIN 锁' : '本地通知提醒'}已${state.settings[key] ? '开启' : '关闭'}`);
      }
      render();
      return;
    }
    const action = button.dataset.action;
    if (!action) return;
    if (action === 'close-modal') closeModal();
    if (action === 'open-add') {
      state.modal = { type: 'add' };
      render();
    }
    if (action === 'add-ledger') {
      state.modal = { type: 'add-form', label: '记一笔' };
      render();
    }
    if (action === 'clear-inventory') {
      state.selectedInventory = '';
      render();
    }
    if (action === 'clear-filters') {
      state.filters = { range: '本月', direction: '全部方向', category: '全部分类' };
      render();
    }
    if (action === 'manage-categories') {
      state.modal = { type: 'categories' };
      render();
    }
    if (action === 'export') exportBackup();
    if (action === 'restore') {
      state.modal = { type: 'restore' };
      render();
    }
    if (action === 'confirm-restore') {
      const input = document.getElementById('restore-file');
      const error = document.querySelector('[data-form-error]');
      if (!input?.files?.length) {
        if (error) error.textContent = '请先选择 JSON 备份文件';
        return;
      }
      restoreFile = input.files[0];
      const fileName = restoreFile.name;
      const reader = new FileReader();
      reader.onload = () => {
        try {
          JSON.parse(String(reader.result));
          state.modal = null;
          render();
          showToast(`已${button.dataset.mode}恢复 ${fileName}`);
          restoreFile = null;
        } catch {
          if (error) error.textContent = '无法读取文件：不是有效的 JSON 备份';
        }
      };
      reader.onerror = () => { if (error) error.textContent = '无法读取文件'; };
      reader.readAsText(restoreFile);
    }
    if (action === 'sync-settings') {
      state.modal = { type: 'sync-settings' };
      render();
    }
    if (action === 'sync-now' && !state.syncing) {
      state.syncing = true;
      render();
      setTimeout(() => {
        state.syncing = false;
        render();
        showToast('同步完成，本地数据已是最新');
      }, 900);
    }
    if (action === 'check-update') showToast('当前已是最新版本 1.6.0');
  });

  document.addEventListener('input', event => {
    if (event.target.matches('[data-input="search"]')) {
      state.query = event.target.value;
      state.selectedInventory = '';
      render({ focusSearch: true });
    }
  });

  document.addEventListener('submit', event => {
    const form = event.target;
    if (!form.matches('[data-form]')) return;
    event.preventDefault();
    const data = new FormData(form);
    const error = form.querySelector('[data-form-error]');
    if (form.dataset.form === 'add') {
      const name = String(data.get('name') || '').trim();
      if (!name) {
        error.textContent = '请输入名称或备注';
        return;
      }
      const label = state.modal.label;
      if (label === '记一笔') {
        const amount = Number(data.get('amount'));
        if (!Number.isFinite(amount) || amount <= 0) {
          error.textContent = '请输入大于 0 的金额';
          return;
        }
        const direction = String(data.get('direction'));
        state.extraLedger.unshift({
          id: Date.now(), date: '12 月 7 日', title: name,
          meta: `${direction} · 按笔 · 购买`, category: '购买', direction,
          cny: amount, original: Views.money(amount), icon: 'receipt', custom: true
        });
        state.filters.range = '本月';
        state.modal = null;
        render();
        showToast('已记一笔');
        return;
      }
      const mapping = { '添加管理员账户': '团队', '添加服务器': '服务器', '添加域名': '域名', '添加静态 IP': '静态 IP', '添加订阅': '订阅', '添加信用卡': '信用卡' };
      const target = mapping[label];
      if (target) state.addedCounts[target] = (state.addedCounts[target] || 0) + 1;
      state.modal = null;
      render();
      showToast(`${label}已保存：${name}`);
    }
    if (form.dataset.form === 'range') {
      const start = String(data.get('start'));
      const end = String(data.get('end'));
      if (!start || !end || start > end) {
        error.textContent = '请选择有效的开始与结束日期';
        return;
      }
      state.filters.range = '自定义';
      state.modal = null;
      render();
    }
    if (form.dataset.form === 'sync') {
      const url = String(data.get('url') || '').trim();
      if (!/^https?:\/\//i.test(url)) {
        error.textContent = '请输入以 http:// 或 https:// 开头的服务器地址';
        return;
      }
      state.modal = null;
      render();
      showToast('同步设置已保存');
    }
  });

  document.addEventListener('keydown', event => {
    if (event.key === 'Escape' && state.modal) closeModal();
  });

  render();
})();
