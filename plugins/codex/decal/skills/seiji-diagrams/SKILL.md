---
name: seiji-diagrams
description: Use when drawing or updating a diagram for seiji (「図解して」「フロー図」「構成図」「ビフォーアフター」), in an artifact, a PR description, or an issue.
---

# Diagrams for seiji

Start from [template.html](template.html): it holds the palette, the lane, the branching flow, and the data box. Copy the parts you need and replace the content. Do not pick new colors.

The style comes from two diagrams seiji accepted. The versions before them were rejected as "too many colors, I can't read anything" and then, once stripped to gray and one-line labels, "too plain now". Aim between the two: plenty of white, color only where it means something, and enough text in each box to follow the flow without asking.

## Page order

1. Summary: what this is, or what changed and **why**, in a few bullets.
2. The whole flow in one figure.
3. Details per step, only if the figure cannot carry them.
4. Legend, for every color and line style that appears.

## Color

A color answers one question per figure. Pick which one, and color only that:

| Question | Color goes on | Values |
|---|---|---|
| Who does this step? | the box | automatic = green, reviewer = amber, by hand = red, newly added = blue |
| Which way did it go? | the arrow | settled = green, try the next step = blue, stopped or needs a person = orange, plain = gray |

- Everything else is white or gray. Use at most four meanings; if you need a fifth, split the figure.
- Purple is reserved for "changed this time". Old text is struck through in gray, new text is bold purple, and new or undecided boxes get a dashed border. Drop these marks when the diagram describes the current state rather than a change.
- Never rely on color alone: the box also says "automatic", the arrow also says "not found".
- When asked to color the arrows, leave the boxes neutral, and the reverse. Ask which only if the request does not say.
- Keep the light background, so a screenshot in a PR reads the same everywhere.

## Shapes and arrows

- Every step is connected by an arrow, and every branch arrow carries its condition.
- Number the steps and use the same numbers in the text.
- Order follows what happens first: the request and the API above, the screen that uses the result below. Lanes read left to right, decisions top to bottom.
- Draw data so it cannot be mistaken for a status: JSON goes in a monospace box with its braces and field names; a status is a rounded pill.
- Before and after sit side by side with the same layout, so only the difference moves.
- Name the screen or the operation first; IDs and function names go in the small text. Add a concrete example where a box is abstract.
- No tables with long cells. Use a list per item instead.

## Done when

- You opened the rendered page and looked at it at the width it will be read: no overlapping text, clipped labels, or arrows ending in empty space.
- Someone who has not seen the conversation can say what happens, in what order, and what changed.
- The figure matches the current code, not the plan it was drawn from.
- For a PR, the image is in the description and is replaced whenever the flow changes. Upload it as an attachment; do not commit it.

When seiji corrects a diagram, fix the point that was raised and keep the rest. If the correction would apply to the next diagram too, update this skill.
