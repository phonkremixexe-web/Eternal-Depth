# Marco 0.41 — Remapeamento de teclas

Concluído no Godot 4.7.2.

## Entregas

### Autoload `InputBindings` (`scripts/autoload/input_bindings.gd`)
- Lista as 15 ações remapeáveis (movimento, ataque, esquiva, bloqueio, interação, habilidades,
  câmera, ficha, pausa e salvar) com rótulos em português.
- Captura as teclas padrão do `project.godot` no boot, antes de qualquer alteração.
- Mantém o teclado do `InputMap` sincronizado com `GameState.keybindings`; mouse e gamepad
  continuam intocados (bloqueio segue no botão direito, ataque no clique).
- `set_keybinding()`: se a tecla já pertence a outra ação, **as duas trocam de tecla** em vez de
  deixar alguém sem comando. `reset_action()` e `reset_to_defaults()` restauram o padrão.
- `key_text()`/`key_label()` geram rótulos legíveis (Espaço, Shift, Esc, Tab…).

### Persistência
- `GameState.keybindings` (action → `physical_keycode`) entra em `to_save_data()` e é relido em
  `reset_from_save()`, que emite `keybindings_changed` para o `InputBindings` reaplicar.
- Saves antigos (sem o campo) continuam válidos: mantêm o padrão atual.

### UI
- Menu de pausa ganhou **Controles**: lista rolável com ação, tecla atual e botão **Definir**.
- Ao definir, o menu mostra “Pressione uma tecla…” e captura o próximo `InputEventKey`
  (Esc cancela); a tecla é aplicada na hora e salva no arquivo.
- **Restaurar padrão** volta todas as ações para as teclas originais.
- O HUD agora monta a linha de ajuda a partir das teclas atuais e se atualiza ao remapear.
- Captura: `screenshots/controls.png` (`tools/capture_ui.tscn`).

## Validação
- `tools/verify.sh`: **260 verificações, 0 falhas** (piso `MIN_CHECKS = 252`).
- Novos testes: painel lista todas as ações, “Definir” aguarda e aplica a tecla, tecla antiga sai
  do `InputMap`, conflito troca as teclas, restaurar padrão volta ao original, remapeamento
  persiste no save/load e reaplica no `InputMap`, o evento da tecla nova pressiona a ação no
  `Input`, rótulo da UI e menu fecha despausando.
- Capturas `pause.png`, `controls.png` e `floor_summary.png` regeradas sem erro.

## Limitações
- Só teclado é remapeável; botões de mouse e gamepad permanecem fixos.
- Apenas tecla física (sem combinações com Ctrl/Alt/Shift nem teclas de mouse).
- Sem perfil por classe/personagem — o vínculo é global e único.
- A sessão manual de QA do 0.40 continua pendente (checklist em `docs/SESSAO_QA.md`).
