---
name: ui-verify
description: Use before building or changing UI, and again before reporting it done; when the user asks to check a screen (「動作確認して」「スクショ撮って」「実機で見て」); or when a PR needs screenshots as evidence.
---

# UI verify

1. **Before you build:** read [ui-rules.md](ui-rules.md), and [slop.md](slop.md) for the values and the signs of a generated look. The project's own design system and existing screens win where they differ, then `ui-rules.md`. To redesign a whole screen that already looks generated, use the **unslop** skill by heydamir where it is installed.
2. **Look at it running.** Open the screen in a real browser and operate it. A UI change nobody rendered is unverified; if you could not look, say so.
3. **Judge it yourself** against both files, remove what does not earn its place, and look again.
4. **Report** with screenshots and measured values.

## Choosing the browser

- The user's own Chrome, through the Claude in Chrome extension, when the screen needs their login or they asked to see it there. Read [chrome.md](chrome.md) first.
- Otherwise any browser tool the session has: a built-in browser pane, Playwright, or headless Chrome. This is the normal case in a cloud session and in Codex.
- With none of these, stop and say that the screen is unverified.

Never type the user's credentials. If a login is needed and there is no session, ask the user to log in.

## What to check

- The dev server is serving the branch under test. If you switched a server, a branch, or data to test, put it back and say so.
- Each state the change can reach: normal, loading, empty, error, long text, many rows. Hover, focus, selected, and disabled where they exist.
- A 14-inch laptop (about 1440×900) and a phone (about 390 wide).
- The main flow by keyboard, and no new errors in the console.
- Sibling screens that share the component.

Measure in the page (`getBoundingClientRect`, `getComputedStyle`, `document.activeElement`, the URL) rather than judging pixels by eye. Do not submit forms or do anything irreversible unless it was asked for.

## Report

A list of what you checked, each with OK, FAIL, or not verified and the measured value, then the screenshots. Keep facts apart from opinions about the design. In a PR, attach the images as [chrome.md](chrome.md) describes. Without the extension, save them, give the full paths, and say that they still have to be attached. Do not commit them.
