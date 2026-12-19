// icon-color: deep-purple; icon-glyph: chart-pie;
// AI 사용량 위젯 (Muse / Claude / Gemini) — Scriptable용
// 사용법: 앱에서 이 스크립트를 눌러 값을 입력하고, 홈 화면 위젯으로 추가하세요.
// 값은 직접 입력하거나, 웹앱 설정 > 내보내기로 복사한 내용을 가져올 수 있어요.

const FILE = 'ai-usage.json';
const SVC = {
  muse:   { name: 'Muse',   color: '#A78BFA', short: '추가' },
  claude: { name: 'Claude', color: '#FB923C', short: '5시간' },
  gemini: { name: 'Gemini', color: '#60A5FA', short: '5시간' },
};
const KEYS = Object.keys(SVC);
const BG = '#0B0B0F', SURF = '#16161D', TRACK = '#2A2A34', TEXT = '#F4F4F5', MUTED = '#A1A1AA';
const OK = '#34D399', WARN = '#FBBF24', DANGER = '#F87171';

// ---------- 저장 ----------
const fm = FileManager.local();
const path = fm.joinPath(fm.documentsDirectory(), FILE);
function defaults() {
  return { caution: 70, danger: 90, services: {} };
}
function load() {
  try { if (fm.fileExists(path)) return Object.assign(defaults(), JSON.parse(fm.readString(path))); } catch (e) {}
  return defaults();
}
function save(d) { fm.writeString(path, JSON.stringify(d)); }

// ---------- 계산 ----------
function lvColor(p, d) { return p == null ? MUTED : p >= d.danger ? DANGER : p >= d.caution ? WARN : OK; }
function remain(ts) {
  if (!ts) return '';
  const ms = ts - Date.now();
  if (ms <= 0) return '갱신 필요';
  const m = Math.floor(ms / 60000), dd = Math.floor(m / 1440), h = Math.floor((m % 1440) / 60);
  if (dd > 0) return dd + '일 ' + h + '시간';
  if (h > 0) return h + '시간 ' + (m % 60) + '분';
  return Math.max(1, m) + '분';
}
function has(sv) { return sv && typeof sv.weekly === 'number'; }

// ---------- 링 그리기 ----------
function ring(size, wp, sp, color, d) {
  const ctx = new DrawContext();
  ctx.size = new Size(size, size);
  ctx.opaque = false; ctx.respectScreenScale = true;
  const c = size / 2, lw = size * 0.085;
  const arc = (r, pct, col) => {
    ctx.setLineWidth(lw);
    ctx.setStrokeColor(new Color(TRACK));
    const full = new Path(); full.addEllipse(new Rect(c - r, c - r, r * 2, r * 2)); ctx.addPath(full); ctx.strokePath();
    if (pct == null || pct <= 0) return;
    const steps = Math.max(2, Math.round(pct * 1.8)), p = new Path();
    for (let i = 0; i <= steps; i++) {
      const a = -Math.PI / 2 + (Math.min(pct, 100) / 100) * 2 * Math.PI * (i / steps);
      const pt = new Point(c + r * Math.cos(a), c + r * Math.sin(a));
      if (i === 0) p.move(pt); else p.addLine(pt);
    }
    ctx.setStrokeColor(new Color(col)); ctx.addPath(p); ctx.strokePath();
  };
  arc(size * 0.44, wp, color);
  arc(size * 0.31, sp, color + 'B0');
  return ctx.getImage();
}

// ---------- 위젯 ----------
function addCol(stack, k, sv, d, ringSize) {
  const col = stack.addStack(); col.layoutVertically(); col.centerAlignContent();
  const m = SVC[k];
  const t = col.addText(m.name); t.font = Font.boldSystemFont(12); t.textColor = new Color(TEXT);
  col.addSpacer(4);
  if (!has(sv)) {
    const e = col.addText('입력 필요'); e.font = Font.systemFont(11); e.textColor = new Color(MUTED);
    return;
  }
  const im = col.addImage(ring(ringSize * 2, sv.weekly, sv.short, m.color, d)); im.imageSize = new Size(ringSize, ringSize);
  col.addSpacer(4);
  const w = col.addText('주간 ' + sv.weekly + '%'); w.font = Font.semiboldSystemFont(11); w.textColor = new Color(lvColor(sv.weekly, d));
  if (sv.short != null) { const s = col.addText(m.short + ' ' + sv.short + '%'); s.font = Font.systemFont(10); s.textColor = new Color(lvColor(sv.short, d)); }
  const r = col.addText(remain(sv.short != null && sv.shortReset ? sv.shortReset : sv.weeklyReset)); r.font = Font.systemFont(9); r.textColor = new Color(MUTED);
}
function buildWidget(d) {
  const w = new ListWidget();
  w.backgroundColor = new Color(BG);
  w.refreshAfterDate = new Date(Date.now() + 15 * 60000);
  w.url = URLScheme.forRunningScript();
  const fam = config.widgetFamily || 'medium';
  const items = KEYS.map((k) => [k, d.services[k]]);
  if (fam === 'small') {
    // 가장 높은 서비스 하나만
    let best = items.filter(([, s]) => has(s)).sort((a, b) => Math.max(b[1].weekly, b[1].short || 0) - Math.max(a[1].weekly, a[1].short || 0))[0];
    w.setPadding(10, 10, 10, 10);
    if (!best) { const t = w.addText('앱에서 값을 입력해 주세요'); t.font = Font.systemFont(12); t.textColor = new Color(MUTED); return w; }
    const s = w.addStack(); s.centerAlignContent(); addCol(s, best[0], best[1], d, 80);
    return w;
  }
  if (fam === 'accessoryRectangular' || fam === 'accessoryInline' || fam === 'accessoryCircular') {
    const line = items.map(([k, s]) => SVC[k].name[0] + ' ' + (has(s) ? s.weekly + '%' : '-')).join('  ');
    const t = w.addText(line); t.font = Font.semiboldSystemFont(12);
    return w;
  }
  w.setPadding(12, 12, 12, 12);
  const row = w.addStack(); row.centerAlignContent();
  items.forEach(([k, s], i) => { if (i) row.addSpacer(); addCol(row, k, s, d, 78); });
  return w;
}

