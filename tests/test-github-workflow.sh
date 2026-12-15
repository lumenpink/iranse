#!/bin/sh
# Contrato do espelho de checks no GitHub Actions (docs/dev/ci-e-espelho-github.md).
# Falha enquanto .github/workflows/ci.yml nao existir ou divergir do contrato.
set -u

WF=".github/workflows/ci.yml"
fail=0

check() {
    # check <descricao> <padrao-fixo>
    if grep -qF "$2" "$WF" 2>/dev/null; then
        echo "ok - $1"
    else
        echo "FALHA - $1"
        fail=1
    fi
}

check_absent() {
    # check_absent <descricao> <padrao-fixo>
    if grep -qF "$2" "$WF" 2>/dev/null; then
        echo "FALHA - $1"
        fail=1
    else
        echo "ok - $1"
    fi
}

if [ ! -f "$WF" ]; then
    echo "FALHA - $WF nao existe"
    exit 1
fi
echo "ok - $WF existe"

check "guarda anti-fallback da Forgejo" "if: github.server_url == 'https://github.com'"
check "imagem hermetica vinda do GHCR" "image: ghcr.io/lumenpink/gost-ci-rust:latest"
check "passo de safe.directory do workspace" 'git config --global --add safe.directory "$GITHUB_WORKSPACE"'
check "passo dos hooks do Maestro" "cccp hook --install"

# O safe.directory precisa vir ANTES dos hooks: sem ele o git do conteiner
# recusa o workspace e o cccp nao encontra o repositorio (ticket #17).
linha_safe=$(grep -nF 'safe.directory "$GITHUB_WORKSPACE"' "$WF" | head -1 | cut -d: -f1)
linha_hook=$(grep -nF "cccp hook --install" "$WF" | head -1 | cut -d: -f1)
if [ -n "$linha_safe" ] && [ -n "$linha_hook" ] && [ "$linha_safe" -lt "$linha_hook" ]; then
    echo "ok - safe.directory antes dos hooks"
else
    echo "FALHA - safe.directory antes dos hooks"
    fail=1
fi
check "auditoria de conformidade" "cccp check --strict"
check_absent "nenhum segredo referenciado" "secrets."
check_absent "nenhum publish no espelho" "cargo publish"

exit "$fail"
