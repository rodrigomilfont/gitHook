#!/bin/bash
# Utilitários compartilhados entre os hooks

# Cores para saída no terminal
RED='\033[0;31m'
YELLOW='\033[1;33m'
GREEN='\033[0;32m'
NC='\033[0m' # Sem cor

log_info()  { echo -e "${GREEN}[git-hook]${NC} $*"; }
log_warn()  { echo -e "${YELLOW}[git-hook]${NC} $*" >&2; }
log_error() { echo -e "${RED}[git-hook] ERRO:${NC} $*" >&2; }

# Retorna o nome do branch atual
current_branch() {
    git symbolic-ref -q HEAD | sed 's|refs/heads/||'
}

# Retorna 0 se o branch estiver na lista de exclusão, 1 caso contrário
# Uso: is_branch_excluded "branch" "main" "master" "develop"
is_branch_excluded() {
    local branch="$1"; shift
    local excluded
    for excluded in "$@"; do
        [ "$branch" = "$excluded" ] && return 0
    done
    return 1
}
