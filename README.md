# EdhXit

Painel flutuante de **zuera** — preto com outline vermelho, glint, ícones SVG
(sem emoji) e visual moderno. Os toggles são **só visual**: nada aqui mexe em
jogo nenhum, é só pra zoar os amigos.

## Arquivos

| Arquivo | O que é |
|---|---|
| `index.html` | O painel: tela **Coloca a Key** (6 dígitos, colar preenche tudo), home com tempo de key, permissão de sobrepor, Premium e botão de iniciar |
| `gerar-key.html` | Gerador de keys: gera 1/5/10, copia, baixa `.txt`, histórico e testar key |
| `EdhXit.apk` | O painel em APK (Android 8+), com overlay de verdade por cima do jogo |
| `app/` + `build.sh` + `keep.pro` | Fonte do APK e script de build |

## Sistema de key

- Key de **6 dígitos** (`_ _ _ _ _ _`), o último é dígito verificador —
  só key gerada no `gerar-key.html` entra. Colar a key preenche as 6 caixinhas.
- **Uso único**: colocou uma vez, aquela key não entra de novo.
- **Dura 1 hora** a partir que coloca: fechou e abriu o app, continua dentro
  com a contagem rodando. Só pede key nova quando a hora acaba.
- Não manda o gerador pra quem tu quer que só *use* key, senão a pessoa
  gera sozinha.

## Overlay por cima do jogo (APK)

1. Coloca a key e cai na home.
2. Toca em **Permitir sobrepor** e ativa "sobrepor outros apps" pro EdhXit.
3. Toca em **Iniciar e abrir o jogo**: o botão flutuante **EX** liga e o jogo
   `com.joaoaquila.freefire3d` abre por baixo dele.
4. Toca no **EX** pra abrir/fechar o painel por cima do jogo. Dá pra arrastar
   o botão e o painel. **Fechar overlay** no rodapé desliga tudo.

## Premium

Aimbot, Aim Lock, Só Cabeça, ESP Nome, No Recoil, Velocidade e Modo
Fantasma aparecem com cadeado **PREMIUM**. Tocar neles (ou no banner da home)
abre a tela Premium: **R$ 0,01** em vez de R$ 29,90, com os benefícios e o
botão de obter, que copia a mensagem pra mandar pro Edh.

## Criptografia e trava de modificação (APK)

- O HTML **não vai legível** no APK: vai comprimido e cifrado com
  **AES-256-GCM** em `assets/p.bin`, decifrado só na memória ao abrir.
  A chave de cada build é nova e vai quebrada em 3 partes mascaradas no código.
- O código passa por **R8** (ofuscado) no build.
- **Trava de assinatura**: o app só abre se foi assinado com a nossa keystore.
  Se alguém modificar e assinar com outra chave, aparece
  "App modificado bloqueado" e o painel/overlay não abrem.
  Só a gente, com a keystore, consegue gerar versão nova que funciona.
- Limite honesto: com root/hook e muito esforço, dá pra extrair o conteúdo
  na memória enquanto o app roda. Contra abrir o APK e ler/editar, tá fechado.

## Build do APK

```bash
./build.sh
```

Sem Gradle: cifra o payload, aapt2 + javac + R8 + zipalign + apksigner,
usando a toolchain (JDK 17 + build-tools 34) da pasta vizinha
`../starcat-client/toolchain`. Edita só o `index.html` da raiz; o build
cuida do resto e barra se sobrar HTML puro nos assets.

`edhxit-release.keystore` + `keystore-pass.txt` são a assinatura do app —
não apaga, não compartilha e não sobe pro GitHub (já estão no `.gitignore`,
junto com o payload cifrado e a chave gerada no build). Sem eles, uma versão
nova não instala por cima e a trava de assinatura bloqueia o app.
