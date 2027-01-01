#!/usr/bin/env bash
# Configlarni symlink qiladi va nvim paketlarini o'rnatadi (--link: faqat symlink).
# Mavjud fayllar o'chirilmaydi: <nom>.bak-<sana> ga ko'chiriladi.
set -euo pipefail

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

link lazyvim "$config/nvim"
link tmux/tmux.conf "$HOME/.tmux.conf"

# Terminal: faqat o'rnatilganlari
if command -v kitty >/dev/null; then link kitty/kitty.conf "$config/kitty/kitty.conf"; fi
if command -v ghostty >/dev/null; then link ghostty/config "$config/ghostty/config"; fi

# Pluginlar, LSP serverlar, linterlar, parserlar. Qayta yurgizish xavfsiz: borlari o'tkazib yuboriladi.
if [[ "${1:-}" != "--link" ]]; then
  for cmd in nvim git node npm python3 unzip curl gcc; do
    command -v "$cmd" >/dev/null || echo "DIQQAT: '$cmd' topilmadi, ba'zi paketlar o'rnatilmaydi (Install.md)"
  done
  log="$(mktemp)"
  echo "nvim pluginlari va paketlari o'rnatilmoqda, bir necha daqiqa olishi mumkin..."
  nvim --headless "+Lazy! install" +qa >"$log" 2>&1 || true
  if nvim --headless -c "luafile $repo/lazyvim/bootstrap.lua" >>"$log" 2>&1; then
    grep -E '^(Mason|Treesitter): ' "$log"
    rm -f "$log"
  else
    grep -E "^(Mason|Treesitter|O'rnatilmadi)" "$log" || true
    echo "Xato bo'ldi. To'liq log: $log. Tuzatib, ./install.sh ni qayta yurgizing."
  fi
fi

if [[ ! -d "$HOME/.tmux/plugins/tpm" ]]; then
  echo "eslatma: tmux pluginlari uchun TPM kerak, Tmux.md ga qarang"
fi
