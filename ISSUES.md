# ISSUES — gap dichiarati

- `blood check` senza argomenti fallisce per un errore upstream nella dipendenza
  batatui (`batatui.main` al pin 148b86ce: `provide { std.sys.Host }` non ammesso
  dentro un package dipendenza). `blood check bloody` passa; anche `blood lint bloody`
  fallisce con lo stesso errore upstream. Non si patcha batatui.
- Spike 2 (tree-sitter `.bstb` Markdown/Blood): FAIL → fallback `pkg/syntax`
  (docs/SPIKES.md). Le funzioni di enfasi heading (`is_markdown_path`,
  `highlight_markdown_line`, `highlight_document_line`) esistono e sono testate, ma
  `highlight_buffer` in `main.blood` chiama ancora `highlight_lines` diretto: in app
  il Markdown resta plain senza enfasi heading. Spike 3 (LSP framing stdio): PASS.
- LSP: initialize/didOpen cablati nel loop (spawn, pump, contatore diagnostics);
  invio di `didChange` non ancora cablato (esiste solo il builder
  `did_change_frame` testato) e goto-definition assente (nessuna
  richiesta/risposta definition nel loop).
- Clipboard: yank scrive OSC52 (sempre anche nel registro interno) e, solo se la
  scrittura OSC52 fallisce, passa ai fallback processo; la lettura della clipboard
  di sistema (`Clipboard.paste` via fallback processo) esiste ma non è chiamata
  dall'editor: `p`/`P` usano solo il registro interno, il paste da terminale usa il
  bracketed paste; nessuna lettura della risposta OSC52 da stdin.
- Visual-Block: yank/delete sono blockwise (rettangolo, registro a blocco con
  paste a blocco); `c` cancella il blocco e inserisce solo all'angolo in alto a
  sinistra, `I` inserisce su ogni riga selezionata.
- Multi-buffer in memoria con dirty conservato; `:bd` chiude il buffer attivo
  (bloccato su dirty salvo `:bd!`), lo rimuove da cache/lista e svuota in unnamed
  le altre finestre sullo stesso buffer; `H`/`L` (e `:bnext`/`:bprev`) ciclano i
  buffer.
- Ricerca `/`: solo substring smartcase (niente regex); evidenziazione persistente
  finché non premi `Esc` in Normal/Visual (non esiste `:nohlsearch`); `n`/`N` la
  riaccendono al salto.
- Split: finestre sullo stesso buffer condividono il testo in tempo reale
  (propagazione a ogni tasto/paste/salvataggio); cursori e scroll (verticale e
  orizzontale) sono per-pannello e indipendenti tra finestre; buffer diversi per
  pannello sono indipendenti.
  Mouse (click = focus + cursore, wheel verticale 64/65 e orizzontale 66/67 o
  Shift+wheel 68/69 = scroll di 3 righe/colonne del pannello sotto il puntatore
  con il cursore tenuto nella finestra, drag sul divisore = resize): attivo solo
  senza overlay; dashboard e picker ignorano il mouse.
- Multi-cursor: `Buffer.add_cursor_below/above` sono implementati e testati, ma in
  v0.1 non hanno un tasto di default (`Ctrl-N`/`Ctrl-X` non mappati); l'unico
  percorso multi-cursore è `I` in Visual-Block.
- Undo/redo: stack globale dell'Editor (azzerato da `:home`), non per-buffer/pannello
  — dopo un cambio buffer o pannello, `u` può ripristinare uno snapshot di un altro
  buffer nel pannello corrente (da spostare in `PaneState`).
- Vista: colonne a grafemi (1 cella/grapheme per cursori, selezioni e ricerca,
  scroll orizzontale presente); i caratteri wide (CJK, 2 celle reali in terminale)
  si disallineano ancora.
