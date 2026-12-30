# Claude in Chrome

Load the tools in one `ToolSearch` call, then call `tabs_context_mcp {createIfEmpty: true}`. If a tab error says "not in the same group", call it again. If the extension is not connected, use another browser and say so.

## Quirks

- Escape sent with the `key` action may not reach the page. Dispatch the `KeyboardEvent` from `javascript_tool` and note it in the report.
- A click right after a reload or HMR can be dropped, and a click by `ref` can do nothing. Check the state, then retry with coordinates.
- A `role=dialog` selector can match an unrelated popover. Narrow it by its label.
- Hidden and `inert` elements cannot be clicked. To check a router transition behind one, call `history.pushState` and dispatch a `PopStateEvent`.
- `file://` pages are blocked. Serve the folder over HTTP and stop the server afterwards.
- `alert` and `confirm` freeze the session. Do not trigger them.
- Take evidence with the `computer` screenshot action and `save_to_disk: true`.

## Attaching screenshots to a PR

1. Open the PR page and find the `input[type=file]` of the **new comment** form, not the one in the body editor.
2. Upload with `file_upload` and wait until "Uploading" disappears.
3. Read the `https://github.com/user-attachments/assets/...` URL from that textarea, then clear the textarea. Do not submit the comment.
4. Put the URL in the PR body with `gh pr edit --body-file`.
