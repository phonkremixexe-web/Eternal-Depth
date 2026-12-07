#!/usr/bin/env bash
# Restaura um snapshot criado por tools/backup.sh.
# Uso: tools/rollback.sh <snapshot_...> [--yes]
#   - Cria automaticamente um snapshot de segurança do estado atual antes de mexer.
#   - Pede confirmação (digite ROLLBACK) sem --yes.
#   - Preserva .godot (cache) e .freebuff; todo o resto do projeto é substituído.
# Variáveis opcionais:
#   BACKUP_DIR=/caminho/dos/backups   (mesma usada no backup)
#   TARGET=/caminho/do/projeto        (para testar o rollback em uma cópia)
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
DEFAULT_DEST="$(cd "$ROOT/.." && pwd)/Eternal_Depths_backups"
DEST="${BACKUP_DIR:-$DEFAULT_DEST}"
SNAP="${1:-}"
CONFIRMED="${2:-}"
TARGET="${TARGET:-$ROOT}"

if [ -z "$SNAP" ]; then
	echo "Uso: tools/rollback.sh <snapshot_...> [--yes]" >&2
	echo "Snapshots disponíveis em: $DEST" >&2
	ls -1 "$DEST" 2>/dev/null | grep '^snapshot_' >&2 || true
	exit 1
fi

# Aceita caminho relativo ao diretório de backups ou absoluto.
if [ ! -f "$SNAP/project.godot" ] && [ -f "$DEST/$SNAP/project.godot" ]; then
	SNAP="$DEST/$SNAP"
fi
if [ ! -f "$SNAP/project.godot" ]; then
	echo "Snapshot inválido (sem project.godot): $SNAP" >&2
	exit 1
fi

mkdir -p "$DEST"
mkdir -p "$TARGET"
if [ -f "$TARGET/project.godot" ]; then
	SAFE="$DEST/pre_rollback_$(date +%Y%m%d_%H%M%S)"
	mkdir -p "$SAFE"
	tar -cf - --exclude=.godot --exclude=.git -C "$TARGET" . | tar -xf - -C "$SAFE"
	echo "Backup de segurança: $SAFE"
else
	echo "Destino novo (sem project.godot): sem backup de segurança a fazer."
fi

if [ "$CONFIRMED" != "--yes" ]; then
	echo "Isto vai SUBSTITUIR o conteúdo de: $TARGET"
	echo "Pelos arquivos de: $SNAP"
	answer=""
	read -r -p "Digite ROLLBACK para confirmar: " answer
	if [ "$answer" != "ROLLBACK" ]; then
		echo "Cancelado. Nada foi alterado (o backup de segurança permanece)."
		exit 1
	fi
fi

# Remove o conteúdo atual, mantendo cache e metadados de ferramenta.
find "$TARGET" -mindepth 1 -maxdepth 1 ! -name .godot ! -name .freebuff -exec rm -rf {} +

# Restaura o snapshot.
tar -cf - -C "$SNAP" . | tar -xf - -C "$TARGET"

echo "ROLLBACK_OK $TARGET"
echo "Agora rode: GODOT_BIN=/caminho/godot tools/verify.sh"
