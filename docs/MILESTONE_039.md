# Marco 0.39 — Áudio, menus/pausa, opções e fim de andar

Concluído e validado no Godot 4.7.2 stable (headless + capturas com janela).

## Entregas

### Áudio (`scripts/autoload/audio_director.gd`, autoload `AudioDirector`)
- Buses `SFX` e `Music` criados em tempo de execução e enviados ao `Master`.
- Sons sintetizados em memória (`AudioStreamWAV`, 22 050 Hz, mono) — nenhum asset externo
  necessário: `slash`, `hit`, `death`, `chest`, `door`, `trap`, `altar`, `boss`, `level`,
  `secret` e o loop `ambient` no bus `Music`.
- Pool de 12 vozes em `SFX`; `GameState.play_cue(cue)` emite `audio_cue` e o diretor toca o stream.
- Ganchos reais: ataque do herói (`slash`), dano recebido (`hit`), morte do jogador (`death`),
  baú (`chest`), porta com chave e descida (`door`), armadilha (`trap`), altar (`altar`),
  chefe derrotado (`boss`), nível (`level`) e parede secreta (`secret`).
- `AudioDirector.apply_volumes()` respeita os volumes salvos e silencia o bus em 0.

### Menu de pausa e opções (`scenes/ui/pause_menu.tscn`)
- `Esc` (ou gamepad Select/Back) abre/fecha; a árvore é pausada e o menu continua respondendo
  (`PROCESS_MODE_ALWAYS`, layer 25).
- Continuar, Opções (sliders Efeitos/Música com aplicação imediata), Voltar à seleção e Sair do jogo.
- Volumes gravados em `GameState.sfx_volume` / `music_volume` e persistidos no save.
- Conflito com a ficha (Tab) tratado: com a ficha aberta, o `Esc` pertence a ela.

### Fim de andar e descida
- `FloorSummary` (`scenes/ui/floor_summary.tscn`) mostra andar concluído, tempo do andar,
  mortes, ouro, XP e nível; aparece ao derrotar o Guardião Abissal.
- Escadas posicionadas na sala do chefe (bloqueadas antes, reveladas depois) e desenhadas no mundo.
- `F` perto das escadas (ou `world.descend()`) avança o andar: zera buffs, gera novo andar,
  salva e recarrega a cena principal.
- `GameState.difficulty_scale()` = `1 + 0,18 × (andar − 1)` aplicado a vida, dano e XP dos
  inimigos e do chefe; `GameState.floor_number` e `floor_deaths` persistem no save.

### Corrigido de passagem
- Ação `save_game` estava mapeada para `Esc` (4194305); agora é `F5` (4194336), como o HUD diz.
- Ajuda do HUD atualizada com `Tab ficha` e `Esc pausa`.

## Validação
- `tools/verify.sh`: **214 verificações, 0 falhas** (piso `MIN_CHECKS = 205`).
- Novos testes: buses `SFX`/`Music`, streams sintetizados, cue chegando ao diretor, volumes
  aplicados por bus e persistidos no save/load, pausa congela e despausa, resumo preenchido,
  morte contabilizada, chefe revelando escadas, descida incrementando andar e escala, inimigo
  do andar 2 mais forte e buffs não sobrevivendo à descida.
- Capturas: `screenshots/pause.png` (pausa com opções) e `screenshots/floor_summary.png`
  (chefe morto, escadas e resumo) via `tools/capture_ui.tscn`.

## Limitações / próximos ajustes
- O áudio é sintetizado (placeholder funcional), sem música composta nem variação por andar;
  trocar por assets CC0/compostos é só substituir os streams no `AudioDirector`.
- Remapeamento de teclas ainda não tem UI (o plano do marco pedia opções com remapeamento);
  os volumes e o gamepad já funcionam.
- A descida recarrega a cena inteira; não há transição animada nem resumo acumulado da descida.
- `Master` é o bus padrão do motor; não há slider de volume geral separado.
