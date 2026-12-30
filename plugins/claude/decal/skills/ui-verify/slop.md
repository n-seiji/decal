# Signs of a generated look

Extracted from [unslop](https://github.com/heydamir/unslop) by Damir Sokolovsky ([@heydamir](https://x.com/heydamir)), [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). Shortened, and changed where [ui-rules.md](ui-rules.md) already decides. Keep this credit in copies.

Each line pairs the sign with its fix.

## Color and surfaces

- A gradient between two hues, gradient text, a glow, a colored shadow, a blurred blob → one neutral surface. Depth comes from surface steps and hairlines (text color at 6 to 10% opacity).
- Five near-identical tints for text → three roles from one neutral ramp: primary, secondary, muted.
- Everything highlighted → one accent, on the primary action, the selection, or the one number that matters. Text on it reaches 4.5:1.
- Purple because nobody chose → the brand color, or neutral.

## Spacing and shape

- One-off values (`mt-[13px]`) → multiples of 4. A 2px nudge inside a small control is fine.
- Rows of one list with different heights, cards of one row with different padding → one value each.
- Gaps inside a group as large as the gaps around it → 2 to 8 between rows, 12 to 24 between groups, 32 to 64 between sections.
- Navigation as loose as content → rows 32 to 36 tall, 2 to 4 apart. Cards pad 20 to 24, page edges 24 to 32.
- Everything a pill → radius 8 to 10 for controls, 12 to 16 for cards. An inner radius is the outer one minus the padding, never below 4.
- Equal cards side by side with the same kind of content → vary the widths. One main chart, the rest compact.

## Type and numbers

- Headings at 800 or 900 → hierarchy from size and color, in a few sizes and two or three weights.
- Tight tracking on small text, or italic for emphasis → 0, and weight or color.
- `$48,210` next to `$124,860.40` → one format, with `tabular-nums`.

## Icons

- Emoji as icons or in labels → one line-icon set, one size (16 or 18), one stroke (1.5), in the text's color.
- Icons off the column → the same icon box width and the same gap in every row.
- An icon on every card title → none.

## Copy

- A greeting as the title (「おかえりなさい 👋」) → the page name or the period.
- Exclamation marks and hype (supercharge, seamless, 「革新的」, 「かんたん3ステップ」) → what the thing does, in words that would not fit another product.
- `+12%` → what it compares to: 「先月比 +12%」.
- `Trusted by 10,000+ teams` with no source → ask whether it is true, otherwise remove it. Invent no features, claims, or data.
- `[X]` or `123,456` as sample data → plausible values.

## Charts

- Rainbow bars, or every series in a shade of the accent → the accent on the one series that matters, neutral steps for the rest.
- A sparkline or mini bar in every stat card → the number, its label, and its change.
- The wrong form → a line for a trend, bars for a comparison, one stacked bar or a list for a share.

## Motion

- `animate-pulse` on something that is not live, shimmer, parallax, floating → static.
- `transition-all`, `hover:scale` on cards, bouncy springs → named properties (color, opacity, transform), one ease-out curve, 120 to 180ms for feedback and 160 to 220ms for menus.
- Everything flying in on load → nothing, or one short fade.

## Japanese screens

These win over the lines above.

- A Latin font alone (Inter, Geist) → a family drawn for Japanese, such as Noto Sans JP or Zen Kaku Gothic New, with `lang="ja"` on the root. Check that the web font actually loads.
- A 500 heading barely differs from 400 body text in Japanese → headings at 600 to 700, at most three weights.
- Body line height 1.5 to 1.7. Letter spacing 0, and down to -0.02em only on large headings. No italic.
- `line-break: strict`, so small kana and closing punctuation do not start a line. `text-wrap: balance` on short headings.
- Full-width punctuation (、。「」), not mixed with Latin punctuation. A full sentence keeps its 。, and labels, buttons, and titles have none.

## Last check

Swap the product name for another product's. If the screen still fits, the copy and the content say too little about this one. Fix those, and add no decoration to make up for it.
