# Comandos - Ativar e Voltar ao Navegador no Codespace

Copie e cole cada linha no TERMINAL do Codespace (aba Terminal embaixo no VS Code).

---

## 1. PRIMEIRA VEZ - Ativar Desktop + Chrome (6080)

```bash
git pull origin arena/284e62d8-ok
bash scripts/abrir-desktop.sh
```

Vai aparecer uma URL tipo:
`https://SEU-CODESPACE-6080.app.github.dev/vnc.html?autoconnect=1&resize=remote`
Clique nela. Se não clicar, vá em PORTS > porta 6080 > clique no 🌐.

Se o Chrome não abrir sozinho dentro do desktop, rode:
```bash
DISPLAY=:99 google-chrome --no-sandbox --disable-dev-shm-usage --disable-gpu --start-maximized https://google.com &
```
Se der erro "command not found", tente:
```bash
DISPLAY=:99 google-chrome-stable --no-sandbox --disable-dev-shm-usage --disable-gpu --start-maximized https://google.com &
```

---

## 2. VOLTAR - Se o navegador fechou (mas desktop ainda está aberto)

```bash
DISPLAY=:99 google-chrome --no-sandbox --disable-dev-shm-usage --disable-gpu --start-maximized https://google.com &
```
ou
```bash
DISPLAY=:99 google-chrome-stable --no-sandbox --disable-dev-shm-usage --disable-gpu --start-maximized https://google.com &
```

Depois volte na aba do noVNC e aperte F5:
`https://fluffy-space-train-77v5pv7q7763rwg6-6080.app.github.dev/vnc.html?autoconnect=1&resize=remote`

---

## 3. VOLTAR - Se fechou a aba do noVNC

Só reabrir a URL:
```
https://SEU-CODESPACE-6080.app.github.dev/vnc.html?autoconnect=1&resize=remote
```
Ou: PORTS > 6080 > 🌐 Open in Browser > adicione no final `/vnc.html?autoconnect=1&resize=remote`

---

## 4. VOLTAR - Se o desktop inteiro caiu / Codespace dormiu

O Codespace desliga após 30 min sem uso. Rode novamente:

```bash
bash scripts/abrir-desktop.sh
```

Para navegador leve (sem desktop completo):
```bash
bash scripts/abrir-navegador.sh chromium
```

---

## 5. DIAGNÓSTICO - Se nada abrir

```bash
bash scripts/diagnostico.sh
```

Verifique:
- Porta 6080 deve estar Public e com processo websockify
- Se estiver vazia, rode: sudo apt update && sudo apt install -y novnc websockify && bash scripts/abrir-desktop.sh

---

## 6. ATALHO - Criar comando rápido "reabrir"

```bash
echo 'DISPLAY=:99 google-chrome --no-sandbox --disable-dev-shm-usage --disable-gpu --start-maximized https://google.com &' > ~/reabrir.sh
chmod +x ~/reabrir.sh
```

Depois sempre que fechar é só:
```bash
bash ~/reabrir.sh
```

---

## 7. INSTALAR CHROME (se ainda não tem)

Se ao tentar abrir der "requires the chromium snap" ou "command not found":

```bash
bash scripts/instalar-chrome-fix.sh
```

Ou manual:
```bash
wget -q https://dl.google.com/linux/direct/google-chrome-stable_current_amd64.deb -O /tmp/chrome.deb && sudo apt update && sudo apt install -y /tmp/chrome.deb && google-chrome --version
```

---

Dúvidas? Todos os scripts estão em scripts/ no repo.
