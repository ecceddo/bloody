# bloody

A minimal modal editor (Normal / Insert / Visual / Visual-Block) on batatui.
Single wine-on-black theme. See `AGENTS.md` for the contract and
`docs/KEYMAP.md` for keys.

https://github.com/user-attachments/assets/6ba99135-0fda-430f-96ed-bba2aaf2fac6

## Build and test

```sh
blood check bloody        # package typecheck/ownership (global `blood check` fails on an upstream batatui bug)
blood test                # 215 unit tests
blood build -o ./bloody
./scripts/smoke.sh        # check + test + build + headless frame + PTY smoke
```

## Usage

```sh
./bloody                  # dashboard (MRU max 10 in $XDG_STATE_HOME/blood/mru)
./bloody file.txt         # open a file
./bloody --frame 80 24    # render a headless 80x24 frame and exit
```

Commands: `:e <path>`, `:w`, `:w <path>`, `:wq`, `:wq!`, `:q`, `:q!`, `:qa`, `:qa!`,
`:bd`, `:bd!`, `:bnext`, `:bprev`, `:home` / `:h` (back to the dashboard),
`:cheatsheet` / `:cs` (compact shortcut + cmdline list overlay: `h / <Left>` style, wine current line, `j`/`k`/arrows/wheel move, `Esc` closes).

- Quit guards: `:q` / `:qa` (and `q` on the dashboard) are blocked while unsaved
  changes exist — in the loaded buffer or in the buffer cache — with
  `E: unsaved changes (use :w to save or :q! to discard)`.
  `:q!` / `:qa!` force-quit and discard. `:wq` quits only if the save succeeds.
- Visual: `v` (char), `V` (line), `Ctrl-V` (block, `I` inserts on every selected
  line; `c` deletes the block and inserts on every selected line). Undo (`u`)
  and redo (`Ctrl-R`) restore the pre-edit state exactly,
  including mode and selection anchor — also when pressed inside Visual.
  Undo history is per buffer: it follows buffer and pane switches and stays
  available after `:home` while the buffer is cached. In Insert, each `Enter`
  ends the current undo step, so `u` / `Ctrl-R` remove or restore one typed
  line at a time; an Insert session with no typed text adds none.
- `G` lands at the start of the last line; operators with `G` (`dG`, …) still
  extend to the end of the file.
- Operators with motions and inner text objects: `dw`, `dG`, `cw`, …;
  `diw` / `ciw` / `yiw` delete / change / yank the word (or whitespace run)
  under the cursor; `di<char>` / `ci<char>` / `yi<char>` work inside the
  innermost enclosing pair on the current line (`()`, `[]`, `{}`, `<>`,
  quotes, or any same-character pair).
- Wide graphemes (CJK, emoji) are measured in terminal cells, so cursors,
  selections, search highlights, horizontal scroll and mouse clicks stay
  aligned on lines with double-width characters.
- Syntax highlighting via `pkg/syntax` for supported languages. Markdown
  (`.md` / `.markdown`) has no `pkg/syntax` grammar, so it falls back to
  plain text with minimal heading emphasis: lines whose first non-space
  character is `#` render in accent red bold, all heading levels alike.
- Insert: `Tab` / `Shift-Tab` indent and dedent by four columns; brackets
  and quotes auto-close (type the closing character to skip over it,
  Backspace between an empty pair deletes both).
- Buffers: `H` / `L` for previous / next buffer.
- Internal splits: `Ctrl-W s` (horizontal, stacked) and `Ctrl-W v`
  (vertical, side by side); `:q` (or `Ctrl-W c`) closes the focused
  pane — on the last pane it quits, guarded against unsaved changes like
  `:qa` — `Ctrl-W o` only pane (named buffers in other panes are flushed to
  the buffer cache, never discarded), focus `Ctrl-W h j k l`, resize
  `Ctrl-W +` / `Ctrl-W -`. `:bd` refuses to delete a dirty buffer
  (`:bd!` forces). Panes are independent: each keeps its own buffer, cursor
  and scroll, and `:e` in a pane opens the file only there. Mouse: click a
  pane to focus it and place the cursor, wheel scrolls the pane under the
  pointer (vertically, or horizontally with a horizontal wheel / Shift+wheel),
  dragging a divider resizes the split.
- Fuzzy finder `f` in Normal and on the dashboard (walk respects `.gitignore`
  + `pkg/fuzzy`). Passing a directory (`./bloody .`, `./bloody ../..`) opens
  the finder rooted there instead; Enter on a folder descends into it and
  `..` goes to the parent. `/` in Normal/Visual is in-file regex search instead:
  live incsearch updates all highlights in every pane and previews the next
  match on each typed character; `Enter` commits the pattern, `Esc` cancels
  and restores the cursor, pattern and highlight, `n`/`N` repeat and wrap.
  Regexes come from `pkg/regex`; matching is smartcase: a lowercase pattern
  matches any case, a pattern with uppercase letters matches exactly. An
  invalid pattern reports `E: invalid pattern: ...`; `:nohlsearch` / `:noh`
  turns the highlight off while keeping the pattern for `n`/`N`. `Esc` in
  Normal/Visual also turns the highlight off. In Insert `/` is a plain
  character. Block cursor is not painted on match cells.
