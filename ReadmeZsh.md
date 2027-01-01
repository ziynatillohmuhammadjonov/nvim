Bash ishlatsangiz quyidagi alias'larni `~/.zshrc` o'rniga `~/.bashrc` ga yozing. Papka nomi kompyuteringizdagiga mos bo'lsin (`~/projects` yoki `~/Projects`).

.zshrc fayliga mana buni qo'shib qo'ysangiz:
Bash

alias p='cd ~/projects'

Terminalni ochganda shunchaki p harfini yozib enter bossangiz, darhol loyihalar papkasiga o'tasiz.


# nvim ~/.zshrc Fayl oxiriga qo'shing:
cd ~/projects


"Z" plagini (Yana ham aqlliroq usul)

Oh My Zsh-da z degan plagin bor. U siz ko'p kiradigan papkalarni eslab qoladi.

    .zshrc ichidagi plugins=(git ...) qatoriga z ni qo'shing: plugins=(git z).

    Terminalda shunchaki z pro deb yozsangiz, u o'zi qidirib topib ~/projects papkasiga "sakrab" o'tadi.
