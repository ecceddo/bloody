# bloody — keymap contract (v0.1)

Everything declared here is implemented and tested (in `src/keymap_tests.blood`
and/or `src/editor_tests.blood` / `src/main.blood` tests). The key registry
lives in `src/keymap.blood`; editor dispatch lives in `src/editor.blood`.
Out of scope = not implemented, not documented.

## Normal

| Key | Command |
|---|---|
| `h` `j` `k` `l` / arrows | left / down / up / right |
| `w` `b` `e` | next word / previous word / word end |
| `gg` | first line |
| `gd` | goto definition (LSP, primary cursor; only when the server offers it) |
| `G` | start of last line (column 0) |
| `0` `$` | line start / line end |
| `i` `a` `A` `I` `o` `O` | enter Insert (variants) |
| `x` | delete char under cursor |
| `dd` `yy` `cc` | delete / yank / change line |
| `d` `y` `c` + motion | operator on motion (`dG`/`yG`/`cG` extend to end of file) |
| `diw` `ciw` `yiw` | delete / change / yank the word (or whitespace run) under the cursor |
| `di<char>` `ci<char>` `yi<char>` | delete / change / yank inside the innermost enclosing delimiter pair on the current line; any delimiter character works (`()`, `[]`, `{}`, `<>`, quotes, or any same-character pair) |
| `p` `P` | paste after / before (reads OSC 52, then system-process fallback, then internal register) |
| `u` `Ctrl-R` | undo / redo (full snapshot: text, cursors, register, dirty, mode, anchor; history per buffer, survives pane switches and `:home` while cached; each `Enter` in Insert ends a step, so undo/redo move one typed line at a time) |
| `Ctrl-N` | add a cursor on the next line below (same column, UTF-8 boundary) |
| `Ctrl-P` | add a cursor on the previous line above (same column, UTF-8 boundary) |
| `Ctrl-X` | clear extra cursors (keep the first) |
| `/` | search prompt (overlay); live regex incsearch previews and highlights all matches in every pane (smartcase); `Enter` commits, `Esc` cancels and restores |
| `n` `N` | next / previous regex match (wraps) |
| `v` | Visual |
| `V` | Visual line |
| `Ctrl-V` | Visual-Block |
| `f` | fuzzy finder (overlay) |
| `:` | cmdline (overlay) |
| `H` `L` | previous / next buffer |
| `Ctrl-W s` `Ctrl-W v` | horizontal split (stacked) / vertical split (side by side) |
| `Ctrl-W c` `Ctrl-W o` | close pane (guarded) / only pane |
| `Ctrl-W h j k l` | focus pane |
| `Ctrl-W +` / `Ctrl-W -` | resize pane |
| `Esc` | Normal; clear extra cursors, pending operator and search highlight |

## Insert

| Key | Command |
|---|---|
| `Esc` | back to Normal (extra cursors collapse to the first) |
| printable characters | insert text |
| `Tab` | indent with spaces to the next multiple-of-4 column (at every cursor) |
| `Shift-Tab` | dedent to the previous multiple-of-4 column (at every cursor) |
| `(`, `[`, `{` | auto-close the pair, cursor between (quotes `"`/`'` too, only when the char before the cursor is not a word char) |
| `)`, `]`, `}`, `"`, `'` | skip over the existing closing char instead of inserting a duplicate |
| `Enter` | newline (at every cursor); ends the current undo step |
| `Backspace` | delete backwards (at every cursor); between an empty pair it deletes both characters |
| arrows | move cursors |
| bracketed paste | paste text at the cursor(s) |

## Visual / Visual-Block

| Key | Command |
|---|---|
| `Esc` | back to Normal, cursor restored to the pre-visual position, search highlight off |
| `h j k l` / arrows / motions | extend selection |
| `gg` | extend selection to the first line (Visual-Block keeps its column) |
| `G` | extend selection to the last line (Visual-Block keeps its column; Visual/V-line extend to the end of the last line) |
| `d` `x` `y` `c` | delete / delete / yank / change selection (blockwise rectangle in Visual-Block: `c` deletes the block and inserts on every selected line; block paste with `p`) |
| `u` `Ctrl-R` | undo / redo (restores the selection as it was) |
| `/` | search prompt (selection extends to the match) |
| `n` `N` | next / previous search match |
| `Ctrl-V` | toggle between Visual and Visual-Block |
| `I` (Visual-Block only) | block insert: one cursor per selected line at the left edge; typing applies live on every line. No fake cursors are drawn on secondary rows in Insert (Neovim-style) |

