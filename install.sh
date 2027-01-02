#!/usr/bin/env bash
# Linux/macOS/WSL uchun (Windows: install.ps1).
# Bitta buyruq: dasturlar (nvim ham) -> configlarni ulash -> LazyVim va uning paketlari.
# --link: faqat ulash.
# Mavjud fayllar o'chirilmaydi: <nom>.bak-<sana> ga ko'chiriladi.
set -euo pipefail

# Git Bash'da ln -s symlink emas, nusxa yaratadi
case "$(uname -s)" in
  MINGW* | MSYS* | CYGWIN*)
    echo "Windows'da: powershell -ExecutionPolicy Bypass -File install.ps1" >&2
    exit 1
    ;;
esac

repo="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
config="${XDG_CONFIG_HOME:-$HOME/.config}"
stamp="$(date +%Y%m%d-%H%M%S)"

link() {
  local src="$repo/$1" dest="$2"
  if [[ "$(readlink -f "$dest" 2>/dev/null)" == "$src" ]]; then
    echo "ok      $dest"
    return
  fi
  mkdir -p "$(dirname "$dest")"
  if [[ -e "$dest" || -L "$dest" ]]; then
    mv "$dest" "$dest.bak-$stamp"
    echo "backup  $dest.bak-$stamp"
  fi
  ln -s "$src" "$dest"
  echo "link    $dest -> $src"
}

has() { command -v "$1" >/dev/null 2>&1; }
is_wsl() { grep -qi microsoft /proc/version 2>/dev/null; }

nvim_ok() {
  has nvim && nvim --headless -u NONE -c 'if has("nvim-0.11.2") | qa! | else | cq | endif' >/dev/null 2>&1
}

font_ok() {
  is_wsl && return 0 # WSL'da shrift Windows tomonida o'rnatiladi
  if [[ "$(uname -s)" == Darwin ]]; then
    ls "$HOME"/Library/Fonts/JetBrainsMonoNerd* /Library/Fonts/JetBrainsMonoNerd* 2>/dev/null | grep -q .
  else
    has fc-list && [[ -n "$(fc-list 'JetBrainsMono Nerd Font' file)" ]]
  fi
}

# "buyruq:paket" juftliklaridan buyrug'i yo'qlarini $missing ga yig'adi
find_missing() {
  missing=()
  local pair
  for pair in "$@"; do
    has "${pair%%:*}" || missing+=("${pair#*:}")
  done
}

as_root() { if [[ $EUID -eq 0 ]]; then "$@"; else sudo "$@"; fi; }

# apt'dagi nvim eski, lazygit esa ko'pincha yo'q: rasmiy relizdan ~/.local ga olinadi
install_releases() {
  local arch tmp version
  case "$(uname -m)" in
    x86_64) arch=x86_64 ;;
    aarch64 | arm64) arch=arm64 ;;
    *) echo "DIQQAT: $(uname -m) uchun tayyor nvim/lazygit yo'q, qo'lda o'rnating"; return ;;
  esac
  tmp="$(mktemp -d)"
  mkdir -p "$HOME/.local/bin" "$HOME/.local/opt"
  if ! nvim_ok; then
    echo "yuklash neovim"
    curl -fsSL "https://github.com/neovim/neovim/releases/latest/download/nvim-linux-$arch.tar.gz" | tar xz -C "$tmp"
    rm -rf "$HOME/.local/opt/nvim"
    mv "$tmp/nvim-linux-$arch" "$HOME/.local/opt/nvim"
    ln -sf "$HOME/.local/opt/nvim/bin/nvim" "$HOME/.local/bin/nvim"
  fi
  if ! has lazygit; then
    echo "yuklash lazygit"
    version="$(curl -fsSLI -o /dev/null -w '%{url_effective}' https://github.com/jesseduffield/lazygit/releases/latest)"
    version="${version##*/v}"
    curl -fsSL "https://github.com/jesseduffield/lazygit/releases/download/v$version/lazygit_${version}_linux_$arch.tar.gz" | tar xz -C "$tmp" lazygit
    mv "$tmp/lazygit" "$HOME/.local/bin/lazygit"
  fi
  if ! font_ok; then
    echo "yuklash JetBrainsMono Nerd Font"
    mkdir -p "$HOME/.local/share/fonts/JetBrainsMonoNerd"
    curl -fsSL https://github.com/ryanoasis/nerd-fonts/releases/latest/download/JetBrainsMono.tar.xz | tar xJ -C "$HOME/.local/share/fonts/JetBrainsMonoNerd"
    fc-cache -f "$HOME/.local/share/fonts"
  fi
  rm -rf "$tmp"
}