- Dashboard: wordmark + wine ascii art, menu (Find File / New File / Quit)
  plus recent files (max 10) — `j`/`k` move through both, Enter activates,
  `n` new file, `f` finder, `q` quit (guarded).
  If cached buffers have unsaved changes, a persistent line shows their names:
  `E: unsaved: <names> (reopen with :e <name>, then save with :w)`.
- `:home` unloads the editor back to the dashboard but keeps buffers open in
  the in-memory cache (unsaved edits included); an unsaved unnamed buffer
  blocks `:home` instead, since it has no name to come back to.
- Multi-cursor: in Normal, `Ctrl-N` adds a cursor on the next line below and
  `Ctrl-P` adds one on the line above (same column, clamped to UTF-8
  boundaries); `Ctrl-X` clears extra cursors (`Esc` also clears them in
  Normal/Visual). Motions, search `n`/`N`, operators with motions (`dw`,
  `dG`, …), line operators (`dd`/`yy`/`cc`), inner text objects
  (`diw`/`ciw`/`yiw`, `di<char>`/`ci<char>`/`yi<char>`), `x`, `p`/`P`, and
  Insert variants (`i`/`a`/`A`/`I`/`o`/`O`) all apply at every cursor. The
  register receives the selections from top to bottom, joined by newlines;
  overlapping ranges merge and cursors stay unique. Editing primitives keep
  every cursor at the right position even with several cursors on one line.
  Visual-Block `I` still creates one cursor per selected line. No fake cursors
  are drawn on secondary rows in Insert (Neovim block-insert style) — the
  typed text appearing on every line is the feedback.

## Theme

One wine palette lives in `src/theme.blood` (no magic colors elsewhere):

- `wine` #802e42 — primary wine (same RGB as the dashboard ascii art):
  status line band, current-line highlight, borders, dirty marker, warnings.
- `wine_bright` #93304a — selection, active tab, active picker/dashboard row.
- Plum #2a1626 — inactive tabs only.
- `search_hl` amber #ffe6a3 on black bold — search matches, distinct from
  selection and the current line.
- Red #ff4258 — errors and the Normal badge; diagnostic errors on the wine
  status bar use the rose `diag_error` for contrast.
- Every message starting with `E:` renders in bold red accent everywhere;
  other messages keep their normal style.

## LSP

Config in `$XDG_CONFIG_HOME/bloody/lsp.conf` (default `~/.config/bloody/lsp.conf`),
one line per extension: `<ext>=<program> [args...]` (`*=` for all).

```
blood=blood lsp
md=marksman server
```

The client sends `initialize` + `didOpen` on open, sends full-text
`didChange` whenever the buffer text changes, pumps server messages in the
UI loop (diagnostics counter in the status line, `null` replies to
server→client requests), and `gd` in Normal jumps to the definition when
the server offers it. Diagnostic ranges are underlined in the buffer
(red for errors, amber for warnings) and the diagnostic under the cursor
shows its message in the message line (exact range first, otherwise the
first error on the cursor line; cursor motions and clicks clear transient
messages such as yank confirmations). Positions are converted between
editor byte columns and LSP UTF-16 units. Without config: `LSP: off`.
Sync is full-text only (no incremental edits, no `didSave`/`didClose`);
`rootUri` is the file's parent directory.

## Clipboard

Yank writes the internal register first, then tries OSC 52 and falls back to
system processes (`pbcopy`, `wl-copy`, `xclip`/`xsel`); the status line shows
the backend, or `yank: internal (no system clipboard)` when none worked.
`p` / `P` query OSC 52, then fall back to system processes and finally to the
internal register; system text replaces the register as charwise and keeps
linewise/block flags only when it matches the yanked text. Terminal paste in
Insert uses bracketed paste at every cursor.

## Layout

`src/main.blood` entry/loop/integration, `buffer.blood` + `editor.blood`
editing, `view.blood` rendering, `layout.blood` splits, `finder.blood` fuzzy,
`clipboard.blood` OSC52 + fallback, `highlight.blood` syntax,
`lsp_client.blood` + `lsp_session.blood` LSP, `statusline.blood`,
`dashboard.blood`, `theme.blood`, `keymap.blood`.
Details and gaps in `ISSUES.md`, spikes in `docs/SPIKES.md`.

## Status

Bloody is experimental and still a work in progress: some core features are
not implemented yet and there are likely more bugs than the ones listed here.

Known limitations:

- Count prefixes are not implemented yet (`2j`, `3k`, `10w`, …): digits in
  Normal/Visual are currently ignored (`0` still goes to the start of the
  line), so with relative line numbers you cannot yet jump straight to the
  line shown with `2j` / `2k`. This is expected to be fixed in the coming
  days, but treat it as a known gap for now.
