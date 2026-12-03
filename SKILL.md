---
name: hlc-slides
description: HLC Lab (Sapienza) Slidev theme and figure style. Use when making or restyling a Slidev deck for the HLC Lab / Sapienza (talks, thesis defences, conference slides), or when asked for "HLC style", "the HLC template", or animated figures in the same style as the Bine-in-NCCL deck. Installs the theme (cover, footer, fonts, logos) matched 1:1 to the HLC PowerPoint template, and gives the conventions for animated, click-driven Vue figures and results charts.
---

# HLC slides: theme + figure style

Two halves: the **theme** (copy files, never re-derive) and the **figure style** (how to build each visual).
Pair with the `slidev` skill for Slidev syntax.

## 1. Install the theme

```bash
~/.claude/skills/hlc-slides/scripts/new-deck.sh <deck-dir> [deck.md]
```

This copies into the deck root:
- `style.css`: font, title/kicker sizes, margins, cover layout, CSS tokens, `.kicker .card .banner .cite` helpers
- `global-bottom.vue`: the navy footer (hlc logo | Sapienza logo, footer text, page number). It shows when the
  headmatter has `hlcFooter: <text>` and is hidden on `cover`/`section`/`end` layouts.
- `public/`: `hlc-logo.png` (footer), `hlc-logo-full.png` (cover, with the "High-Performance Large-Scale
  Computing" text), `sapienza-logo.png`, `hlc-stripes.png` (cover bars), `fonts/URWGothic-{Book,Demi}.otf`
- `assets/cover.md` as the starter deck, if the file doesn't exist. It has the cover and one content slide with the anatomy below.

Restart the dev server after installing (new `public/` files and headmatter are not hot-reloaded).

### What the theme is (all matched to the HLC PowerPoint template, PDF 960×540 pt → canvas 980 px, 1 pt = 1.0208 px)

| Element | Value |
|---|---|
| Font | Century Gothic look. **Use the bundled URW Gothic** (`HLC Gothic` face). Don't add `local('Century Gothic')`: on Linux fontconfig silently maps it to Liberation Sans. |
| Navy (cover bg, footer) | `#1d4763` |
| Title | 30.6 px bold, `#123447` (white in dark mode) |
| Kicker (section label above the title) | 14.3 px bold, `#2f6584` (dark: `#86b4cf`) |
| Footer | 40.4 px tall, text 11.2 px `#bcd8e8`, hlc logo h 17.7 px at x 44, Sapienza h 22 px at x 135 |
| Margins | 44 px left/right, 42.8 px top |
| Cover | logos top-left/right, stripes bottom-right, kicker `#86b4cf`, title 28.6 px white, place line 22.5 px `#bcd8e8`, author 16.3 px white, contributors 12.25 px `#bcd8e8` |

If assets ever need re-extracting from a PDF of the template: images in that PDF use **premultiplied alpha**.
Divide RGB by alpha, or the faint logo bars turn dark grey instead of light blue `#83b1cc`. Use
`pdftocairo -svg` for image positions and `pdftotext -bbox` for text boxes.

## 2. Slide anatomy

```md
---
clicks: N            # = number of [click] steps the figure uses
---

<div class="kicker">Section · Subsection</div>

# One claim per title

<MyFigure :step="$clicks" class="mx-auto block mt-3" />

<div class="cite">source · machine · how measured</div>

<!--
Speaker notes: everything that would otherwise be text on the slide.
[click] one line per click, in order.
-->
```

- **Minimal text on the slide.** Explanations go in the speaker notes, one `[click]` line per step. A text-heavy
  slide is a failure. If a point needs a paragraph, make it a figure.
- Titles state the claim ("Bine tree vs NCCL tree, ring and Bine butterfly", "Why PAT: pack the pieces, post once").
- One takeaway line at the end, either as a `.banner` (navy block) or as a ✓ / ✗ verdict pair (green / red, bold).
- `.cite` sits at the bottom left above the footer. Keep it to one line.
- Short talk = few slides. When the user says it's too much, collapse to one slide with the key numbers.

## 3. Figures: one Vue component per slide in `components/`

**Click-driven.** Take `step` as a prop, `withDefaults(defineProps<{ step?: number }>(), { step: 0 })`, and pass
`:step="$clicks"`. Never use `v-click` inside figures. Document the clicks in the header comment:

```ts
/**
 * What it shows (thesis §x.y).
 * step = $clicks:
 *  1 …
 *  2 …
 */
```

**Reveal pattern.**
- Panels not yet introduced are dimmed: `.panel.dim { opacity: .12 }`.
- **Nothing animates while dimmed.** Start CSS animations only when the panel's click arrives, e.g. `.dim .pop { animation: none; opacity: 0 }`,
  or re-key the SVG (`:key="'a' + (step >= 1)"`).
- Later elements fade in with `:style="{ opacity: step >= k ? 1 : 0 }"` and `transition: opacity .4s`.
  This keeps the layout stable, with no reflow on click.

**Looping animations.**
- Use one `setInterval` tick (≈750–800 ms per step), cleared in `onUnmounted`, and derive the phase as `tick % period` (period = steps + 1–2 pause slots).
- Keep **the same step duration across related slides**, e.g. broadcast and reduce.
- Animations that represent a running algorithm loop forever while their click is active.
- Transitions *between* phases, such as a redistribution, start from the completed state of the previous click and only animate the change. Reset the tick on `watch(step)`.

**Colour.**
- Ranks/blocks use the fixed 8-colour palette, indexed by rank, never cycled differently per slide:
  `['#2563eb','#16a34a','#ea580c','#dc2626','#9333ea','#0891b2','#ca8a04','#db2777']`. Node labels are white monospace.
- Series (algorithms) have one fixed colour each across the whole deck:
  - hero / "ours" is green `#059669` (dark `#10b981` or `#34d399`), drawn thicker;
  - the baseline ring is orange `#c2410c`;
  - the other baseline is slate `#475569` (dark `#cbd5e1`);
  - variants are violet `#7c3aed`.
- Status is ✓ `#059669` / ✗ `#dc2626` (dark `#34d399` / `#f87171`). Status colours are never reused for a series.
- Every component defines its colours as CSS vars in an **unscoped** `<style>` block, light on the root class and dark under
  `html.dark .root`. Layout lives in `<style scoped>`. Shared tokens: `var(--c-card)`, `var(--c-kicker)`.

**SVG details.**
- `svg { overflow: visible }`.
- Thin strokes: edges 2 px at 0.22–0.45 opacity, flows 3–3.5 px with arrow markers.
- Labels use `currentColor` so they follow the theme.
- Put long text (headers, side panels, captions) in HTML, not SVG `<text>`, so it wraps and never clips.

**Results charts** (see `examples/ArResults.vue`, a self-contained layout demo on toy α–β data):
- Log–log latency vs ranks. Small multiples with a **shared y-domain**. Never use dual axes.
- Size selector buttons above the chart; clicks step through a chosen subset of sizes.
- Animate size changes: draw lines as `<path>` with the CSS `d: path(...)` property and `transition: d .5s`, and give dots `transition: cy .5s` and labels `transition: y .5s`, so the chart morphs between sizes. A `<polyline>` `points` attribute does not animate.
- Direct labels at the line ends, nudged apart by at least 14 px, plus a legend row.
- Hover crosshair + tooltip with all series at that x.
- When protocols matter, show "SIMPLE" and "best protocol" panels. The best-protocol panel takes the per-point min, with a **hollow marker when LL won**.
- One speedup chip centred under each panel, at the scale where the hero does best (skip single-node points). Chips **name the winner and what it beat**: "Bine tree +20% vs NCCL tree", or "NCCL ring 2.3×" in the loss colour. Never say a generic "NCCL". Chips never wrap: `white-space: nowrap`, short labels.
- Images with gamma/colour-profile chunks (e.g. QR codes on the navy) render a shade off in the browser: re-save them without the chunks so their background matches `#1d4763`.
- Close series → a tight log domain with 1-2-5 ticks.

**Mechanism figures** (see `examples/ChannelSplit.vue`, `examples/BineArTree.vue`):
- Show the real data movement (blocks, chunks, FIFO slots) with sizes proportional to bytes.
- Show the comparison side by side (slice vs pos, one root vs one per channel), each with a one-line verdict.

**Summary cards** (see `examples/Conclusions.vue`):
- 2×2 cards revealed per click. Each card has a headline number with what it is measured against, then a ✓ line and a ✗ line.
- The main contribution gets an accent border.

## 4. Verify by looking

After any change, render and look. Don't trust the code.

```bash
(timeout 150 npx slidev deck.md --port 3051 > /tmp/srv.log 2>&1 &)   # changes to clicks/new slides need a restart
~/.claude/skills/hlc-slides/scripts/shot.sh 3051 <outdir> light '5?clicks=3' '6'
~/.claude/skills/hlc-slides/scripts/shot.sh 3051 <outdir> dark  '5?clicks=3'
```

Check for:
- text overlapping the footer (bottom 40 px) or each other;
- overflow past the 44 px side margins;
- clipped SVG labels;
- dark-mode contrast.

Pitfalls:
- Never `pkill -f` with a pattern that also matches your own shell command.
- Never pass `""` as a chromium argument.
- Dark-mode headless captures occasionally clip SVG text. Re-check in a real browser before "fixing" it.
