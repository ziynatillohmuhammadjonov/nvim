# Qo'llanma: bir nechta kursor, debug, testlar

`Space` = leader. Tugma esdan chiqsa, `Space` ni bosib kuting: ro'yxat chiqadi.

## 1. Bir nechta kursor

Bir xil so'zni bir nechta joyda birdan o'zgartirish uchun. VS Code'dagi `Ctrl+D` ga o'xshaydi.

| Tugma | Vazifasi |
|---|---|
| `Ctrl+n` | Kursor ostidagi so'zni tanlash, yana bosilsa keyingisini qo'shish |
| `Ctrl+x` | Hozirgisini tashlab, keyingisiga o'tish |
| `Ctrl+p` | Hozirgi tanlovni bekor qilish |
| `Space sA` | Fayldagi barcha o'xshashlarini tanlash |
| `c` / `i` / `a` / `d` | Almashtirish / oldiga yozish / ortiga yozish / o'chirish |
| `Esc` | Insert'dan chiqish, yana bir marta bosilsa multi-kursordan chiqish |

### Mashq

```js
const user = getUser()
console.log(user)
save(user)
```

1. Birinchi `user` ustiga boring, `Ctrl+n` ni uch marta bosing: uchala `user` tanlanadi.
2. `c` bosib `client` deb yozing. Uchala joyda birdan o'zgaradi.
3. `Esc`, `Esc`.

Multi-kursor ichida chiqish uchun `jk` emas, `Esc` ishlating.

### Qachon nima ishlatiladi

- Bitta fayldagi matn, JSX class, massiv elementlari: **multi-kursor**.
- Funksiya yoki o'zgaruvchi nomi: **`Space cr`** (rename). Boshqa fayllarni ham to'g'ri yangilaydi va bir xil nomli begona so'zlarga tegmaydi.
- Butun loyihadagi matn: **`Space sr`** (qidirib almashtirish).

## 2. Debug

Kodni kerakli qatorda to'xtatib, o'sha paytdagi o'zgaruvchilarni ko'rsatadi. `console.log` qo'yib qayta ishga tushirish shart emas. "Nega bu qiymat `undefined`?" kabi savollarda foydali.

| Tugma | Vazifasi |
|---|---|
| `Space db` | Breakpoint qo'yish / olib tashlash |
| `Space dB` | Shartli breakpoint, masalan `id === 5` |
| `F5` | Boshlash / keyingi breakpoint'gacha davom etish |
| `F10` | Keyingi qator (funksiya ichiga kirmaydi) |
| `F11` / `F12` | Funksiya ichiga kirish / undan chiqish |
| `Space de` | Kursor ostidagi qiymatni ko'rish |
| `Space du` | Debug oynasini ochish / yopish |
| `Space dt` | To'xtatish |

### NestJS

1. Terminalda `npm run start:debug`. `Debugger listening on ...9229` chiqishi kerak.
2. Service yoki controller'da kerakli qatorga `Space db`.
3. `F5`, ro'yxatdan **NestJS: Attach (9229)**.
4. Brauzer yoki Postman'dan so'rov yuboring. Kod breakpoint'da to'xtaydi.
5. `F10` bilan yuring, `Space de` bilan qiymatlarni ko'ring, oxirida `Space dt`.

NestJS Docker ichida bo'lsa, 9229-port tashqariga ochilgan va `--inspect=0.0.0.0:9229` bo'lishi kerak.

### Oddiy JS fayl

`F5` va **Launch file**. TypeScript faylni bunday ishga tushirish uchun `tsx` kerak: `npm i -g tsx`.

### Laravel

Konteynerda Xdebug kerak. Sozlash: [Debugger.md](Debugger.md). Keyin:

1. Controller'da `Space db`.
2. `F5`, **Laravel: Xdebug (9003)**.
3. Sahifani yoki API'ni oching.

### Python

Faylda `Space db`, `F5`, ro'yxatdan **file**.

### React / Next.js / Expo

Brauzer va telefonda ishlaydigan kod uchun Chrome DevTools va React Native DevTools qulayroq (Expo'da terminalda `j`).

## 3. Testlar

Testni terminalga chiqmasdan yurgizadi, natijasini test yonida ko'rsatadi.

| Tugma | Vazifasi |
|---|---|
| `Space tr` | Kursor turgan testni yurgizish |
| `Space tt` | Shu fayldagi hamma testlar |
| `Space tl` | Oxirgi testni qaytadan |
| `Space ts` | Testlar ro'yxati (daraxt) |
| `Space to` | Natija va xato matni |
| `Space tw` | Fayl o'zgarganda avtomatik yurgizish |
| `Space td` | Testni debug rejimida yurgizish |
| `Space tS` | To'xtatish |

### Birinchi test

`src/narx.ts`:

```ts
export function chegirma(narx: number, foiz: number) {
  return narx - (narx * foiz) / 100;
}
```

`src/narx.test.ts`:

```ts
import { expect, test } from "vitest";
import { chegirma } from "./narx";

test("10% chegirma", () => {
  expect(chegirma(1000, 10)).toBe(900);
});
```

Kursorni `test(...)` ichiga qo'yib `Space tr` bosing. Yashil belgi: o'tdi. Qizil: `Space to` bilan sababini ko'ring.

- Vitest, Jest va pytest ishlaydi. Ular loyihaning o'zida o'rnatilgan bo'lishi kerak.
- Laravel testlari bu yerga ulanmagan, chunki PHP Docker ichida: `docker compose exec <servis> php artisan test`.
- Ba'zi loyihalarda test bazani tozalaydi. Ishga tushirishdan oldin test bazasi alohida ekaniga ishonch hosil qiling.
