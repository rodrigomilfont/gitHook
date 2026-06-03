#!/bin/bash
# Instala os git hooks em um repositório alvo
# Uso: ./install.sh [--copy] [caminho-do-repositório]

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
HOOKS_SRC="$SCRIPT_DIR/hooks"
USE_COPY=false
TARGET_REPO="."

# Processa argumentos
for arg in "$@"; do
    case "$arg" in
        --copy) USE_COPY=true ;;
        *)      TARGET_REPO="$arg" ;;
    esac
done

TARGET_REPO="$(cd "$TARGET_REPO" 2>/dev/null && pwd)"

if [ -z "$TARGET_REPO" ] || [ ! -d "$TARGET_REPO/.git" ]; then
    echo "Erro: '$TARGET_REPO' não é um repositório git válido." >&2
    exit 1
fi

HOOKS_DEST="$TARGET_REPO/.git/hooks"
INSTALLED=0
SKIPPED=0

for hook in "$HOOKS_SRC"/*; do
    name="$(basename "$hook")"
    dest="$HOOKS_DEST/$name"

    if [ -e "$dest" ] && ! [ -L "$dest" ]; then
        echo "  ignorado  $name (já existe e não é um symlink — remova manualmente para substituir)"
        SKIPPED=$((SKIPPED + 1))
        continue
    fi

    # Remove symlink antigo antes de recriar
    [ -L "$dest" ] && rm "$dest"

    if $USE_COPY; then
        cp "$hook" "$dest"
    else
        ln -s "$hook" "$dest"
    fi
    chmod +x "$dest"

    if $USE_COPY; then
        echo "  copiado   $name"
    else
        echo "  linkado   $name -> $hook"
    fi
    INSTALLED=$((INSTALLED + 1))
done

echo ""
echo "$INSTALLED hook(s) instalado(s), $SKIPPED ignorado(s) em $HOOKS_DEST"
