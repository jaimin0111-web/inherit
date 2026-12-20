'use strict';
/* AI 사용량 — Muse / Claude / Gemini 한도를 직접 입력해서 보는 웹앱 (서버 없음, 데이터는 이 기기의 localStorage에만 저장) */
const KEY = 'aiusage.v1';
const SVC = {
  muse:   { name: 'Muse',   ini: 'M', c: 'var(--muse)',   short: '추가 토큰', plans: ['무료', 'Plus', 'Pro'] },
  claude: { name: 'Claude', ini: 'C', c: 'var(--claude)', short: '5시간',    plans: ['무료', 'Pro', 'Max 5x', 'Max 20x'] },
  gemini: { name: 'Gemini', ini: 'G', c: 'var(--gemini)', short: '5시간',    plans: ['무료', 'AI Pro', 'AI Ultra'] },
};
const KEYS = Object.keys(SVC);
const H = 3600e3, D = 24 * H;
const $ = (s, r = document) => r.querySelector(s);
const esc = (s) => String(s ?? '').replace(/[&<>"']/g, (c) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' }[c]));
const clamp = (n, a, b) => Math.min(b, Math.max(a, n));

/* ---------- 데이터 ---------- */
function ymd(ts) { const d = new Date(ts); return d.getFullYear() + '-' + String(d.getMonth() + 1).padStart(2, '0') + '-' + String(d.getDate()).padStart(2, '0'); }
function sampleState() {
  const n = Date.now();
  const services = {
    muse:   { plan: 'Pro',  weekly: { percent: 30, reset: n + 34 * H },          short: { percent: 0,  reset: null },          extraLeft: '1B', updatedAt: n, sample: true },
    claude: { plan: 'Max 5x', weekly: { percent: 20, reset: n + 4 * D + 20 * H }, short: { percent: 21, reset: n + 38 * 60e3 }, updatedAt: n, sample: true },
    gemini: { plan: 'AI Pro', weekly: { percent: 32, reset: n + 2 * D + 12 * H }, short: { percent: 76, reset: n + 41 * 60e3 }, updatedAt: n, sample: true },
  };
  const history = [];
  KEYS.forEach((k, i) => {
    for (let d = 29; d >= 0; d--) {
      const t = n - d * D;
      const w = (Math.sin((d + i * 3) / 3.1) + 1) / 2;
      const main = Math.round(clamp(15 + w * 70 + ((d * 37 + i * 11) % 13), 3, 98));
      const second = Math.round(clamp(10 + (29 - d) * 0.9 % 60 + i * 4, 3, 95));
      history.push({ d: ymd(t), k, main, second, sample: true });
    }
  });
  return { v: 1, settings: { caution: 70, danger: 90, dark: true }, services, history };
}
function load() {
  try {
    const s = JSON.parse(localStorage.getItem(KEY));
    if (s && s.v === 1 && s.services && s.settings) return s;
  } catch (e) { /* 손상된 데이터는 무시하고 새로 시작 */ }
  return sampleState();
}
/* 가져오기·저장된 값 검사: 화면에 그대로 들어가는 값이라 모양과 범위를 모두 확인해요 */
function validState(o) {
  const isObj = (x) => x && typeof x === 'object' && !Array.isArray(x);
  const pct = (x) => typeof x === 'number' && Number.isFinite(x) && x >= 0 && x <= 100;
  const tsOk = (x) => x == null || (typeof x === 'number' && Number.isFinite(x));
  const strOk = (x) => x == null || typeof x === 'string';
  if (!isObj(o) || o.v !== 1 || !isObj(o.settings) || !isObj(o.services) || !Array.isArray(o.history)) return false;
  const st = o.settings;
  if (!pct(st.caution) || !pct(st.danger) || st.caution >= st.danger || typeof st.dark !== 'boolean') return false;
  for (const [k, sv] of Object.entries(o.services)) {
    if (!KEYS.includes(k) || !isObj(sv) || !isObj(sv.weekly) || !isObj(sv.short)) return false;
    if (!pct(sv.weekly.percent) || !tsOk(sv.weekly.reset)) return false;
    if (!(sv.short.percent == null || pct(sv.short.percent)) || !tsOk(sv.short.reset)) return false;
    if (!strOk(sv.plan) || !strOk(sv.extraLeft) || !tsOk(sv.updatedAt) || !(sv.sample == null || typeof sv.sample === 'boolean')) return false;
  }
  return o.history.every((h) => isObj(h) && typeof h.d === 'string' && /^\d{4}-\d\d-\d\d$/.test(h.d) && KEYS.includes(h.k) && pct(h.main) && pct(h.second));
}
let S = load();
let saveWarned = false;
function save() {
  try { localStorage.setItem(KEY, JSON.stringify(S)); }
  catch (e) { if (!saveWarned) { saveWarned = true; toast('저장하지 못했어요. 사생활 보호 모드나 저장 공간을 확인해 주세요.'); } }
}

/* ---------- 계산 ---------- */
const pctOf = (o) => (o && typeof o.percent === 'number' ? o.percent : null);
function level(p) { return p == null ? 'none' : p >= S.settings.danger ? 'danger' : p >= S.settings.caution ? 'warn' : 'ok'; }
const LV = { ok: ['var(--ok)', '여유'], warn: ['var(--warn)', '주의'], danger: ['var(--danger)', '위험'], none: ['var(--muted)', '입력 필요'] };
function hasData(sv) { return sv && sv.weekly && typeof sv.weekly.percent === 'number'; }
function isStale(o) { return o && o.reset && o.reset < Date.now(); }
function remain(ts) {
  if (!ts) return '';
  const ms = ts - Date.now();
  if (ms <= 0) return '초기화 시각 지남';
  const m = Math.floor(ms / 60e3), d = Math.floor(m / 1440), h = Math.floor((m % 1440) / 60);
  if (d > 0) return `${d}일 ${h}시간 남음`;
  if (h > 0) return `${h}시간 ${m % 60}분 남음`;
  return `${Math.max(1, m)}분 남음`;
}
function fmtDT(ts) {
  if (!ts) return '-';
  const d = new Date(ts);
  return `${d.getMonth() + 1}/${d.getDate()} ${String(d.getHours()).padStart(2, '0')}:${String(d.getMinutes()).padStart(2, '0')}`;
}
function ago(ts) {
  const m = Math.floor((Date.now() - ts) / 60e3);
  if (m < 1) return '방금';
  if (m < 60) return `${m}분 전`;
  if (m < 1440) return `${Math.floor(m / 60)}시간 전`;
  return `${Math.floor(m / 1440)}일 전`;
}
function localInput(ts) {
  if (!ts) return '';
  const d = new Date(ts), p = (n) => String(n).padStart(2, '0');
  return `${d.getFullYear()}-${p(d.getMonth() + 1)}-${p(d.getDate())}T${p(d.getHours())}:${p(d.getMinutes())}`;
}
function worst() {
  let best = null;
  KEYS.forEach((k) => {
    const sv = S.services[k]; if (!hasData(sv)) return;
    const p = Math.max(sv.weekly.percent, pctOf(sv.short) ?? 0);
    if (!best || p > best.p) best = { k, p };
  });
  return best;
}

/* ---------- 컴포넌트 ---------- */
function ring(size, k, wp, sp, big) {
  const c = SVC[k].c, C1 = 2 * Math.PI * 44, C2 = 2 * Math.PI * 32;
  const arc = (r, C, p, col) => p == null ? '' :
    `<circle class="arc" cx="50" cy="50" r="${r}" fill="none" stroke-width="8" stroke-linecap="round" transform="rotate(-90 50 50)" style="stroke:${col}" stroke-dasharray="${(clamp(p, 0, 100) / 100 * C).toFixed(1)} ${C.toFixed(1)}"/>`;
  return `<div class="ring" style="width:${size}px;height:${size}px">
    <svg viewBox="0 0 100 100" aria-hidden="true"><circle class="trk" cx="50" cy="50" r="44" fill="none" stroke-width="8"/><circle class="trk" cx="50" cy="50" r="32" fill="none" stroke-width="8"/>${arc(44, C1, wp, c)}${arc(32, C2, sp, 'color-mix(in srgb,' + c + ' 55%, var(--muted))')}</svg>
    <div class="ring-c"><b style="font-size:${big ? 30 : 20}px">${wp == null ? '–' : wp + '%'}</b><small>주간</small></div></div>`;
}
function badge(lv) { return `<span class="badge" style="--c:${LV[lv][0]}">${LV[lv][1]}</span>`; }
function sampleNote() {
  return KEYS.some((k) => S.services[k]?.sample) ? `<div class="notice">⚠ 예시 데이터가 섞여 있어요. 입력 탭에서 실제 값을 저장하면 그 서비스의 예시는 사라져요.</div>` : '';
}

/* ---------- 화면: 홈 ---------- */
function viewHome() {
  const w = worst(), wl = w ? level(w.p) : 'none';
  const upd = KEYS.map((k) => S.services[k]?.updatedAt || 0);
  const last = Math.max(...upd);
  const banner = w
    ? `<div class="card rise"><div class="row"><h2>${esc(SVC[w.k].name)} 사용량이 가장 높아요</h2>${badge(wl)}</div>
       <div class="sub">${w.p}% 사용 · 마지막 입력 ${last ? ago(last) : '-'}</div>
       <button class="btn" data-act="goto" data-to="input">값 업데이트</button></div>`
    : `<div class="card rise"><h2>아직 입력한 값이 없어요</h2><div class="sub">각 서비스의 사용량 화면을 보고 숫자를 직접 입력해 주세요.</div><button class="btn" data-act="goto" data-to="input">입력하러 가기</button></div>`;
  const cards = KEYS.map((k, i) => {
    const sv = S.services[k], m = SVC[k];
    if (!hasData(sv)) return `<div class="card ucard rise" style="--d:${80 + i * 70}ms"><button class="open" data-act="goto" data-to="input" data-svc="${k}"><div class="nm"><span>${m.name}</span></div>${ring(84, k, null, null)}<div class="small">입력 필요</div></button></div>`;
    const wp = sv.weekly.percent, sp = pctOf(sv.short), lv = level(Math.max(wp, sp ?? 0)), stale = isStale(sv.weekly) || isStale(sv.short);
    return `<div class="card ucard rise" style="--d:${80 + i * 70}ms">
      <button class="open" data-act="sheet" data-svc="${k}" aria-label="${m.name} 상세 보기, 주간 ${wp}%">
        <div class="nm"><span>${m.name}</span>${lv !== 'ok' ? `<span class="warn" style="--c:${LV[lv][0]}" aria-hidden="true">!</span>` : ''}</div>
        ${ring(84, k, wp, sp)}
        <div class="lines"><div><div class="ln1"><span class="dot" style="background:${m.c}"></span>주간 ${wp}%</div><div class="ln2" data-reset="${sv.weekly.reset || ''}">${sv.weekly.reset ? remain(sv.weekly.reset) : ''}</div></div>
        <div><div class="ln1"><span class="dot" style="background:color-mix(in srgb,${m.c} 55%,var(--muted))"></span>${m.short} ${sp ?? '-'}%</div><div class="ln2" data-reset="${sv.short.reset || ''}">${sv.short.reset ? remain(sv.short.reset) : (k === 'muse' && sv.extraLeft ? esc(sv.extraLeft) + ' 남음' : '')}</div></div></div>
      </button>
      <div class="foot">${stale ? badge('warn').replace('주의', '갱신 필요') : badge(lv)}<button class="chipbtn" data-act="goto" data-to="input" data-svc="${k}">값 업데이트</button></div></div>`;
  }).join('');
  return `<div class="head enter"><div><h1>AI 사용량</h1><div class="sub">직접 입력한 값 기준</div></div></div>${banner}<div class="cards">${cards}</div>${sampleNote()}`;
}

/* ---------- 시트 ---------- */
function openSheet(k) {
  const sv = S.services[k], m = SVC[k]; if (!hasData(sv)) return;
  const wp = sv.weekly.percent, sp = pctOf(sv.short);
  const row = (label, p, reset) => {
    const l = level(p);
    return `<div class="card"><div class="row"><h2>${label}</h2>${badge(l)}</div>
      <div class="row"><b style="font-size:26px">${p}%</b><span class="small">${reset ? `${fmtDT(reset)} 초기화 · ${remain(reset)}` : ''}</span></div>
      <div class="bar" role="img" aria-label="${label} ${p}%"><i data-w="${p}" style="background:${LV[l][0]}"></i></div></div>`;
  };
  const hist = S.history.filter((h) => h.k === k).slice(-7);
  const avg = hist.length ? Math.round(hist.reduce((a, h) => a + h.main, 0) / hist.length) : null;
  openLayer(`<div class="top"><div class="ini" style="background:${m.c}">${m.ini}</div><div style="flex:1"><h2 id="sh-t" style="font-size:20px">${m.name}</h2><div class="sub">${esc(sv.plan || '플랜 미입력')} · 입력 ${ago(sv.updatedAt)}</div></div><button class="iconbtn" data-act="close" aria-label="닫기"><svg viewBox="0 0 24 24"><path d="M6 6l12 12M18 6L6 18"/></svg></button></div>
    ${ring(160, k, wp, sp, true)}
    ${row('주간 한도', wp, sv.weekly.reset)}
    ${sp != null ? row(m.short + (k === 'muse' ? ' 사용' : ' 한도'), sp, sv.short.reset) : ''}
    ${k === 'muse' && sv.extraLeft ? `<div class="card"><div class="row"><h2>남은 추가 토큰</h2><b>${esc(sv.extraLeft)}</b></div></div>` : ''}
    <div class="card"><div class="row"><h2>최근 7회 입력 평균</h2><b>${avg == null ? '-' : avg + '%'}</b></div></div>
    <div class="two"><button class="btn ghost" data-act="analytics" data-svc="${k}">분석 보기</button><button class="btn" data-act="goto" data-to="input" data-svc="${k}">값 업데이트</button></div>`, 'sh-t');
  requestAnimationFrame(() => requestAnimationFrame(() => document.querySelectorAll('.sheet .bar i').forEach((e) => { e.style.width = e.dataset.w + '%'; })));
}
let lastFocus = null;
function openLayer(html, labelId) {
  closeLayer(true);
  lastFocus = document.activeElement;
  const o = $('#overlay');
  o.innerHTML = `<div class="scrim" data-act="close"></div><div class="sheet" role="dialog" aria-modal="true" aria-labelledby="${labelId}">${'<div class="grab"></div>'}${html}</div>`;
  requestAnimationFrame(() => requestAnimationFrame(() => { $('.scrim', o)?.classList.add('open'); $('.sheet', o)?.classList.add('open'); $('.iconbtn', o)?.focus(); }));
  document.body.style.overflow = 'hidden';
}
function closeLayer(instant) {
  const o = $('#overlay'), sh = $('.sheet', o);
  if (!sh) return;
  document.body.style.overflow = '';
  const done = () => { o.innerHTML = ''; if (lastFocus && document.contains(lastFocus)) lastFocus.focus(); };
  if (instant) { o.innerHTML = ''; return; }
  sh.classList.remove('open'); $('.scrim', o)?.classList.remove('open');
  setTimeout(done, 350);
}

/* ---------- 화면: 분석 ---------- */
let AN = { scope: 'all', days: 7 };
function series(k, days) {
  const from = Date.now() - (days - 1) * D, f = ymd(from);
  const by = {};
  S.history.filter((h) => h.k === k && h.d >= f).forEach((h) => {
    const e = by[h.d] || (by[h.d] = { d: h.d, main: 0, second: 0 });
    e.main = Math.max(e.main, h.main); e.second = h.second;
  });
  return Object.values(by).sort((a, b) => a.d < b.d ? -1 : 1);
}
function chart(lines, days) {
  const W = 340, Ht = 180, L = 28, R = 8, T = 8, B = 22, pw = W - L - R, ph = Ht - T - B;
  const t0 = new Date(ymd(Date.now() - (days - 1) * D) + 'T00:00:00').getTime();
  const x = (d) => L + clamp((new Date(d + 'T00:00:00').getTime() - t0) / ((days - 1) * D), 0, 1) * pw;
  const y = (v) => T + ph - clamp(v, 0, 100) / 100 * ph;
  let g = [0, 25, 50, 75, 100].map((v) => `<line class="grid" x1="${L}" x2="${W - R}" y1="${y(v)}" y2="${y(v)}"/><text x="${L - 4}" y="${y(v) + 3}" text-anchor="end">${v}</text>`).join('');
  [S.settings.caution, S.settings.danger].forEach((v, i) => { g += `<line x1="${L}" x2="${W - R}" y1="${y(v)}" y2="${y(v)}" stroke="${i ? 'var(--danger)' : 'var(--warn)'}" stroke-dasharray="3 4" stroke-width="1" opacity=".7"/>`; });
  const ticks = days === 7 ? [0, 1, 2, 3, 4, 5, 6] : [0, 7, 14, 21, 29];
  g += ticks.map((i) => { const dt = new Date(t0 + i * D); return `<text x="${x(ymd(dt))}" y="${Ht - 6}" text-anchor="${i === ticks[ticks.length - 1] ? 'end' : 'middle'}">${dt.getMonth() + 1}/${dt.getDate()}</text>`; }).join('');
  const paths = lines.map((ln) => {
    if (!ln.pts.length) return '';
    const d = ln.pts.map((p, i) => `${i ? 'L' : 'M'}${x(p.d).toFixed(1)} ${y(p.v).toFixed(1)}`).join('');
    const dots = days === 7 ? ln.pts.map((p) => `<circle class="pt" cx="${x(p.d).toFixed(1)}" cy="${y(p.v).toFixed(1)}" r="3" style="fill:${ln.c}"/>`).join('') : '';
    return `<path class="${ln.dash ? '' : 'ln'}" ${ln.dash ? '' : 'pathLength="1"'} d="${d}" fill="none" stroke-width="2.5" stroke-linecap="round" stroke-linejoin="round" style="stroke:${ln.c}" ${ln.dash ? 'stroke-dasharray="5 5" opacity=".7"' : ''}/>${dots}`;
  }).join('');
  return `<svg class="chart" viewBox="0 0 ${W} ${Ht}" role="img" aria-label="${days}일 사용량 추이">${g}${paths}</svg>`;
}
function viewAnalytics() {
  const days = AN.days, sc = AN.scope;
  const ks = sc === 'all' ? KEYS : [sc];
  const lines = [];
  ks.forEach((k) => {
    const s = series(k, days);
    lines.push({ c: SVC[k].c, pts: s.map((e) => ({ d: e.d, v: e.main })), name: SVC[k].name + (sc === 'all' ? '' : ' · ' + SVC[k].short) });
    if (sc !== 'all') lines.push({ c: SVC[k].c, dash: true, pts: s.map((e) => ({ d: e.d, v: e.second })), name: SVC[k].name + ' · 주간' });
  });
  const mains = lines.filter((l) => !l.dash).flatMap((l) => l.pts.map((p) => p.v));
  const has = mains.length > 0;
  const avg = has ? Math.round(mains.reduce((a, b) => a + b, 0) / mains.length) : null, max = has ? Math.max(...mains) : null;
  const over = mains.filter((v) => v >= S.settings.caution).length;
  const legend = lines.map((l) => `<span><i class="${l.dash ? 'dash' : ''}" style="${l.dash ? '' : 'background:' + l.c}"></i>${esc(l.name)}</span>`).join('');
  const f = ymd(Date.now() - (days - 1) * D);
  const rows = S.history.filter((h) => ks.includes(h.k) && h.d >= f).sort((a, b) => a.d < b.d ? 1 : -1).slice(0, 30);
  const idx = (h) => S.history.indexOf(h);
  return `<div class="head enter"><div><h1>분석</h1><div class="sub">입력한 기록 기준 · 하루 최고값</div></div></div>
    <div class="seg enter" role="group" aria-label="서비스">${[['all', '전체'], ...KEYS.map((k) => [k, SVC[k].name])].map(([v, n]) => `<button data-act="scope" data-v="${v}" aria-pressed="${sc === v}">${n}</button>`).join('')}</div>
    <div class="seg enter" role="group" aria-label="기간">${[7, 30].map((n) => `<button data-act="days" data-v="${n}" aria-pressed="${days === n}">최근 ${n}일</button>`).join('')}</div>
    <div class="card enter">${has ? chart(lines, days) + `<div class="legend">${legend}</div>` : `<div class="sub" style="padding:24px 0;text-align:center">이 기간에 입력한 기록이 없어요.<br>입력 탭에서 값을 저장하면 그래프가 생겨요.</div>`}</div>
    <div class="tiles enter"><div class="tile"><span class="small">평균</span><b>${avg ?? '-'}<small>${has ? '%' : ''}</small></b></div><div class="tile"><span class="small">최고</span><b>${max ?? '-'}<small>${has ? '%' : ''}</small></b></div><div class="tile"><span class="small">주의 이상</span><b>${over}<small>회</small></b></div></div>
    ${rows.length ? `<div class="card enter"><h2>기록 <span class="small">(* 예시)</span></h2><div class="hist">${rows.map((h) => `<div><span><span class="dot" style="background:${SVC[h.k].c}"></span> ${h.d.slice(5).replace('-', '/')} ${SVC[h.k].name}${h.sample ? '*' : ''}</span><span class="small">${h.main}% · 주간 ${h.second}%</span><button class="x" data-act="delh" data-i="${idx(h)}" aria-label="기록 삭제">×</button></div>`).join('')}</div></div>` : ''}`;
}

/* ---------- 화면: 입력 ---------- */
let IN = { svc: 'claude' };
function viewInput() {
  const k = IN.svc, m = SVC[k], sv = S.services[k] || {};
  const w = sv.weekly || {}, s = sv.short || {};
  const real = !sv.sample;
  const v = (x) => (x == null || !real ? '' : x);
  return `<div class="head enter"><div><h1>입력</h1><div class="sub">각 서비스 화면에서 본 숫자를 적어 주세요</div></div></div>
    <div class="seg enter" role="group" aria-label="서비스 선택">${KEYS.map((x) => `<button data-act="insvc" data-v="${x}" aria-pressed="${x === k}">${SVC[x].name}</button>`).join('')}</div>
    <form class="card enter" id="f" novalidate>
      <div class="field"><label for="plan">플랜</label><select id="plan" class="seg" style="min-height:48px;padding:0 10px;width:100%">${m.plans.map((p) => `<option ${p === sv.plan ? 'selected' : ''}>${p}</option>`).join('')}</select></div>
      <div class="two"><div class="field"><label for="wp">주간 사용 (%)</label><input id="wp" type="number" inputmode="numeric" min="0" max="100" step="1" value="${v(w.percent)}" placeholder="0–100"></div>
      <div class="field"><label for="wr">주간 초기화 시각</label><input id="wr" type="datetime-local" value="${real ? localInput(w.reset) : ''}"></div></div>
      <div class="two"><div class="field"><label for="sp">${m.short} 사용 (%)</label><input id="sp" type="number" inputmode="numeric" min="0" max="100" step="1" value="${v(s.percent)}" placeholder="0–100"></div>
      ${k === 'muse' ? `<div class="field"><label for="el">남은 추가 토큰</label><input id="el" type="text" value="${real ? esc(sv.extraLeft || '') : ''}" placeholder="예: 1B"></div>`
        : `<div class="field"><label for="sr">${m.short} 초기화 시각</label><input id="sr" type="datetime-local" value="${real ? localInput(s.reset) : ''}"></div>`}</div>
      <div class="err" id="err" role="alert"></div>
      <button class="btn" type="submit">저장</button>
      <div class="small">비워 둔 칸은 저장되지 않아요. 저장하면 오늘 기록에도 추가돼요.</div>
    </form>`;
}
function submitInput() {
  const k = IN.svc, g = (id) => $('#' + id)?.value.trim() ?? '';
  const num = (id) => (g(id) === '' ? null : Number(g(id)));
  const wp = num('wp'), sp = num('sp'), err = $('#err');
  for (const [n, label] of [[wp, '주간'], [sp, SVC[k].short]]) {
    if (n != null && (!Number.isFinite(n) || n < 0 || n > 100)) { err.textContent = `${label} 사용량은 0~100 사이 숫자로 적어 주세요.`; return; }
  }
  if (wp == null) { err.textContent = '주간 사용량(%)은 꼭 필요해요.'; return; }
  const ts = (id) => (g(id) ? new Date(g(id)).getTime() : null);
  const old = S.services[k] || {};
  const keep = old.sample ? {} : old;
  const sv = {
    plan: g('plan'),
    weekly: { percent: Math.round(wp), reset: ts('wr') ?? (keep.weekly?.reset || null) },
    short: { percent: sp == null ? (keep.short?.percent ?? null) : Math.round(sp), reset: k === 'muse' ? null : (ts('sr') ?? (keep.short?.reset || null)) },
    updatedAt: Date.now(), sample: false,
  };
  if (k === 'muse') sv.extraLeft = g('el') || keep.extraLeft || '';
  if (old.sample) S.history = S.history.filter((h) => h.k !== k);
  S.services[k] = sv;
  const today = ymd(Date.now()), main = Math.max(sv.short.percent ?? 0, sv.weekly.percent);
  const e = S.history.find((h) => h.k === k && h.d === today && !h.sample);
  if (e) { e.main = Math.max(e.main, main); e.second = sv.weekly.percent; } else S.history.push({ d: today, k, main, second: sv.weekly.percent });
  S.history.sort((a, b) => a.d < b.d ? -1 : a.d > b.d ? 1 : 0);
  save(); toast(`${SVC[k].name} 저장했어요`); go('home');
}

/* ---------- 화면: 설정 ---------- */
function viewSettings() {
  const st = S.settings;
  const sl = (id, label, val, col) => `<div class="rng"><div class="row"><label for="${id}" style="font-weight:600">${label}</label><b id="${id}v" style="color:${col}">${val}%</b></div><input id="${id}" type="range" min="10" max="100" step="5" value="${val}" data-act="range" style="accent-color:${col}"></div>`;
  return `<div class="head enter"><div><h1>설정</h1></div></div>
    <div class="card enter"><h2>알림 한도</h2><div class="sub">이 값을 넘으면 카드 색이 바뀌어요 (주의 ≥ 위험 사이 최소 5% 간격)</div>${sl('th1', '주의', st.caution, 'var(--warn)')}${sl('th2', '위험', st.danger, 'var(--danger)')}</div>
    <div class="card enter"><div class="row" style="align-items:center"><div><h2>다크 모드</h2><div class="sub">끄면 라이트 모드</div></div><button class="sw" role="switch" aria-checked="${st.dark}" aria-label="다크 모드" data-act="dark"></button></div></div>
    <div class="card enter"><h2>홈 화면에 추가하기 (iPhone)</h2><ol class="steps"><li><b>1</b><span>Safari로 이 페이지를 열어요 (다른 브라우저 X)</span></li><li><b>2</b><span>아래 가운데 <b style="display:inline;background:none;color:inherit;width:auto">공유</b> 버튼을 눌러요</span></li><li><b>3</b><span><b style="display:inline;background:none;color:inherit;width:auto">홈 화면에 추가</b>를 눌러요</span></li></ol></div>
    <div class="card enter"><h2>데이터</h2><div class="sub">모든 값은 이 기기의 브라우저에만 저장돼요. 기기를 바꾸거나 Safari 데이터를 지우면 사라지니 가끔 내보내 두세요.</div>
      <div class="two"><button class="btn ghost" data-act="export">내보내기</button><button class="btn ghost" data-act="import">가져오기</button></div>
      <div class="two"><button class="btn ghost" data-act="sample">예시 데이터로</button><button class="btn danger" data-act="clear">전부 삭제</button></div></div>
    <div class="card enter"><h2>이 앱이 못 하는 것</h2><div class="sub">· 각 서비스 사이트에 로그인해서 값을 자동으로 가져오기 (브라우저 보안 규칙상 웹앱에서는 불가)<br>· iOS 위젯 (웹앱은 위젯을 만들 수 없어요)<br>· 한도 임박 푸시 알림</div></div>`;
}
function importDialog() {
  openLayer(`<h2 id="im-t" style="font-size:18px">가져오기</h2><div class="sub">내보내기로 복사해 둔 내용을 붙여넣어 주세요. 현재 데이터는 덮어써져요.</div><textarea id="imt" aria-label="가져올 데이터"></textarea><div class="err" id="imerr" role="alert"></div><div class="two"><button class="btn ghost" data-act="close">취소</button><button class="btn" data-act="doimport">가져오기</button></div>`, 'im-t');
}
function confirmDialog(title, msg, act) {
  openLayer(`<h2 id="cf-t" style="font-size:18px">${esc(title)}</h2><div class="sub">${esc(msg)}</div><div class="two"><button class="btn ghost" data-act="close">취소</button><button class="btn danger" data-act="${act}">확인</button></div>`, 'cf-t');
}

/* ---------- 라우터/이벤트 ---------- */
let tab = 'home';
const VIEWS = { home: viewHome, analytics: viewAnalytics, input: viewInput, settings: viewSettings };
function render() {
  document.documentElement.dataset.theme = S.settings.dark ? 'dark' : 'light';
  $('meta[name=theme-color]').content = S.settings.dark ? '#0B0B0F' : '#F4F4F6';
  $('#view').innerHTML = VIEWS[tab]();
  document.querySelectorAll('#tabbar button').forEach((b) => b.setAttribute('aria-current', b.dataset.tab === tab ? 'page' : 'false'));
}
function go(t, noScroll) { tab = t; closeLayer(true); render(); if (!noScroll) window.scrollTo(0, 0); }
function toast(msg) { const t = $('#toast'); t.textContent = msg; t.classList.add('show'); clearTimeout(toast.t); toast.t = setTimeout(() => t.classList.remove('show'), 2400); }

document.addEventListener('click', (e) => {
  const tb = e.target.closest('#tabbar button');
  if (tb) { go(tb.dataset.tab); return; }
  const el = e.target.closest('[data-act]'); if (!el) return;
  const a = el.dataset.act, d = el.dataset;
  switch (a) {
    case 'goto': if (d.svc) IN.svc = d.svc; go(d.to); break;
    case 'sheet': openSheet(d.svc); break;
    case 'close': closeLayer(); break;
    case 'analytics': AN.scope = d.svc; go('analytics'); break;
    case 'scope': AN.scope = d.v; render(); break;
    case 'days': AN.days = Number(d.v); render(); break;
    case 'insvc': IN.svc = d.v; render(); break;
    case 'delh': S.history.splice(Number(d.i), 1); save(); render(); break;
    case 'dark': S.settings.dark = !S.settings.dark; save(); render(); break;
    case 'export': {
      const txt = JSON.stringify(S, null, 1);
      (navigator.clipboard?.writeText(txt) ?? Promise.reject()).then(() => toast('클립보드에 복사했어요'), () => {
        const a2 = document.createElement('a'); a2.href = URL.createObjectURL(new Blob([txt], { type: 'application/json' })); a2.download = 'ai-usage-backup.json'; a2.click(); toast('파일로 저장했어요');
      });
      break;
    }
    case 'import': importDialog(); break;
    case 'doimport': {
      try {
        const o = JSON.parse($('#imt').value);
        if (!validState(o)) throw new Error();
        S = o; save(); go('settings'); toast('가져왔어요');
      } catch (err) { $('#imerr').textContent = '형식이 올바르지 않아요. 내보내기로 복사한 내용 전체를 붙여넣어 주세요.'; }
      break;
    }
    case 'sample': confirmDialog('예시 데이터로 바꿀까요?', '입력한 값과 기록이 모두 예시로 교체돼요.', 'dosample'); break;
    case 'dosample': { const dark = S.settings.dark; S = sampleState(); S.settings.dark = dark; save(); go('settings'); toast('예시 데이터로 바꿨어요'); break; }
    case 'clear': confirmDialog('전부 삭제할까요?', '모든 입력 값과 기록이 지워지고 되돌릴 수 없어요.', 'doclear'); break;
    case 'doclear': { const st = S.settings; S = { v: 1, settings: st, services: {}, history: [] }; save(); go('settings'); toast('삭제했어요'); break; }
  }
});
document.addEventListener('submit', (e) => { if (e.target.id === 'f') { e.preventDefault(); submitInput(); } });
document.addEventListener('input', (e) => {
  if (e.target.dataset.act !== 'range') return;
  let a = Number($('#th1').value), b = Number($('#th2').value);
  if (e.target.id === 'th1') { a = Math.min(a, b - 5); } else { b = Math.max(b, a + 5); }
  $('#th1').value = a; $('#th2').value = b; $('#th1v').textContent = a + '%'; $('#th2v').textContent = b + '%';
  S.settings.caution = a; S.settings.danger = b; save();
});
document.addEventListener('keydown', (e) => { if (e.key === 'Escape') closeLayer(); });

/* 남은 시간 글자만 30초마다 갱신 (화면을 다시 그리지 않아요) */
setInterval(() => document.querySelectorAll('[data-reset]').forEach((el) => { if (el.dataset.reset) el.textContent = remain(Number(el.dataset.reset)); }), 30e3);
document.addEventListener('visibilitychange', () => { if (!document.hidden && tab === 'home' && !$('.sheet')) render(); });

render();
if ('serviceWorker' in navigator && location.protocol !== 'file:') navigator.serviceWorker.register('sw.js').catch(() => {});
