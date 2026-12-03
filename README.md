# hlc-slides

A [Claude Code](https://claude.com/claude-code) skill for making [Slidev](https://sli.dev) decks in the style of the
**HLC Lab (Sapienza University of Rome)** PowerPoint template, with click-driven animated Vue figures and results charts.

It has two parts:
- **Theme:** cover, navy footer, fonts, logos and colours, matched 1:1 to the HLC template. `scripts/new-deck.sh` copies it into a deck.
- **Figure style:** conventions for click-driven figures, colours, results charts and summary cards, with example
  components in `examples/`.

The skill covers layout and style only. For Slidev syntax, pair it with a general `slidev` skill.

## Example

[DanieleSavino/Thesis-Slides](https://github.com/DanieleSavino/Thesis-Slides) is a full bachelor thesis defence deck
built with this skill. It has the cover and closing slides, animated algorithm figures, and interactive results charts.

Click-driven construction figure: each click adds one step to both trees, side by side.

![Binomial vs Bine tree construction](docs/tree-build.gif)

Mechanism figure: panels revealed per click, with a looping animation of the running algorithm.

![Multi-root pipelined Bine tree](docs/allreduce-tree.gif)

Results chart: clicks step through the message sizes. It has a shared log y-axis, direct line labels, hollow markers where LL won, and one speedup chip per panel.

![Allreduce results chart](docs/results-chart.gif)

## Install

```bash
git clone https://github.com/DanieleSavino/hlc-slidev.git ~/.claude/skills/hlc-slides
```

Claude Code then loads it when you ask for an HLC-style deck, or you can invoke it with `/hlc-slides`.

## Requirements

- Node.js and Slidev (`npm i -D @slidev/cli @slidev/theme-default`) in the deck directory.
- `chromium` on `PATH` for `scripts/shot.sh`, which takes headless screenshots to check layouts.

## Layout

```
SKILL.md                 instructions Claude reads
assets/style.css         theme CSS (copied into the deck root)
assets/global-bottom.vue footer
assets/cover.md          starter deck: cover + one content slide
assets/public/           logos, cover stripes, URW Gothic fonts
docs/*.gif               README animations, recorded from the example deck
examples/*.vue           reference figures; ArResults.vue runs on toy data and only shows the chart layout
scripts/new-deck.sh      install the theme into a deck
scripts/shot.sh          screenshot slides of a running dev server
```

## License

The code and docs are under the MIT license (see `LICENSE`). The URW Gothic fonts are under GNU AGPL v3 with the
URW++ PS/PDF font exception (see `assets/public/fonts/README.md`). The logos belong to HLC Lab and Sapienza
University of Rome.
