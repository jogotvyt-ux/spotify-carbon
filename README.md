# Spotify Carbon 🔴🎵

Otimizador do Spotify para Windows, feito pelo [@estais_bem_morto](https://discord.gg/HdbGYX4Nkb) (projeto Carbon Pulse).

## O que é?

Um pequeno app de bandeja (ícone perto do relógio) que, enquanto o Spotify está aberto:

- **Libera a memória RAM** dos processos do Spotify (a cada N segundos, configurável)
- **Apaga caches temporários** do Spotify (`Browser\Cache`, `Code Cache`, `GPUCache`)
- Deixa você **ligar/desligar** e escolher o **intervalo** (5, 10, 15, 30 ou 60 segundos)

## O que ele NÃO faz

- ❌ Não apaga músicas baixadas, playlists, curtidas ou o seu login
- ❌ Não fecha o Spotify
- ❌ Não mexe nos seus arquivos pessoais

## Como usar

1. Instale o Spotify oficial.
2. Baixe o `Setup-SpotifyCarbon.exe` (Releases) e execute:
   **⬇️ https://github.com/jogotvyt-ux/spotify-carbon/releases/tag/v0.2**
3. O ícone vermelho aparece na bandeja (perto do relógio, na setinha `^`).
4. Clique nele:
   - ✔ **Ligado** / **Desligado**
   - **Opções** → intervalo de limpeza
   - **Sair**

## Estrutura

| Arquivo | O que é |
|---|---|
| `spotify-carbon.iss` | Script do instalador (Inno Setup) |
| `limpa-spotify-tray.ps1` | O app em si (PowerShell + WinForms) |
| `assets/Spotify-Carbon-v3.ico` | Ícone (multi-tamanho) |

## Como compilar

Precisa do [Inno Setup](https://jrsoftware.org/isinfo.php):

```
ISCC.exe spotify-carbon.iss
```

O resultado é o `Setup-SpotifyCarbon.exe`.

## Aviso honesto

Liberar RAM a cada poucos segundos tem ganho temporário: o Spotify recarrega parte da memória quando precisa. O intervalo maior (30-60 s) é mais equilibrado. E ele não "acelera" o Spotify magicamente - só organiza memória e limpa lixo temporário.

---

*Spotify Carbon • @estais_bem_morto* 🔴
