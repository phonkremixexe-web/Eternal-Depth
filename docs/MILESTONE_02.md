# Marco 0.2 — Classes e habilidades (base)

Adicionado:
- Resources de classe para Kael, Lyra, Eldrin e Ragnor.
- Histórias curtas e atributos iniciais configuráveis.
- `SkillData` e `SkillController` orientados a dados.
- Primeiras habilidades de exemplo para combate.
- Tela de seleção de personagem reutilizável em `scripts/ui/character_select.gd`.
- Player agora aceita `configure_class(CharacterClassData)` e possui slots de habilidade.

Limitações atuais:
- A tela de seleção ainda precisa ser ligada ao fluxo de cenas/menu.
- Os sprites são placeholders; o pack licenciado deve ser importado manualmente.
- Habilidades de projétil e área ainda usam aplicação simplificada de dano sem VFX dedicados.
- Não foi possível executar o editor Godot neste ambiente; valide a importação no Godot antes de expandir.
