// 2027 BINGO: tap a cell to circle it; a finished row, column or diagonal lights up as BINGO.
const ORANGE = "#F5A623", INK = "#F4F4F5", GRAY = "#F4F4F5B3", WELL = "#1B2029", PALE = "#FFE3A3", GROUND = "#0E1116";
const FULL = { maxWidth: "infinity", maxHeight: "infinity" }, LEFT = { maxWidth: "infinity", frameAlign: "leading" };
// emoji, short label (cells under 100 pt wide), full label
const G = [
  ["🧾", "구독 목록", "구독 목록 작성"], ["✂️", "자동화 끄기", "안 쓰는 자동화 끄기"], ["📝", "결정 한 줄", "결정 한 줄 쓰기"], ["💸", "고정비 절감", "월 고정비 줄이기"], ["🎯", "2개만", "프로젝트 2개만"],
  ["🗂️", "나머지 보류", "나머지는 보류"], ["✅", "1개 완료", "프로젝트 1개 완료"], ["🚫", "신규 0", "한 달 새 프로젝트 0"], ["📅", "브리핑 주1", "브리핑 주 1회"], ["📵", "시세 끊기", "시세 끊기 한 달"],
  ["📊", "투자 점검", "분기 투자 점검"], ["⏱️", "시간 재기", "수작업 시간 재기"], ["⭐", "FREE", "FREE"], ["📈", "절감 숫자화", "절감 시간 숫자화"], ["👥", "동료 1명", "동료 1명이 사용"],
  ["🗣️", "상사 공유", "상사에게 공유"], ["📄", "성과 1장", "성과 정리 1장"], ["✍️", "기준 5개", "직장 기준 5개"], ["🔢", "점수 6회", "월간 점수 6회"], ["🧭", "6/30 결정", "6/30 결정"],
  ["🌙", "4주 쉬기", "4주 연속 쉬기"], ["🛋️", "저녁 12회", "쉬는 저녁 12회"], ["🗒️", "메모 추적", "메모 1장 추적"], ["🙅", "대시보드 금지", "대시보드 금지"], ["🎉", "상반기 회고", "상반기 회고"],
];
const START = G.map((_, i) => (i === 12 ? 1 : 0));
const LINES = [0, 1, 2, 3, 4].flatMap(i => [[0, 1, 2, 3, 4].map(j => i * 5 + j), [0, 1, 2, 3, 4].map(j => j * 5 + i)]).concat([[0, 6, 12, 18, 24], [4, 8, 12, 16, 20]]);
const marks = s => (Array.isArray(s.marks) && s.marks.length === 25 ? s.marks : START);
const calc = m => { const hit = LINES.filter(l => l.every(i => m[i])); return { n: hit.length, hot: new Set(hit.flat()), done: m.filter(Boolean).length }; };
// unmarked cells of the line that is closest to done
const next = m => LINES.map(l => l.filter(i => !m[i])).filter(x => x.length).sort((a, b) => a.length - b.length)[0] || [];

const root = { containerBackground: { linear: [GROUND, GROUND] }, tint: ORANGE, color: INK, lineGap: 3, padding: 4, ...FULL };
const t = (s, font, weight, o = {}) => Text(String(s), { font, weight, lineLimit: 1, ...o });
const chip = t("BINGO!", 13, "bold", { color: GROUND, background: ORANGE, cornerRadius: 8, padding: { horizontal: 8 }, height: 24 });
const fill = (label, action, args, w, h, say, o = {}) => Button({ action, args, label: say }, ZStack({ width: w, height: h, maxWidth: w ? undefined : "infinity", background: ORANGE, cornerRadius: 10, ...o }, t(label, 13, "semibold", { color: GROUND, lineLimit: w ? 1 : 2, textAlign: "center", padding: { horizontal: 4 } })));

