# CPOR v0.1.0-alpha.2 — Windows x64

Data: 2026-12-20
Estado: pré-release experimental

## Alterações

- A ferramenta de empacotamento aceita uma versão e gera um ZIP Windows com nome versionado.
- README, ROADMAP e guia de contribuição documentam `main`, `dev` e `tests`.
- Não há alteração de gameplay nesta versão.

## Instalação e uso

Baixe e extraia o ZIP. No RecompLauncher, adicione a pasta extraída como build local, selecione sua própria ROM USA ACBE revisão 0 e execute a preparação. A primeira execução precisa de Git, Python 3.11+, LLVM com `clang`/`clang++`, Visual Studio 2022 C++ Build Tools, Windows SDK e CMake.

## Verificação

- `tools/Package.ps1 -Version 0.1.0-alpha.2`: concluído.
- `tools/verify_package.py`: passou, 37 arquivos.
- SHA-256 do ZIP consta em `SHA256SUMS.txt`.
- Nenhuma ROM, save ou código de jogo gerado está incluído.

## Limitações

Pré-release experimental. Campanha até os créditos, menu F1 visual, gameplay da build de release e desempenho em todas as áreas ainda não estão verificados. Não há nova funcionalidade de gameplay nesta versão.