# Faqat yo'q dasturlar o'rnatiladi. Hammasi bor bo'lsa sudo so'ralmaydi.
install_programs() {
  if has pacman; then
    find_missing nvim:neovim git:git node:nodejs npm:npm python3:python unzip:unzip curl:curl rg:ripgrep \
      fd:fd fzf:fzf lazygit:lazygit tmux:tmux gcc:gcc wl-copy:wl-clipboard
    if ! is_wsl && ! has kitty; then missing+=(kitty); fi
    font_ok || missing+=(ttf-jetbrains-mono-nerd)
    if ((${#missing[@]})); then
      as_root pacman -S --needed "${missing[@]}" || { echo "pacman xato berdi. 'sudo pacman -Syu' dan keyin qayta yurgizing." >&2; exit 1; }
    fi
  elif has brew; then
    find_missing nvim:neovim git:git node:node python3:python rg:ripgrep fd:fd fzf:fzf lazygit:lazygit tmux:tmux
    if ((${#missing[@]})); then brew install "${missing[@]}"; fi
    font_ok || brew install --cask font-jetbrains-mono-nerd-font
  elif has apt-get; then
    find_missing git:git node:nodejs npm:npm python3:python3 unzip:unzip curl:curl rg:ripgrep fdfind:fd-find \
      fzf:fzf tmux:tmux gcc:build-essential xz:xz-utils fc-list:fontconfig xclip:xclip
    python3 -c 'import ensurepip' 2>/dev/null || missing+=(python3-venv)
    if ! is_wsl && ! has kitty; then missing+=(kitty); fi
    if ((${#missing[@]})); then
      as_root apt-get update
      as_root apt-get install -y "${missing[@]}"
    fi
    install_releases
  else
    echo "DIQQAT: pacman, brew yoki apt topilmadi. Dasturlarni qo'lda o'rnating (Install.md)"
  fi
  hash -r
  nvim_ok || { echo "Neovim 0.11.2+ topilmadi. Uni yangilab, skriptni qayta yurgizing." >&2; exit 1; }
}

if [[ "${1:-}" != "--link" ]]; then
  local_bin_in_path=1
  case ":$PATH:" in *":$HOME/.local/bin:"*) ;; *) local_bin_in_path=0 ;; esac
  export PATH="$HOME/.local/bin:$PATH"
  install_programs
fi

link lazyvim "$config/nvim"
link tmux/tmux.conf "$HOME/.tmux.conf"

# Terminal: faqat o'rnatilganlari
if has kitty; then link kitty/kitty.conf "$config/kitty/kitty.conf"; fi
if has ghostty; then link ghostty/config "$config/ghostty/config"; fi

# Pluginlar, LSP serverlar, linterlar, parserlar. Qayta yurgizish xavfsiz: borlari o'tkazib yuboriladi.
if [[ "${1:-}" != "--link" ]]; then
  for cmd in git node npm python3 unzip curl gcc; do
    has "$cmd" || echo "DIQQAT: '$cmd' topilmadi, ba'zi paketlar o'rnatilmaydi (Install.md)"
  done
  log="$(mktemp)"
  echo "nvim pluginlari va paketlari o'rnatilmoqda, bir necha daqiqa olishi mumkin..."
  # Birinchi o'rnatishda lazy.nvim lock faylning bir qismini yo'qotib, eng yangi versiyalarni oladi.
  # Shuning uchun lock saqlab qo'yiladi va versiyalar o'shanga qaytariladi.
  lock="$repo/lazyvim/lazy-lock.json"
  lock_copy="$(mktemp)"
  cp "$lock" "$lock_copy"
  nvim --headless "+Lazy! install" +qa >"$log" 2>&1 || true
  cat "$lock_copy" >"$lock"
  rm -f "$lock_copy"
  nvim --headless "+Lazy! restore" +qa >>"$log" 2>&1 || true
  if nvim --headless -c "luafile $repo/lazyvim/bootstrap.lua" >>"$log" 2>&1; then
    grep -E '^(Mason|Treesitter): ' "$log"
    rm -f "$log"
  else
    grep -E "^(Mason|Treesitter|O'rnatilmadi)" "$log" || true
    echo "Xato bo'ldi. To'liq log: $log. Tuzatib, ./install.sh ni qayta yurgizing."
  fi
fi

# tmux pluginlari. Alohida vaqtinchalik server ishlatiladi: ochiq turgan tmux sessiyalariga
# tegilmaydi va yangi tmux.conf albatta o'qiladi.
plugins="$HOME/.tmux/plugins"
if [[ "${1:-}" != "--link" && ! -d "$plugins/tmux-sensible" ]] && has tmux; then
  echo "tmux pluginlari o'rnatilmoqda..."
  tmux_tmp="$(mktemp -d)"
  if { [[ -d "$plugins/tpm" ]] || git clone -q --depth 1 https://github.com/tmux-plugins/tpm "$plugins/tpm"; } &&
    env -u TMUX TMUX_TMPDIR="$tmux_tmp" "$plugins/tpm/bin/install_plugins" >/dev/null; then
    echo "tmux pluginlari o'rnatildi"
  else
    echo "DIQQAT: tmux pluginlari o'rnatilmadi, Tmux.md ga qarang"
  fi
  rm -rf "$tmux_tmp"
fi

if [[ "${local_bin_in_path:-1}" == 0 && -x "$HOME/.local/bin/nvim" ]]; then
  echo "eslatma: ~/.local/bin PATH'da yo'q. ~/.bashrc yoki ~/.zshrc ga qo'shing: export PATH=\"\$HOME/.local/bin:\$PATH\""
fi
