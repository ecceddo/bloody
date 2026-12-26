# ISSUES — problemi aperti

Solo problemi e gap reali. Il comportamento che funziona sta in
`README.md` e `docs/KEYMAP.md`, non qui.

## Bug

- **Undo/redo globale**: lo stack è dell'Editor, non per-buffer/pannello
  (azzerato da `:home`). Dopo un cambio buffer o pannello, `u` può
  ripristinare uno snapshot di un altro buffer nel pannello corrente.
  Da spostare in `PaneState`.
- **Caratteri wide**: le colonne sono a grafemi (1 cella/grapheme per
  cursori, selezioni e ricerca). I caratteri wide (CJK, 2 celle reali
  in terminale) si disallineano.

## Gap dichiarati

- **LSP**: `initialize`/`didOpen` cablati nel loop (spawn, pump,
  contatore diagnostics), ma l'invio di `didChange` non è cablato
  (esiste solo il builder `did_change_frame`, testato) e
  goto-definition è assente (nessuna richiesta/risposta definition
  nel loop).
- **Clipboard**: `p`/`P` usano solo il registro interno. La lettura
  della clipboard di sistema (`Clipboard.paste` via fallback processo)
  esiste ma non è chiamata dall'editor; nessuna lettura della risposta
  OSC52 da stdin. Il paste da terminale passa dal bracketed paste.
- **Visual-Block `c`**: cancella il blocco e inserisce solo
  all'angolo in alto a sinistra. In Neovim il testo scritto va su
  ogni riga selezionata, come `I` dopo la cancellazione.
- **Markdown heading**: `is_markdown_path`, `highlight_markdown_line`
  e `highlight_document_line` esistono e sono testate, ma
  `highlight_buffer` in `main.blood` chiama ancora `highlight_lines`
  diretto: in app il Markdown resta plain, senza enfasi heading.
- **Ricerca `/`**: solo substring smartcase, niente regex. Non
  esiste `:nohlsearch` (`Esc` spegne l'evidenziazione, `n`/`N` la
  riaccendono).
- **Multi-cursor**: `Buffer.add_cursor_below/above` sono
  implementati e testati, ma in v0.1 non hanno un tasto di default.
  L'unico percorso multi-cursore è `I` in Visual-Block.

## Upstream

- **`blood check` / `blood lint` senza argomenti** falliscono per un
  errore upstream nella dipendenza batatui (`batatui.main` al pin
  148b86ce: `provide { std.sys.Host }` non ammesso dentro un package
  dipendenza). `blood check bloody` passa; `blood lint bloody`
  fallisce con lo stesso errore. Non si patcha batatui.
- **Tree-sitter** (spike 2, `.bstb` Markdown/Blood): FAIL, fallback
  `pkg/syntax` (vedi `docs/SPIKES.md`).
