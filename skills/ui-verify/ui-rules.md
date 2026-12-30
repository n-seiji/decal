# UI rules

Corrections that keep coming back on generated UI. Adapted from a list by [@gwevans6](https://x.com/gwevans6/status/2135441238375489556).

## Text

- Cut every word the user does not need in order to act. Supporting lines under labels are the usual offender.
- Use the customer's words, and one term per concept across all screens. Names from the code never reach the screen.
- A secondary explanation that helps goes in a tooltip. Each fact appears once per page.
- An input has one label, and extra text only for an error.
- Plain, literal copy. No slogans, cute headings, or "X, not Y".
- A button names its action: 「請求書を作成」, not 「送信」.
- No eyebrow labels, zero-padded numbers (01, 02), or all caps. Do not chain words with `·` or `|`; lay them out.

## Less UI

- As simple as common sense allows. Drop counts, timestamps, KPI tiles, and share bars the user cannot act on.
- Few borders, never nested, and never a colored left border as an accent.
- A badge marks an exception the user must notice, not a default state or metadata.
- Color carries meaning. No glows, gradients, pulsing dots, decorative icons, or sparkles. Pick the icon that means the thing.
- Hide a section that does not apply. Show an empty state, with its action, only when the user can add what is missing.

## Layout

- Related things sit close, and groups sit further apart.
- A control sits beside what it changes.
- The main content fits the first view on a 14-inch laptop, and narrow widths work.
- One dominant element per view, so the page is simple without being bland.
- Use the shared page container and its full width before wrapping or truncating. Add no extra max-width to text inside it.
- Align exactly. Sibling controls share a size.
- Nothing shifts: reserve room for loading, hover, and selected states, and never change font weight on selection.

## Behavior

- The whole row is clickable, and it looks clickable before hover.
- Summary first. Long lists end in 「もっと見る」.
- One skeleton that matches the final layout. No chain of skeletons, and no empty state flashing while data loads.
- One filled primary button per view.
- Never open a modal from a modal. Find another way, or propose one.
- Tabs and filters live in the URL, so a view survives a reload and can be shared.

## Consistency

- Reuse the existing components, and apply the change to every sibling page.
- Show a logo rather than a name for brands and integrations where you can.
- Monospace is for literal machine text (code, commands, IDs) and wherever the existing theme already uses it. Menus use the body font.
- Charts use straight lines and square marks, and an isolated point stays visible.

## Process

- When the look or the motion is the point (a redesign, an icon, a color scheme, an animation), show about five structurally different options on a page the user can open, moving if the change moves, and implement only the one they pick. Look at real products for reference first. For a screen family, use the **ui-directions** skill.
- When you remove UI, remove the code and data plumbing that only it used.
