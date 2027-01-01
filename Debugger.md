# Debugger (NestJS / Next.js / Laravel)

Adapterlarni (`js-debug-adapter`, `php-debug-adapter`) Mason o'zi o'rnatadi, qo'lda build qilish kerak emas.

## NestJS

1. `npm run start:debug` (9229-port).
2. Kerakli qatorda `<leader>db` bilan breakpoint qo'ying.
3. `<F5>` bosib **NestJS: Attach (9229)** ni tanlang.

## Laravel (Xdebug)

1. Konteynerda Xdebug yoqilgan bo'lsin: `xdebug.mode=debug`, `xdebug.client_host=host.docker.internal`, port 9003.
2. `<F5>` bosib **Laravel: Xdebug (9003)** ni tanlang va sahifani oching.

Konteynerdagi yo'l `/var/www/html` bo'lmasa, `lazyvim/lua/plugins/dev.lua` dagi `pathMappings` ni o'zgartiring.

## Tugmalar

| Tugma | Vazifasi |
|---|---|
| `<F5>` | Boshlash / davom ettirish |
| `<F10>` `<F11>` `<F12>` | Step over, into, out |
| `<leader>db` / `<leader>dB` | Breakpoint / shartli breakpoint |
| `<leader>du` / `<leader>de` | Debug oynasi / o'zgaruvchi qiymati |
| `<leader>dt` | To'xtatish |
