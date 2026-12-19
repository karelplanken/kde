<a href="../README.md">Back to README</a>

# `code --wait` doesn't wait on WSL for files outside the workspace

Found 2026-11-24 (WSL2 + VS Code with the WSL remote, in the integrated
terminal).

## Symptom

`code --wait <file>` returns after about 1 second, instead of waiting
until the tab is closed. It also opens a **new window**, and the file
looks empty. This happens when the file is **outside the open
workspace**, e.g. `/tmp/123.md`. `--reuse-window` doesn't help.

Inside the workspace it works: `code --wait ./notes.md` opens a tab in
the current window and waits.

The terminal itself is fine. `which -a code` lists the WSL remote-cli
`code` first, and `$VSCODE_IPC_HOOK_CLI` points to a socket.

## Why it matters

Tools that write a temp file and wait for the editor read the file back
as soon as `code` returns. If you choose "Submit" afterwards, they
submit the unchanged or empty text. Affected tools include:

- `gh pr create --editor` and `gh pr edit`;
- git commit messages, if `core.editor` is set to `code --wait`.

## What to do

- Use a terminal editor: `gh config set editor nano`, and
  `git config --global core.editor nano`.
- Or avoid the editor: `gh pr create --body-file body.md`.
- A workaround with `TMPDIR="$PWD/.tmp" gh ...` would put the temp file
  inside the workspace. It isn't worth the hassle.

## nano in the VS Code integrated terminal

`Ctrl+K` (cut) starts a VS Code chord instead ("waiting for second
key"). Fixes:

- Add `"terminal.integrated.allowChords": false` to your user
  `settings.json`. It only applies while the terminal has focus, so
  editor chords like `Ctrl+K V` (Markdown preview) keep working.
- Or use nano's other keys: **F9** cut, **F10** paste, **Alt+T** cut
  to end of file.