// ---------- 앱 안에서 입력 ----------
async function ask(title, fields) {
  const a = new Alert(); a.title = title;
  fields.forEach((f) => a.addTextField(f.label, f.value == null ? '' : String(f.value)));
  a.addAction('저장'); a.addCancelAction('취소');
  const i = await a.present();
  return i === 0 ? fields.map((_, n) => a.textFieldValue(n)) : null;
}
const num = (v) => { if (v == null || String(v).trim() === '') return null; const n = Number(v); return isFinite(n) ? Math.max(0, Math.min(100, Math.round(n))) : null; };
const hrs = (v) => { const n = Number(v); return v != null && String(v).trim() !== '' && isFinite(n) && n >= 0 ? Date.now() + n * 3600000 : null; };

async function editService(d, k) {
  const sv = d.services[k] || {};
  const m = SVC[k];
  const hw = sv.weeklyReset ? Math.max(0, (sv.weeklyReset - Date.now()) / 3600000).toFixed(1) : '';
  const hs = sv.shortReset ? Math.max(0, (sv.shortReset - Date.now()) / 3600000).toFixed(1) : '';
  const r = await ask(m.name + ' 값 입력', [
    { label: '주간 사용 % (0~100)', value: sv.weekly },
    { label: '주간 초기화까지 남은 시간(시간)', value: hw },
    { label: m.short + ' 사용 % (0~100)', value: sv.short },
    ...(k === 'muse' ? [] : [{ label: m.short + ' 초기화까지 남은 시간(시간)', value: hs }]),
  ]);
  if (!r) return;
  const wp = num(r[0]);
  if (wp == null) { const a = new Alert(); a.title = '주간 사용량은 0~100 숫자로 적어 주세요'; a.addAction('확인'); await a.present(); return; }
  d.services[k] = { weekly: wp, weeklyReset: hrs(r[1]) || sv.weeklyReset || null, short: num(r[2]), shortReset: k === 'muse' ? null : (hrs(r[3]) || sv.shortReset || null), updatedAt: Date.now() };
  save(d);
}
async function importFromWebApp(d) {
  try {
    const o = JSON.parse(Pasteboard.paste() || '');
    if (!o || !o.services) throw new Error('x');
    let n = 0, skipped = 0;
    const ts = (v) => (typeof v === 'number' && isFinite(v) ? v : null);
    KEYS.forEach((k) => {
      const s = o.services[k]; if (!s || !s.weekly || typeof s.weekly.percent !== 'number') return;
      if (s.sample) { skipped++; return; } // 웹앱의 예시 값은 실제 사용량이 아니라서 가져오지 않아요
      const wp = num(s.weekly.percent); if (wp == null) return;
      d.services[k] = { weekly: wp, weeklyReset: ts(s.weekly.reset), short: s.short && typeof s.short.percent === 'number' ? num(s.short.percent) : null, shortReset: ts(s.short && s.short.reset), updatedAt: ts(s.updatedAt) || Date.now() };
      n++;
    });
    const th = (v) => (typeof v === 'number' && v >= 10 && v <= 100 ? v : null);
    if (o.settings && th(o.settings.caution) && th(o.settings.danger) && o.settings.caution < o.settings.danger) { d.caution = o.settings.caution; d.danger = o.settings.danger; }
    save(d);
    const a = new Alert(); a.title = n + '개 서비스를 가져왔어요';
    if (skipped) a.message = '예시 데이터 ' + skipped + '개는 건너뛰었어요. 웹앱 입력 탭에서 실제 값을 저장한 뒤 다시 내보내 주세요.';
    a.addAction('확인'); await a.present();
  } catch (e) {
    const a = new Alert(); a.title = '가져오지 못했어요'; a.message = '웹앱 설정 > 내보내기로 복사한 뒤 다시 시도해 주세요.'; a.addAction('확인'); await a.present();
  }
}

