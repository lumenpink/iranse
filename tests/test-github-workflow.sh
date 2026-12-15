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
check "passo dos hooks do Maestro" "cccp hook --install"
check "auditoria de conformidade" "cccp check --strict"
check_absent "nenhum segredo referenciado" "secrets."
check_absent "nenhum publish no espelho" "cargo publish"

exit "$fail"
