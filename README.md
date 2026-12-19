# Castlevania: Portrait of Ruin Recompiled

**Windows x64 · Nintendo DS · Experimental**

**[Português](#português)** | **[English](#english)**

## Português

Projeto de recompilação estática de *Castlevania: Portrait of Ruin* para Windows. A preparação gera o código do jogo no computador do jogador a partir de sua própria ROM USA ACBE, revisão 0.

### Instalação

1. Instale Git, Python 3 e Visual Studio 2022 Build Tools com **Desktop development with C++**, Windows SDK e CMake.
2. Baixe o pacote Windows x64 em [Releases](https://github.com/Neguchads/cpor-nds-recomp/releases).
3. No RecompLauncher, adicione a pasta extraída como build de desenvolvimento ou instale pelo catálogo quando a entrada estiver disponível.
4. Selecione sua ROM USA ACBE e execute a preparação. A primeira preparação baixa as ferramentas fixadas e compila o runner localmente.
5. Pressione Play. Use F1 para abrir o menu.

O processo requer internet e espaço em disco para as dependências e os arquivos de compilação. Saves e logs ficam em `recompdata`. Consulte [preparação e controles](docs/SETUP.md).

### Estado

Gameplay básico, save e recarga foram verificados em uma build experimental local. Uma cena oculta registrou 59,823 FPS por 76,309 segundos. A campanha completa até os créditos e o desempenho em outras áreas seguem em avaliação. A build produzida por este pacote precisa de validação própria.

Este projeto não inclui ROMs, saves nem código do jogo pré compilado. Veja [arquitetura e limites](docs/SETUP.md) e [histórico](CHANGELOG.md).

## English

Static recompilation project for *Castlevania: Portrait of Ruin* on Windows. Setup generates game code locally from your own USA ACBE revision 0 ROM.

### Installation

Install Git, Python 3 and Visual Studio 2022 Build Tools with the C++ desktop workload, Windows SDK and CMake. Download the Windows x64 package from [Releases](https://github.com/Neguchads/cpor-nds-recomp/releases), extract it, and add it as a development build in RecompLauncher. Select your ROM and run setup, then press Play. Catalog availability depends on the launcher listing.

Setup requires internet access and disk space for dependencies and compilation. Saves and logs are stored in `recompdata`. See [setup and controls](docs/SETUP.md).

### Status

Basic gameplay and save reload were verified in a local experimental build. Full campaign completion and performance in other areas remain under evaluation. The package build requires its own validation. No ROM or generated game code is included.