// ---------- Claude 로그인 연동 (비공식 · 실험적) ----------
// claude.ai 안에서 로그인한 상태로 /api/organizations/{id}/usage 를 읽어요.
// 공식 API가 아니라 예고 없이 바뀌거나 막힐 수 있고, 약관상 위험이 있을 수 있어요.
async function claudeLogin() {
  const wv = new WebView();
  await wv.loadURL('https://claude.ai/login');
  await wv.present(true); // 로그인 후 위쪽 닫기(완료)를 눌러 주세요
}
async function claudeSync(d, quiet) {
  const wv = new WebView();
  await wv.loadURL('https://claude.ai/settings/usage');
  const js = `(async () => {
    try {
      const r1 = await fetch('/api/organizations', { credentials: 'include' });
      const t1 = await r1.text();
      if (!r1.ok) { completion({ error: '조직 조회 실패 HTTP ' + r1.status, raw: t1.slice(0, 160) }); return; }
      const orgs = JSON.parse(t1);
      if (!Array.isArray(orgs) || !orgs.length) { completion({ error: '조직 없음', raw: t1.slice(0, 160) }); return; }
      const org = orgs.find(o => (o.capabilities || []).includes('chat')) || orgs[0];
      const r2 = await fetch('/api/organizations/' + org.uuid + '/usage', { credentials: 'include' });
      const t2 = await r2.text();
      if (!r2.ok) { completion({ error: '사용량 조회 실패 HTTP ' + r2.status, raw: t2.slice(0, 160) }); return; }
      completion({ data: JSON.parse(t2) });
    } catch (e) { completion({ error: String(e) }); }
  })();`;
  let res;
  try { res = await wv.evaluateJavaScript(js, true); } catch (e) { res = { error: String(e) }; }
  const fail = async (msg, raw) => {
    if (quiet) return false;
    const a = new Alert(); a.title = '클로드 연동 실패'; a.message = msg + (raw ? '\n\n응답: ' + raw : '') + '\n\n로그인이 안 되어 있으면 "Claude 로그인"을 먼저 해 주세요.'; a.addAction('확인'); await a.present(); return false;
  };
  if (!res || res.error) return fail(res ? res.error : '응답 없음', res && res.raw);
  const u = res.data || {};
  const win = (w) => (w && typeof w.utilization === 'number') ? { p: Math.round(w.utilization <= 1 && w.utilization > 0 && !Number.isInteger(w.utilization) ? w.utilization * 100 : w.utilization), r: w.resets_at ? Date.parse(w.resets_at) : null } : null;
  const wk = win(u.seven_day), sh = win(u.five_hour);
  if (!wk && !sh) return fail('사용량 형식을 알 수 없어요', JSON.stringify(u).slice(0, 160));
  const old = d.services.claude || {};
  d.services.claude = {
    weekly: wk ? wk.p : (old.weekly ?? 0), weeklyReset: wk ? wk.r : (old.weeklyReset || null),
    short: sh ? sh.p : null, shortReset: sh ? sh.r : null, updatedAt: Date.now(), linked: true,
  };
  save(d);
  if (!quiet) { const a = new Alert(); a.title = '클로드 값을 가져왔어요'; a.message = '주간 ' + d.services.claude.weekly + '%' + (sh ? ' · 5시간 ' + sh.p + '%' : ''); a.addAction('확인'); await a.present(); }
  return true;
}
async function menu() {
  { const d0 = load(); if (d0.services.claude && d0.services.claude.linked) await claudeSync(d0, true); }
  for (;;) {
    const d = load();
    const a = new Alert(); a.title = 'AI 사용량';
    KEYS.forEach((k) => a.addAction(SVC[k].name + (has(d.services[k]) ? ' · 주간 ' + d.services[k].weekly + '%' : ' · 입력 필요')));
    a.addAction('웹앱 내보내기 가져오기'); a.addAction('위젯 미리보기'); a.addAction('Claude 로그인'); a.addAction('Claude 값 가져오기'); a.addDestructiveAction('전부 삭제'); a.addCancelAction('닫기');
    const i = await a.present();
    if (i < 3) await editService(d, KEYS[i]);
    else if (i === 3) await importFromWebApp(d);
    else if (i === 4) await buildWidget(d).presentMedium();
    else if (i === 5) await claudeLogin();
    else if (i === 6) await claudeSync(d, false);
    else if (i === 7) { const c = new Alert(); c.title = '전부 삭제할까요?'; c.addDestructiveAction('삭제'); c.addCancelAction('취소'); if ((await c.present()) === 0) save(defaults()); }
    else return;
  }
}

// ---------- 실행 ----------
if (config.runsInWidget) {
  Script.setWidget(buildWidget(load()));
} else {
  await menu();
}
Script.complete();
