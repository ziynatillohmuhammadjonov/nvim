# Terminal va nvim sozlamalari

| Papka | Nima | Qayerga ulanadi |
|---|---|---|
| `lazyvim/` | **Asosiy nvim config** (LazyVim) | `~/.config/nvim`, Windows: `%LOCALAPPDATA%\nvim` |
| `tmux/tmux.conf` | tmux | `~/.tmux.conf` |
| `kitty/kitty.conf` | kitty terminal (Linux) | `~/.config/kitty/kitty.conf` |
| `ghostty/config` | ghostty terminal (macOS/Linux) | `~/.config/ghostty/config` |
| `alacritty/alacritty.toml` | alacritty (Windows) | `%APPDATA%\alacritty\alacritty.toml` |
| `windows-terminal/` | Windows Terminal ranglari va shrifti | `%LOCALAPPDATA%\Microsoft\Windows Terminal\Fragments\nvim-config` |
| `init.lua`, `lua/` | Eski custom nvim, arxiv sifatida | ulanmaydi |

O'rnatish: Linux/macOS'da `./install.sh`, Windows'da `powershell -ExecutionPolicy Bypass -File install.ps1` (batafsil: [Install.md](Install.md)).
**Bir nechta kursor, debug va testlar: [Qollanma.md](Qollanma.md).**
Boshqa qo'llanmalar: [Tmux.md](Tmux.md), [Debugger.md](Debugger.md), [ReadmeZsh.md](ReadmeZsh.md).

## Tugmalar

`<leader>` = Space. To'liq ro'yxat: Space bosib kuting yoki `<leader>sk`.

### Kod bo'ylab yurish

| Tugma | Vazifasi |
|---|---|
| `gd` yoki `<leader>gd` | Ta'rifga o'tish |
| `gr` yoki `<leader>gr` | Qayerda ishlatilgan |
| `gi` / `gt` | Implementation / tur ta'rifi |
| `gD` | JS/TS: `.d.ts` emas, asl kodga o'tish |
| `<C-o>` / `<C-i>` | Orqaga / oldinga qaytish |
| `K` / `gl` | Hujjat / xato tafsiloti |
| `<leader>lr` `la` `ld` `lf` | Rename, code action, fayl xatolari, formatlash |

### Tahrirlash

| Tugma | Vazifasi |
|---|---|
| `jk` | Normal rejimga o'tish (insert, visual, terminal) |
| `<C-s>` | Saqlash |
| `<C-/>` | Komment |
| `<A-j>` / `<A-k>` | Qatorni surish |
| `<C-n>`, `<leader>sA` | Bir nechta kursor, barcha o'xshashlar |
| `<C-a>` `<C-e>` `<C-b>` `<C-f>` | Insert: qator boshi, oxiri, chap, o'ng. tmux ichida `<C-a>` ikki marta |
| `<leader>ya` / `<A-f>` | Butun faylni nusxalash / kodni yig'ish |

### Oyna, fayl, git

| Tugma | Vazifasi |
|---|---|
| `<C-h/j/k/l>` | nvim oynalari va tmux panellari orasida yurish |
| `\|` / `\` / `<leader>z` | Vertikal, gorizontal bo'lish, faqat shu oyna |
| `<Tab>` / `<S-Tab>` | Keyingi / oldingi buffer |
| `<leader>bd` / `<leader>bo` | Bufferni / boshqalarini yopish |
| `<leader>e`, `<leader>ff`, `<leader>fg`, `<leader>fr` | Fayllar daraxti, fayl, matn, oxirgi fayllar |
| `<C-\>` | Terminal |
| `<leader>gg` / `<leader>gv` | Lazygit (commit, push, pull) / git diff |
| `<leader>hp` / `<leader>hr` | O'zgarishni ko'rish / qaytarish |
| `<leader>L` | Lazy (plugin menejeri) |

### Eski configdan farqi

| Eski | Yangi | Sabab |
|---|---|---|
| `<leader>w` (saqlash) | `<C-s>` | `<leader>w` oynalar guruhi |
| `<leader>x`, `<C-x>`, `<leader>q` | `<leader>bd`, `<leader>bo` | LazyVim'da bu tugmalar boshqa guruhlarga tegishli |
| `<leader>s` (multi-kursor) | `<C-n>` | `<leader>s` qidiruv guruhi |
| `<leader>t`, `<leader>ts` (terminal) | `<C-\>` | `<leader>t` test guruhi |
| `<leader>gp`, `gl`, `gc` ... (fugitive) | `<leader>gg` | Lazygit hammasini bitta oynada beradi |
| `<leader>b` (breakpoint) | `<leader>db` | `<leader>b` buffer guruhi |

## O'zi o'rnatiladigan paketlar

`./install.sh` (Windows'da `install.ps1`) hammasini o'rnatadi, `:Mason` dan qidirish shart emas.

| Ish turi | Server (`gd`, autocomplete, xatolar) | Linter / formatter |
|---|---|---|
| React, Next, Nest, Expo (JS/TS) | vtsls, tailwindcss, emmet | eslint, prettier |
| Laravel (PHP, Blade) | intelephense, tailwindcss, emmet | blade-formatter |
| HTML, CSS, JSON | html, cssls, jsonls | prettier |
| Prisma | prismals | |
| Docker, Compose | dockerls, compose | hadolint |
| YAML, TOML | yamlls, taplo | prettier (YAML) |
| Bash | bashls | shellcheck, shfmt |
| Python | pyright | ruff |
| Markdown, Lua | marksman, lua_ls | stylua (Lua) |
| Debug | js, php, python adapterlari | |

SQL, GraphQL, Nginx, Makefile, INI, CSV, git fayllari uchun faqat ranglash bor.

**Boshqa til kerak bo'lsa** (Go, Vue, Rust ...): `:LazyExtras` ni oching, `lang.go` kabi qatorda `x` bosing va nvim'ni qayta oching. Tanlov `lazyvim/lazyvim.json` ga yoziladi. Commit qilsangiz, keyingi kompyuterda ham o'rnatiladi.

## Bilib qo'ying

- **PHP'da birinchi `gd`** kechikishi mumkin: intelephense loyihani ochganda `vendor/` ni indekslaydi (o'rtacha loyihada 10 soniyagacha). `composer install` qilinmagan loyihada framework klasslariga o'tib bo'lmaydi.
- **Prettier** faqat loyihada `.prettierrc` (yoki shunga o'xshash config) bo'lsa ishlaydi. Har doim ishlashi uchun `lazyvim/lua/config/options.lua` da `lazyvim_prettier_needs_config = false`.
- **blade-formatter** va **ruff format** ham faqat o'z configi bor loyihada (`.bladeformatterrc.json`, `pyproject.toml`/`ruff.toml`).
- **Pint** kompyuterda `php` bo'lsa ishlaydi, aks holda PHP'ni intelephense formatlaydi.
- LSP holati: `:checkhealth vim.lsp`, serverlar: `:Mason`.
