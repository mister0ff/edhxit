# EdhXit 🔴⚫

Painel flutuante de **zuera** — preto com outline vermelho, glint e visual moderno.
Os toggles são **só visual**: nada aqui mexe em jogo nenhum, é só pra zoar os amigos. 😎

## Arquivos

| Arquivo | O que é |
|---|---|
| `index.html` | O painel: tela inicial **Coloca a Key** (6 dígitos) → botão flutuante **EX** arrastável → menu pequeno EdhXit (AIM / ESP / MISC) |
| `gerar-key.html` | Gerador de keys: gera 1/5/10 keys, copia, baixa `.txt`, histórico e testar key |
| `EdhXit.apk` | O painel em APK (Android 8+), tela toda |
| `app/` + `build.sh` | Fonte do APK (WebView) e script de build |

## Como usar

1. Abre o **`gerar-key.html`** e gera uma key: `_ _ _ _ _ _` (6 dígitos).
2. Manda a key pra quem tu quiser deixar entrar — **não manda o gerador**, senão a pessoa gera key sozinha.
3. A pessoa abre o `index.html` ou o APK, digita a key e entra. Key errada não entra.
4. Dentro, toca no botão flutuante **EX** pra abrir/fechar o painel. Dá pra arrastar o botão e o painel.

## Sistema de key

A key tem 6 dígitos e o último é um dígito verificador calculado dos 5 primeiros —
por isso só key gerada no `gerar-key.html` (ou calculada do mesmo jeito) entra.
É um sistema simples de zuera, não é segurança de verdade: quem ler o código entende a conta.

## Build do APK

```bash
./build.sh
```

Sem Gradle: aapt2 + javac + d8 + zipalign + apksigner, usando a toolchain
(JDK 17 + build-tools 34) da pasta vizinha `../starcat-client/toolchain`.
O build copia o `index.html` da raiz pra dentro do APK, então edita só ele.

⚠️ `edhxit-release.keystore` + `keystore-pass.txt` são a assinatura do app —
não apaga, não compartilha e não sobe pro GitHub (já estão no `.gitignore`).
Sem eles, uma versão nova não instala por cima da antiga.
