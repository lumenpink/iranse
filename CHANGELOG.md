# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Added
- Fundação do repositório: README com a especificação de desenho do despachante.
- Adequação à governança Lilya 2.3.0 (`.cccprc`, `.gost/profile.toml`, `.gost/metadata.json`, `.gost/delivery.toml`, licenças e VERSION).
- Montagem normativa gerada pelo cccp versionada: `.gost/GOST.md` e `.gost/rules.toml` (Lilya 2.3.0).
- Vitrine mínima em `site/` (página inicial e `_headers` de segurança) e banner institucional 1200×630 em `site/assets/banner.png`.
- CI de conformidade em `.forgejo/workflows/ci.yml` (imagem hermética `gost-ci-rust`, passo `cccp hook --install` após o clone por decisão da Lumen e auditoria `cccp check --strict`); a CI de código fica para o primeiro `Cargo.toml` (ticket #7).
- Espelho de checks no GitHub Actions (`.github/workflows/ci.yml`, piloto M1 do ticket #15): mesmo job de conformidade, imagem `ghcr.io/lumenpink/gost-ci-rust:latest`, guarda contra o fallback da Forgejo e contrato em `docs/dev/ci-e-espelho-github.md`; canônica segue na Gambi, sem segredos e sem publish no espelho.

### Fixed
- Workflow do GitHub (`.github/workflows/ci.yml`): passo de `safe.directory` do workspace antes dos hooks do Maestro — sem ele, o git do contêiner recusava o workspace por dubious ownership e o primeiro run do piloto M1 falhou em `cccp hook --install` (ticket #17).

### Changed
- `.gost/profile.toml` reescrito no formato plano canônico (campos na raiz, `url` só com a base), legível pelo parser do cccp; o formato anterior, com tabela `[profile]` e URL completa versionada, não era lido pela ferramenta.
- Licença do código: GPL-3.0 substituída por Apache-2.0 (decisão da Lumen, 2026-12-14: peça de infra, prioridade à circulação; as licenças de logo e mídia seguem CC-BY-ND-4.0 e CC-BY-SA-4.0).
