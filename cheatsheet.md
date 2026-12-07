# Cheatsheet                                    q / <Esc> to close · Space = <leader>

Forgot something? Press Space and wait: which-key lists everything under it.

## Code navigation
| Key               | Does                                              |
|-------------------|---------------------------------------------------|
| K                 | hover docs (K again: focus it, q: close it)       |
| gd / gD           | go to definition / declaration                    |
| grr               | references (quickfix)                             |
| Space flr         | references in the picker, with preview            |
| gri / grt         | implementation / type definition                  |
| grn               | rename symbol                                     |
| gra               | code actions (press the shown letter)             |
| gO / Space flsw   | symbols in file / workspace                       |
| Ctrl-o / Ctrl-i   | jump back / forward (after gd, searches, ...)     |

## Completion (insert mode)
| Key               | Does                                              |
|-------------------|---------------------------------------------------|
| Tab / S-Tab       | next / prev item, or next / prev snippet field    |
| Enter             | accept                                            |
| Ctrl-Space        | open the menu                                     |
| Ctrl-e            | close it                                          |
| Ctrl-d / Ctrl-f   | scroll the docs pane                              |
| Ctrl-k            | toggle parameter hints                            |

## Diagnostics & formatting
| Key               | Does                                              |
|-------------------|---------------------------------------------------|
| ]d / [d           | next / prev diagnostic                            |
| Space le          | full message in a float                           |
| Space ld / lwd    | file / workspace diagnostics (Trouble)            |
| Space lf          | format now                                        |
| Space ltf         | toggle format-on-save for this buffer             |

## Moving around a file
| Scope             | Habit                                             |
|-------------------|---------------------------------------------------|
| in a line         | f/t + char, then ; , to repeat · 0 ^ $            |
| nearby            | w b e (words) · { } (paragraphs) · % (bracket)    |
| anywhere visible  | s + 1-2 chars + label            (flash)          |
| a code block      | S + label selects it · dS / yS + label            |
| far away          | /text then n N · * = word under cursor            |
| back again        | Ctrl-o / Ctrl-i · `. = last edit                  |
| remote yank       | yr + flash target + motion (e.g. iw), cursor stays|

Holding j or w? Use s or / instead.

## Files, buffers, windows
| Key               | Does                                              |
|-------------------|---------------------------------------------------|
| Space ff / fg     | find files / live grep                            |
| Space fb / fr     | open buffers / resume last search                 |
| Space e           | file tree                                         |
| S-h / S-l         | prev / next buffer tab                            |
| Alt-H / Alt-L     | move buffer tab left / right                      |
| Tab / S-Tab       | picker: next / prev item  (Ctrl-Space multi-picks)|
| Space bb / bd     | last buffer / close buffer (keeps the split)      |
| Ctrl-s            | save                                              |
| Space | / -       | split right / below                               |
| Ctrl-hjkl         | move between splits     (Alt-hjkl resizes)       |
| Space wd / we     | close / equalize splits                           |

## Editing
| Key               | Does                                              |
|-------------------|---------------------------------------------------|
| gcc / gc{motion}  | comment line / motion (gc in visual too)          |
| gz{motion}{char}  | surround, e.g. gziw" quotes a word                |
| gzd{c} / gzr{o}{n}| delete / change a surround                        |
| > / < (visual)    | indent, keeping the selection                     |

## Git, terminal, sessions
| Key               | Does                                              |
|-------------------|---------------------------------------------------|
| Ctrl-t            | toggle terminal                                   |
| Space gg          | lazygit                                           |
| ]c / [c           | next / prev hunk                                  |
| Space hp / hs / hr| preview / stage / reset hunk                      |
| nvim (no args)    | restores this dir + branch's session              |
| Space qs / ql     | load session / pick a session                     |