Multi-cursor: `Ctrl-N` adds a cursor below, `Ctrl-P` above and `Ctrl-X` clears
extra cursors (`Esc` also clears them in Normal/Visual). Motions, `n`/`N`,
operators on motions (`d`/`y`/`c`), line operators (`dd`/`yy`/`cc`), inner text
objects (`diw`/`ciw`/`yiw`, `di<char>`/`ci<char>`/`yi<char>`), `x`, `p`/`P`,
Insert typing/backspace/newline and Insert variants (`a`/`A`/`I`/`o`/`O`) apply
at every cursor. The register joins yanked/deleted text from top to bottom with
newlines; overlapping ranges merge. Cursors are always unique — colliding
cursors merge.

## Cmdline (`:`)

| Command | Action |
|---|---|
| `:e <path>` | open file (reopens the cached copy if open before) |
| `:w` | save |
| `:w <path>` | save as path |
| `:wq` / `:wq!` | save, then close pane / quit (`:wq` only if the save succeeds) |
| `:q` | close focused pane (on the last pane: quit) — blocked while unsaved changes exist (loaded or cached), with `E: unsaved changes (use :w to save or :q! to discard)`; unnamed unsaved buffers block pane close unless forced |
| `:qa` | quit the app — same unsaved guard |
| `:q!` / `:qa!` | force close pane / force quit, discard unsaved changes |
| `:home` / `:h` | back to the dashboard: editor unloads, buffers stay open in cache (unsaved unnamed buffer blocks this) |
| `:bd` | delete buffer — blocked while dirty with `E: unsaved changes (use :w to save or :bd! to discard)` |
| `:bd!` | force-delete buffer, discard changes |
| `:bnext` `:bprev` | next / previous buffer |
| `:nohlsearch` / `:noh` | turn search highlight off, keeping the pattern for `n`/`N` |
| `:cheatsheet` / `:cs` | open the cheatsheet overlay (shortcut + cmdline list; aliases compacted on one line, e.g. `h / <Left>`) |
| `Esc` | cancel cmdline |

## Cheatsheet (overlay)

| Key | Command |
|---|---|
| `j` / `k` / `↓` / `↑` | move current line (wine highlight, as in files), list scrolls to follow |
| `Esc` | close, back to editor/dashboard (hint on the bottom border) |

## Dashboard (overlay)

| Key | Command |
|---|---|
| `j` `k` / arrows | move selection (menu, then recent files) |
| `Enter` | activate selected menu item (Find File / New File / Quit) or open the selected recent file |
| `n` | new file (name prompt) |
| `f` | fuzzy finder |
| `q` | quit (blocked while unsaved changes exist) |
| `:` | cmdline (e.g. `:e <path>`, `:home`) |

If cached buffers have unsaved changes, the dashboard shows a persistent line:
`E: unsaved: <names> (reopen with :e <name>, then save with :w)`.

## Name prompt (overlay, new file)

| Key | Command |
|---|---|
| printable characters | append to name |
| `Backspace` | delete last character |
| `Enter` | confirm (starts editing in Insert) |
| `Esc` | cancel, back to dashboard |

## Mouse

| Action | Command |
|---|---|
| click in a pane | focus that pane and place the cursor at the click position |
| mouse wheel over a pane | scroll that pane (3 lines per notch) |
| horizontal wheel / `Shift`+wheel over a pane | scroll that pane horizontally (3 columns per notch) |
| drag a pane divider | resize the split at the divider, like `Ctrl-W +`/`-` on its ratio |
| wheel over cheatsheet | move current line 3 lines down/up |

## Picker (overlay)

| Key | Command |
|---|---|
| printable characters | fuzzy query |
| `Backspace` | edit query |
| `↓` / `Ctrl-N` | next result |
| `↑` | previous result |
| `Enter` | open selected file; descend into selected folder (`..` goes to the parent folder) |
| `Esc` | close picker |
