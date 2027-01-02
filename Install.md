# O'rnatish

Oldindan faqat Git kerak. Neovim, LazyVim va qolgan hammasini skript o'zi o'rnatadi.

## Linux, macOS, WSL

```bash
git clone https://github.com/ziynatillohmuhammadjonov/nvim.git ~/Projects/nvim
cd ~/Projects/nvim
./install.sh
```

Skript tartib bilan:

1. Yo'q dasturlarni o'rnatadi: Neovim, Node, Python, ripgrep, fd, fzf, lazygit, tmux, gcc, Nerd Font, Linux'da kitty. Arch'da `pacman`, macOS'da `brew`, Ubuntu/Debian'da `apt` ishlatiladi (`sudo` parol so'raydi). Ubuntu/Debian'da Neovim va lazygit rasmiy relizdan `~/.local` ga olinadi, chunki apt'dagisi eski.
2. Configlarni symlink qiladi. Oldingilari o'chirilmaydi, `.bak-<sana>` nomi bilan yonida qoladi.
3. LazyVim, pluginlar, LSP serverlar, linterlar, parserlar va tmux pluginlarini yuklaydi (bir necha daqiqa).

Xato bo'lsa nomini aytadi, qayta yurgizish xavfsiz. Faqat symlink kerak bo'lsa: `./install.sh --link`.
Qaytarish: symlinkni o'chirib, `.bak-...` papkani asl nomiga qaytaring.

macOS'da oldin [Homebrew](https://brew.sh) kerak. Boshqa distributivda dasturlarni qo'lda o'rnating (Neovim 0.11.2+), so'ng skriptni yurgizing.

## Windows

PowerShell'da:

```powershell
winget install --id Git.Git -e   # Git bo'lmasa; keyin yangi oyna oching
git clone https://github.com/ziynatillohmuhammadjonov/nvim.git
cd nvim
powershell -ExecutionPolicy Bypass -File install.ps1
```

Skript Neovim, Node, Python, ripgrep, fd, fzf, lazygit, gcc, Alacritty va Nerd Font'dan yo'qlarini o'rnatadi, `lazyvim/` ni `%LOCALAPPDATA%\nvim` ga, `alacritty/` ni `%APPDATA%\alacritty` ga ulaydi, so'ng plugin va LSP serverlarni o'rnatadi. O'rnatishda Windows ruxsat so'rashi mumkin.

- Admin huquqi skriptning o'ziga kerak emas. Ulangandan keyin repo papkasini ko'chirmang, ko'chirsangiz skriptni qayta yurgizing.
- Oldingi configlar `.bak-<sana>` nomi bilan yonida qoladi. Faqat ulash: oxiriga `-Link` qo'shing.
- Asosiy terminal: Alacritty. Windows Terminal ham xuddi shu rang va shriftni oladi (oynasini qayta oching). Uning sozlamalarida o'zingiz tanlagan rang yoki shrift bo'lsa, o'shanisi ustun turadi.
- tmux, kitty va ghostty Windows'da ishlamaydi. tmux kerak bo'lsa, WSL ichida `./install.sh` ni yurgizing.

## Tayyor

`nvim` ni oching. Nimalar o'rnatilgani: [Readme.md](Readme.md#ozi-ornatiladigan-paketlar), holati: `:Mason`.
Tmux: [Tmux.md](Tmux.md).

Skript `--link` / `-Link` bilan yurgizilgan bo'lsa, birinchi ochishda plugin va paketlar o'zi o'rnatiladi. "Package is already installing" xabari chiqsa, Enter bosing, tugashini kuting va nvim'ni qayta oching.
