# Castlevania: Portrait of Ruin — Recompiled

<p align="center"><a href="https://www.steamgriddb.com/game/5248742"><img src="https://cdn2.steamgriddb.com/hero/38a05157b309e18c4fc4350271cf1efa.png" alt="Castlevania: Portrait of Ruin — SteamGridDB" width="100%"></a></p>

<p align="center">
  <a href="https://github.com/Neguchads/cpor-nds-recomp/tree/dev"><img src="https://img.shields.io/badge/Development-active-8b2c43?style=for-the-badge" alt="Development"></a>
  <a href="https://github.com/Neguchads/cpor-nds-recomp/releases"><img src="https://img.shields.io/badge/Release-experimental-34495e?style=for-the-badge" alt="Experimental release"></a>
  <a href="https://github.com/Neguchads/cpor-nds-recomp/pulls"><img src="https://img.shields.io/badge/Contribute-pull%20requests-5865f2?style=for-the-badge" alt="Pull requests"></a>
</p>

**Windows x64 · Nintendo DS · Experimental**

<p align="center"><a href="https://www.steamgriddb.com/game/5248742"><img src="https://cdn2.steamgriddb.com/grid/b5254c660f67de7c7ab54eb588f4fdb7.jpg" alt="Castlevania: Portrait of Ruin cover" width="150"></a></p>

Artwork via [SteamGridDB](https://www.steamgriddb.com/game/5248742). All game artwork belongs to its respective rights holders.

**[Português](#português)** | **[English](#english)**

[Setup](docs/SETUP.md) · [Release security](docs/RELEASE_SECURITY_GATE.md) · [Roadmap](ROADMAP.md) · [Contributing](CONTRIBUTING.md) · [Releases](https://github.com/Neguchads/cpor-nds-recomp/releases)

## Português

Projeto de recompilação estática de *Castlevania: Portrait of Ruin* para Windows. A preparação gera o código do jogo no computador do jogador a partir de sua própria ROM USA ACBE, revisão 0.

### Instalação

1. Instale Git, Python 3.11 ou posterior, LLVM com `clang` e `clang++` no PATH e Visual Studio 2022 Build Tools com **Desktop development with C++**, Windows SDK e CMake.
2. Baixe o pacote Windows x64 em [Releases](https://github.com/Neguchads/cpor-nds-recomp/releases), confira o SHA-256 e o estado do scan de segurança antes de extrair. Siga [preparação e controles](docs/SETUP.md) para downloads que o Windows marcar como vindos da Internet.
3. No RecompLauncher, adicione a pasta extraída como build de desenvolvimento ou instale pelo catálogo quando a entrada estiver disponível.
4. Selecione sua ROM USA ACBE e execute a preparação. A primeira preparação baixa as ferramentas fixadas e compila o runner localmente.
5. Pressione Play. Use F1 para abrir o menu.

O processo requer internet e espaço em disco para as dependências e os arquivos de compilação. Saves e logs ficam em `recompdata`. Consulte [preparação e controles](docs/SETUP.md).

### Estado

Gameplay básico, save e recarga foram verificados em uma build experimental local. Uma cena oculta registrou 59,823 FPS por 76,309 segundos. A campanha completa até os créditos e o desempenho em outras áreas seguem em avaliação. A pré-release experimental [v0.1.0-alpha.2](https://github.com/Neguchads/cpor-nds-recomp/releases/tag/v0.1.0-alpha.2) está disponível para Windows x64. Esta versão atualiza documentação e empacotamento, sem alteração de gameplay ou desempenho. O VirusTotal reporta detecções nos ZIPs alpha1 (3/66) e alpha2 (2/67); o candidato corrigido ainda não tem resultado VirusTotal e nenhuma nova release está aprovada. Uma sessão oculta da build de release chegou ao título em 10.800 quadros; gameplay e desempenho dessa build ainda precisam de validação adicional. A ficha do RecompLauncher foi recebida para análise; o projeto ainda não consta no catálogo.

Este projeto não inclui ROMs, saves nem código do jogo pré compilado. Veja [arquitetura e limites](docs/SETUP.md) e [histórico](CHANGELOG.md).

## English

Static recompilation project for *Castlevania: Portrait of Ruin* on Windows. Setup generates game code locally from your own USA ACBE revision 0 ROM.

### Installation

Install Git, Python 3.11 or later, LLVM with `clang` and `clang++` on PATH, and Visual Studio 2022 Build Tools with the C++ desktop workload, Windows SDK and CMake. Download the Windows x64 package from [Releases](https://github.com/Neguchads/cpor-nds-recomp/releases), verify its SHA-256 and security scan status, then extract it and add it as a development build in RecompLauncher. Select your ROM and run setup, then press Play. Catalog availability depends on the launcher listing. See [setup and controls](docs/SETUP.md) for Windows downloads marked as coming from the Internet.

Setup requires internet access and disk space for dependencies and compilation. Saves and logs are stored in `recompdata`. See [setup and controls](docs/SETUP.md).

### Status

Basic gameplay and save reload were verified in a local experimental build. Full campaign completion and performance in other areas remain under evaluation. Experimental prerelease [v0.1.0-alpha.2](https://github.com/Neguchads/cpor-nds-recomp/releases/tag/v0.1.0-alpha.2) is available for Windows x64. It updates documentation and packaging, with no gameplay or performance changes. VirusTotal currently reports detections for the published alpha1 (3/66) and alpha2 (2/67) ZIPs; the corrected candidate has no VirusTotal result yet, so no replacement release is approved. A hidden 10,800-frame session reached the title; further gameplay and performance validation of this release build remains pending. The RecompLauncher submission was received for review; the project is not listed in the catalog yet. No ROM or generated game code is included.
