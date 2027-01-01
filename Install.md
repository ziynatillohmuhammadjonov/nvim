# O'rnatish

## 1. Dasturlar

- **Arch:** `sudo pacman -S neovim git nodejs npm python unzip curl ripgrep fd fzf lazygit tmux kitty wl-clipboard gcc ttf-jetbrains-mono-nerd`
- **macOS:** `brew install neovim git node python ripgrep fd fzf lazygit tmux` va `brew install --cask font-jetbrains-mono-nerd-font`
- **Ubuntu/Debian:** `sudo apt install git nodejs npm python3-venv unzip curl ripgrep fd-find fzf tmux build-essential xclip`. Neovim va lazygit'ni rasmiy relizdan oling, apt'dagisi eski bo'lishi mumkin.

Neovim 0.11.2 yoki yangirog'i kerak. Nerd Font bo'lmasa ikonkalar ko'rinmaydi.

## 2. Configlarni ulash

```bash
git clone https://github.com/ziynatillohmuhammadjonov/nvim.git ~/Projects/nvim
cd ~/Projects/nvim
./install.sh
```

Skript symlink yaratadi, so'ng nvim pluginlari, LSP serverlar, linterlar va parserlarni o'rnatadi (bir necha daqiqa). Xato bo'lsa nomini aytadi, qayta yurgizish xavfsiz. Faqat symlink kerak bo'lsa: `./install.sh --link`.

 Oldingi configlar o'chirilmaydi, `.bak-<sana>` nomi bilan yonida qoladi.
Qaytarish: symlinkni o'chirib, `.bak-...` papkani asl nomiga qaytaring.

Windows'da `lazyvim/` ni `%LOCALAPPDATA%\nvim` ga, `alacritty/alacritty.toml` ni `%APPDATA%\alacritty\` ga nusxalang.

## 3. Tayyor

`nvim` ni oching. Nimalar o'rnatilgani: [Readme.md](Readme.md#ozi-ornatiladigan-paketlar), holati: `:Mason`.
Tmux pluginlari: [Tmux.md](Tmux.md).

`install.sh` ishlatilmasa (Windows), birinchi ochishda plugin va paketlar o'zi o'rnatiladi. "Package is already installing" xabari chiqsa, Enter bosing, tugashini kuting va nvim'ni qayta oching.
