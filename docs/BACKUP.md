# Backup e rollback

## O que é salvo
`tools/backup.sh` cria um snapshot completo do projeto: código, cenas, resources, assets, docs,
capturas e scripts. Ficam de fora apenas:

- `.godot/` — cache de importação do Godot (recriado automaticamente no próximo import);
- `.git/` — metadados de controle de versão, se existirem.

Os backups ficam **fora da pasta do projeto** (`../Eternal_Depths_backups`), para o Godot não
importar os snapshots.

## Criar um backup
```bash
tools/backup.sh                 # snapshot_20261122_044323
tools/backup.sh fase1-fx        # snapshot_20261122_044323_fase1-fx
```
O rótulo é opcional, aceita espaços (viram `-`) e aparece no nome do snapshot e do zip.
Saída esperada:
```
BACKUP_OK /c/.../Eternal_Depths_backups/snapshot_AAAAAMMDD_HHMMSS
ZIP /c/.../Eternal_Depths_backups/eternal_depths_AAAAAMMDD_HHMMSS.zip
MANIFEST .../snapshot_.../manifest.sha256
FILES 281 SIZE 9.2M
```

Cada snapshot contém:
- cópia fiel dos arquivos do projeto;
- `manifest.sha256` com o hash de cada arquivo;
- `LATEST.txt` no diretório de backups apontando o último snapshot;
- um `.zip` portátil com o mesmo conteúdo (inclui o manifesto);
- `zip_<data>.sha256` no diretório de backups, com o hash do `.zip`.

Os caminhos do `manifest.sha256` são relativos ao snapshot — valide de dentro dele:
```bash
cd ../Eternal_Depths_backups/snapshot_...
sha256sum -c manifest.sha256 --quiet && echo OK
```
Para o zip: `cd ../Eternal_Depths_backups && sha256sum -c zip_....sha256`.

Para escolher outro destino: `BACKUP_DIR=/caminho/backups tools/backup.sh`.

## Restaurar (rollback)
```bash
tools/rollback.sh snapshot_20261122_051004_plano-assets
```
O script:
1. valida que o snapshot tem `project.godot`;
2. cria automaticamente um snapshot de segurança do estado atual
   (`pre_rollback_AAAAAMMDD_HHMMSS/`);
3. pede confirmação (digite `ROLLBACK`) — use `--yes` para automação;
4. substitui o conteúdo do projeto pelos arquivos do snapshot, preservando `.godot` e
   `.freebuff`.

Depois do rollback:
```bash
GODOT_BIN=/c/Users/PC/tools/godot/Godot_v4.7.2-stable_win64_console.exe tools/verify.sh
```

Para testar em uma cópia sem tocar no projeto (o diretório de destino é criado se não existir;
sem `project.godot` nele, não há backup de segurança a fazer):
```bash
TARGET=/tmp/minha_copia tools/rollback.sh snapshot_... --yes
```

`LATEST.txt` guarda apenas o nome do último snapshot; para usá-lo:
```bash
SNAP=$(cat ../Eternal_Depths_backups/LATEST.txt)
tools/rollback.sh "$SNAP"
```

## Rollback manual
- Descompacte `eternal_depths_<data>.zip` em uma pasta nova e abra `project.godot`; ou
- copie o conteúdo de `snapshot_<data>/` sobre o projeto (mantendo `.godot`).

## Boas práticas
- Rode `tools/backup.sh` antes de qualquer mudança grande de assets, balanceamento ou cenas.
- Confira integridade: `cd snapshot_... && sha256sum -c manifest.sha256 --quiet`.
- Não versione os backups dentro do projeto (o destino padrão já fica fora).
- Se quiser histórico granular, inicialize um repositório git local e use commits pequenos;
  o snapshot continua sendo a rede de segurança independente do git.
