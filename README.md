# ABYSS HUB

O projeto em Luau inclui uma arena de treino para uma experiência Roblox própria. A versão v0.3.1 fica em `arena/`.

| Arquivo | Onde roda | Responsabilidade |
| --- | --- | --- |
| `AbyssHub.client.lua` | StarterPlayerScripts | Interface, comandos e visualização do progresso |
| `AbyssArena.server.lua` | ServerScriptService | Estações, alvos e sessões por jogador |
| `AbyssArenaEngine.lua` | ModuleScript em ServerScriptService | Regras de dano, habilidades, XP e missões |

A entrada da interface é o LocalScript. O servidor da experiência cria os alvos e aplica as regras de combate. Hospedar o código no GitHub permite versionar os scripts. Para instalar e testar a arena, siga o [guia da versão](arena/LEIA-ME.txt).

## Testes das regras

Com Lua ou texlua instalado, execute a partir da raiz:

```sh
cd arena
texlua TestEngine.lua
```

Para conferir o nascimento de um alvo no Studio, avance até Arena Guard e observe a vida antes do primeiro ataque. O valor inicial deve coincidir com o máximo definido para a missão.