const cell = (i, w, h, m, hot, full, tall) => {
  const [e, short, long] = G[i], on = !!m[i], lit = hot.has(i);
  const ink = lit ? GROUND : on ? ORANGE : INK;
  return Button({ action: "toggle", args: { i }, label: long + (on ? ", 완료" : ", 미완료") }, ZStack({ align: "topTrailing", width: w, height: h, background: lit ? ORANGE : WELL, cornerRadius: 10, border: on ? { color: lit ? PALE : ORANGE, width: 2 } : undefined },
    VStack({ spacing: 0, align: "center", ...FULL, frameAlign: "center", lineGap: 0 }, Text(e, { font: 13, height: 20 }),
      i === 12 && tall ? Icon("star", { font: 13, style: "fill", color: ink }) : Text(full ? long : short, { font: 13, weight: "semibold", color: ink, lineLimit: 2, textAlign: "center" })),
    on ? ZStack({ width: 22, height: 22, clip: "circle", background: lit ? GROUND : ORANGE, margin: 2 }, Icon("check", { font: 11, weight: "bold", color: lit ? ORANGE : GROUND })) : null));
};
const grid = (ctx, top, m, c) => {
  const gap = 4, w = Math.floor((ctx.width - 40 - 4 * gap) / 5), h = Math.floor((ctx.height - 40 - top - 4 * gap) / 5);
  return VStack({ spacing: gap }, [0, 1, 2, 3, 4].map(r => HStack({ spacing: gap }, [0, 1, 2, 3, 4].map(k => cell(r * 5 + k, w, h, m, c.hot, w >= 100, ctx.height > 400)))));
};
const head = (c, tall) => tall ? HStack({ spacing: 12, height: 32, maxWidth: "infinity" }, c.n ? Icon("trophy", { font: 20, style: "fill", color: ORANGE, label: "BINGO" }) : null, Progress({ value: c.done, total: 25, tint: ORANGE, maxWidth: "infinity" }),
  c.done === 25 ? fill("다시 시작", "reset", {}, 88, 32, "다시 시작") : null)
  : HStack({ spacing: 8, height: 32, maxWidth: "infinity" }, t("2027 BINGO", 17, "bold", { color: ORANGE }), c.n ? chip : null, Spacer(),
  c.done === 25 ? fill("다시 시작", "reset", {}, 88, 32, "다시 시작") : t("빙고 " + c.n + "줄 · " + c.done + "/25", 13, "regular", { color: GRAY, contentTransition: "numericText" }));

const small = (m, c) => {
  const nx = next(m)[0];
  return VStack({ ...root, align: "leading", spacing: 0 }, t(c.n + "줄", 34, "bold", { accentable: true, contentTransition: "numericText", ...LEFT }), t("빙고 · " + c.done + "/25", 13, "regular", { color: GRAY, ...LEFT }), Spacer({ minLength: 8 }),
    nx === undefined ? fill("다시 시작", "reset", {}, null, 40, "다시 시작") : fill(G[nx][0] + " " + G[nx][1], "toggle", { i: nx }, null, 40, "완료: " + G[nx][2]));
};
const medium = (m, c) => {
  const dots = Dots({ data: m.map((v, i) => (v ? (c.hot.has(i) ? 1 : 0.5) : 0)), columns: 5, gap: 0.3, shape: "circle", color: ORANGE, width: 96, height: 96, frameAlign: "center" });
  const rows = next(m).slice(0, 2).map(i => HStack({ spacing: 8, height: 32 }, t(G[i][0] + " " + G[i][1], 13, "semibold", LEFT), fill("완료", "toggle", { i }, 56, 32, "완료: " + G[i][2])));
  return HStack({ ...root, spacing: 16, align: "center" }, dots,
    VStack({ align: "leading", spacing: 4, ...LEFT }, VStack({ align: "leading", spacing: 8, ...LEFT }, HStack({ spacing: 8 }, t("2027 BINGO", 15, "bold", { color: ORANGE }), c.n ? chip : null),
      t("빙고 " + c.n + "줄 · " + c.done + "/25", 13, "regular", { color: GRAY, ...LEFT })), Spacer({ minLength: 2 }),
      rows.length ? rows : fill("다시 시작", "reset", {}, 88, 32, "다시 시작")));
};

widget = {
  layout: 2,
  initialState: { marks: START },
  actions: {
    async toggle(ctx, a) { const m = marks(ctx.state).slice(); if (a.i !== 12 && a.i >= 0 && a.i < 25) m[a.i] = m[a.i] ? 0 : 1; ctx.state.marks = m; },
    async reset(ctx) { ctx.state.marks = START.slice(); },
  },
  render(ctx) {
    const m = marks(ctx.state), c = calc(m);
    if (ctx.family === "small") return small(m, c);
    if (ctx.family === "medium") return medium(m, c);
    return VStack({ ...root, spacing: 8 }, head(c, ctx.height > 400 && ctx.width < 500), grid(ctx, 40, m, c));
  },
  extraWide: ctx => widget.render(ctx),
  lockScreen: {
    circular: ctx => { const c = calc(marks(ctx.state)); return Gauge({ value: c.done, max: 25, valueLabel: String(c.n), label: "빙고", style: "circularCapacity" }); },
    rectangular: ctx => { const c = calc(marks(ctx.state)); return VStack({ align: "leading", spacing: 0, maxWidth: "infinity", frameAlign: "leading" },
      Text("2027 BINGO", { font: 15, weight: "semibold", lineLimit: 1 }), Text("빙고 " + c.n + "줄 · " + c.done + "/25", { font: 15, lineLimit: 1 }), Progress({ value: c.done, total: 25 })); },
    inline: ctx => { const c = calc(marks(ctx.state)); return Text("빙고 " + c.n + "줄 · " + c.done + "/25", { lineLimit: 1 }); },
  },
};
