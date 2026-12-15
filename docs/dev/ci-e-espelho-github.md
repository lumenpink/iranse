# CI e espelho no GitHub

Contrato permanente de como a CI do iranse se divide entre as duas forjas.
Nasce do piloto M1 do ticket #15.

## Canônica

A forja canônica é a Gambi (`gambi.2lp.in/lumen/iranse`): tickets, PRs,
ciclo cccp e merges nascem e fecham lá. O GitHub
(`github.com/lumenpink/iranse`) é espelho público (vitrine) e runner
externo de checks, alimentado por push mirror da Gambi
(`sync_on_commit`, sem erro). Issues e PRs vivem na Gambi.

## Workflows

- `.forgejo/workflows/ci.yml` — workflow canônico da Gambi. Roda o job de
  conformidade (`cccp hook --install`, format check condicional e
  `cccp check --strict`) dentro da imagem hermética
  `gambi.2lp.in/lumen/gost-ci-rust:latest`. Não muda neste ciclo.
- `.github/workflows/ci.yml` — espelho de checks pro GitHub Actions.
  Contém **somente** o mesmo job de conformidade, sem segredos e sem
  nenhum job de publicação ou deploy (publicar continua exclusivo de
  casa). Diferenças admitidas em relação ao canônico:
  - a imagem é `ghcr.io/lumenpink/gost-ci-rust:latest` — a mesma imagem
    da família gost-ci, publicada no GHCR com pull anônimo;
  - o job tem a guarda `if: github.server_url == 'https://github.com'`:
    se a Forgejo ler este arquivo pelo fallback, o job é pulado sem
    custo, e a CI da Gambi não duplica.

## Regra de sincronia

Quem muda o job de conformidade muda os dois arquivos no mesmo ciclo,
mantendo passos, comandos e ordem idênticos — fora as duas diferenças
admitidas acima (host da imagem e a guarda).

## Registro

Piloto executado no ticket #15 (2026-12-15): espelho sincronizado, CI da
Gambi verde no PR e run do GitHub Actions verde disparado pelo push do
espelho; as provas (SHAs e link do run) ficam no comentário de
fechamento do ticket.
