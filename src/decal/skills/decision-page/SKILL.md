---
name: decision-page
description: Use when the user must understand or decide something that spans a design, a diff, or its impact (「わかりやすくまとめて」「説明資料」「HTML で図解」「判断材料がほしい」「この差分どうなの」), or before asking them to choose between options with real consequences.
---

# Decision page

Make one HTML page that lets the user decide without reading the code or the conversation. The measure is how little they must hold in their head, not how much the page covers.

## Start from the question

Write the question the page answers in one sentence, with who decides. Everything on the page either changes the answer or goes into a closed `<details>`. If there are two independent questions, make the smaller one a line in the chat.

When nothing has to be decided (an explanation, a handover), the question is what the reader should be able to say afterwards. Drop the options and the reply line, and keep the rest.

## Gather facts, not impressions

Read the current code and the whole diff against its base. Use **how** for the current behavior, **blast-radius** for what else could break, and **architect** for the shape of a new design. Check what the user already decided, and do not reopen it.

Mark each claim that the decision rests on as confirmed (with how) or not confirmed (with how to find out). Run the cheap check instead of listing it as unknown.

## The page

Copy [template.html](template.html) and keep its order. Delete a section that has nothing to say.

1. **The decision.** The question, your recommendation, the reason in one line, and what happens if they do nothing. Someone who stops here can already answer.
2. **Now and after.** One figure with the same layout on both sides, so only the difference moves. Draw it per **seiji-diagrams**.
3. **Options.** Two to four, including "leave it" when that is real. Give each the same few rows, chosen because the options differ on them. State the weakness of your recommendation too.
4. **What changes.** Group a diff by what it means to a user or an operator, not by file. Say which parts need their eyes and which are mechanical, such as generated or moved code, with the line counts.
5. **Impact.** Who or what is affected, how they would notice, and how to go back.
6. **Not confirmed.** What could still change the answer.

Name a thing by what it does, then its identifier in small text. A figure replaces its paragraph instead of repeating it. Keep a section to five items, one or two lines each, and move the rest into the `<details>`.

## Deliver

Where an artifact tool exists, publish it there, private. Otherwise write one self-contained file outside the repository and open it in the browser. Do not commit it. Leave secrets and personal data out.

In the chat, give the link, the recommendation in one sentence, and the one question, answerable by number. When facts change, update the same page.

## Done when

- You looked at the rendered page at desktop and phone width.
- A fresh agent given only the page can state the question, the recommendation, the strongest reason against it, and how to undo it, and finds no contradiction and no unexplained word. Fix what it reports.
