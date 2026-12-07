#!/usr/bin/env bash
# Snapshot completo do projeto (código, cenas, assets, docs e capturas).
# Uso: tools/backup.sh [rotulo]
# O rótulo opcional entra no nome do snapshot (ex.: fase1-fx), para rollback cirúrgico.
# Destino padrão: ../Eternal_Depths_backups (fora do projeto, para o Godot não importar).
# Variável opcional: BACKUP_DIR=/caminho/para/backups
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
DEFAULT_DEST="$(cd "$ROOT/.." && pwd)/Eternal_Depths_backups"
DEST="${BACKUP_DIR:-$DEFAULT_DEST}"
LABEL="$(printf '%s' "${1:-}" | tr -c 'A-Za-z0-9._-' '-')"
LABEL="${LABEL#-}"
LABEL="${LABEL%-}"
STAMP="$(date +%Y%m%d_%H%M%S)"
if [ -n "$LABEL" ]; then
	STAMP="${STAMP}_${LABEL}"
fi
SNAP="$DEST/snapshot_$STAMP"
ZIP="$DEST/eternal_depths_$STAMP.zip"

mkdir -p "$SNAP"

# Copia tudo, exceto o cache do Godot (.godot) e metadados de controle de versão.
tar -cf - --exclude=.godot --exclude=.git -C "$ROOT" . | tar -xf - -C "$SNAP"

# Manifesto SHA-256 de cada arquivo do snapshot.
(
	cd "$SNAP"
	find . -type f ! -name manifest.sha256 -print0 | sort -z | xargs -0 sha256sum
) > "$SNAP/manifest.sha256"
# Zip portátil do snapshot (inclui o manifesto).
tar -a -cf "$ZIP" -C "$SNAP" .

# Checksum do zip, para conferir a cópia portátil sem descompactar tudo.
(
	cd "$DEST"
	sha256sum "eternal_depths_$STAMP.zip" > "zip_$STAMP.sha256"
)

printf '%s\n' "snapshot_$STAMP" > "$DEST/LATEST.txt"

FILES="$(find "$SNAP" -type f | wc -l | tr -d ' ')"
SIZE="$(du -sh "$SNAP" | cut -f1)"
echo "BACKUP_OK $SNAP"
echo "ZIP $ZIP"
echo "MANIFEST $SNAP/manifest.sha256"
echo "FILES $FILES SIZE $SIZE"
