# 🖥️ Como ter DESKTOP COMPLETO + Navegador no GitHub Codespace

> **SIM, dá pra ter desktop por lá!** Você acessa um XFCE4 completo (igual Linux) direto pelo seu navegador, via porta do Codespace. Sem instalar nada no seu PC.

---

## ✅ OPÇÃO NOVA — Desktop Completo XFCE4 (Recomendado para você)

Você vê a área de trabalho inteira, com menu iniciar, arquivos, terminal, e já com Chromium/Firefox aberto.

### Passo 1 — Instalar (uma vez só):
```bash
bash scripts/instalar-desktop.sh
```
Demora 3-4 min na primeira vez (baixa o XFCE4).

### Passo 2 — Abrir o desktop:
```bash
bash scripts/abrir-desktop.sh
```
Ou já em Full HD:
```bash
bash scripts/abrir-desktop.sh 1920x1080
```

Vai aparecer:
```
🖥️ CLIQUE PARA ACESSAR SEU DESKTOP:
https://SEU-CODESPACE-6080.app.github.dev/vnc.html?autoconnect=1&resize=remote
```
**Clique e pronto — seu desktop Linux está no navegador!** 

Se não ficar clicável: vá em **PORTS** (embaixo no VS Code) > ache porta `6080` > clique no 🌐.

Dentro do desktop:
- Menu XFCE no canto superior esquerdo
- Terminal, Gerenciador de Arquivos (Thunar), navegador já aberto
- Pode abrir VS Code, instalar apps com `sudo apt install`

Para parar: `pkill -f Xvfb; pkill -f x11vnc`

---

# 🌐 Como ter Navegador (Firefox / Chromium) no GitHub Codespace (modo leve)

Você pediu acesso remoto ao navegador no Codespace — aqui está o jeito mais simples que funciona 100%.

---

## ✅ OPÇÃO 1 — Recomendada: noVNC (vê o navegador de verdade)

Você vai ver o Firefox/Chromium como se fosse seu desktop, direto no browser. Funciona em qualquer Codespace.

### Passo 1 — Cole UM comando no terminal do Codespace:

```bash
bash scripts/instalar-navegador.sh
```

Isso instala tudo (leva 1-2 min na primeira vez). Ele tenta instalar Chromium e Firefox-ESR automaticamente.

### Passo 2 — Abrir o navegador:

**Para Chromium:**
```bash
bash scripts/abrir-navegador.sh chromium
```

**Para Firefox:**
```bash
bash scripts/abrir-navegador.sh firefox
```

Pronto! O terminal vai mostrar uma URL assim:
```
https://SEU-CODESPACE-6080.app.github.dev/vnc.html?autoconnect=1&resize=remote
```
**Clique nela.** Se não aparecer clicável:

1. Vá na aba `PORTS` (embaixo no VS Code do Codespace)
2. Ache a porta `6080`
3. Clique no ícone 🌐 `Open in Browser`
4. Adicione no final da URL: `/vnc.html?autoconnect=1&resize=remote`

Você verá o desktop com o navegador aberto. Pode navegar, digitar, tudo.

### Dicas:
- Resolução padrão 1280x800 — dá pra trocar no script `abrir-navegador.sh`
- Para parar: `pkill -f Xvfb; pkill -f x11vnc; pkill -f websockify`
- Porta 6080 = noVNC, porta 5900 = VNC, porta 9222 = debug Chromium

---

## ⚡ OPÇÃO 2 — Leve: só Chromium headless com Remote Debugging

Se você só precisa automatizar ou ver via `chrome://inspect`:

```bash
bash scripts/abrir-chromium-debug.sh
```

Depois:
1. Encaminhe a porta `9222` na aba PORTS
2. Acesse `https://SEU-CODESPACE-9222.app.github.dev/json` para ver abas
3. Ou no seu Chrome local abra `chrome://inspect` e adicione o endereço

---

## 🐳 OPÇÃO 3 — Docker (se seu Codespace permite Docker)

```bash
docker run -d -p 6080:6080 -p 5900:5900 --shm-size=2g kasmweb/chromium:1.15.0
# ou firefox:
docker run -d -p 6080:6080 kasmweb/firefox:1.15.0
```
Depois acesse porta 6080 como na Opção 1.

---

## ❓ Problemas comuns

**1. `chromium-browser: command not found`**
> Rode `sudo apt update && sudo apt install -y chromium-browser` manualmente. Ou o script já tenta `google-chrome-stable`.

**2. `snap firefox não funciona no Codespace`**
> Por isso usamos `firefox-esr` (sem snap). O script já faz isso.

**3. Tela preta no noVNC**
> Espere 3s e clique em `Connect`. Se persistir, rode `cat /tmp/x11vnc.log`

**4. Quero áudio?**
> noVNC no Codespace não tem áudio por padrão. Use extensão do navegador ou `pulseaudio` se precisar.

**5. Quero deixar sempre instalado (não reinstalar toda vez)**
> Adicione no `.devcontainer/devcontainer.json`:
```json
{
  "postCreateCommand": "bash scripts/instalar-navegador.sh"
}
```
Ou copie o `devcontainer-example.json` deste repo.

---

## 🔒 Remoto: posso acessar de fora?

Sim — se fizer a porta `6080` como **Public** na aba PORTS, qualquer um com a URL acessa (sem senha, pois é `-nopw`). Para produção, adicione senha no `abrir-navegador.sh` trocando `-nopw` por `-passwd SENHA`.

Se quiser acesso **realmente remoto** (fora do GitHub), me diga qual seu Codespace URL e te ajudo a configurar `tailscale` ou `ngrok`.

---

## 📂 Arquivos deste repo

- `scripts/instalar-navegador.sh` — instala tudo
- `scripts/abrir-navegador.sh` — abre com noVNC (recomendado)
- `scripts/abrir-chromium-debug.sh` — modo headless leve
- `.devcontainer/devcontainer.json.example` — pra auto-instalar

Qualquer dúvida me chama aqui que te guio passo a passo!
