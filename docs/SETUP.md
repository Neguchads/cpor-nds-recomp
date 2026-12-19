# Preparação

## Requisitos

Windows x64, Git, Python 3.11 ou posterior com o comando `py`, LLVM com `clang` e `clang++` no PATH, Visual Studio 2022 Build Tools com C++, Windows SDK e CMake. Use sua própria ROM USA ACBE revisão 0. A preparação verifica o SHA-256 antes de compilar.

O launcher executa `CPOR.exe`, que chama `tools/Session.ps1`. A preparação obtém a revisão fixada do ndsrecomp e seus submódulos, baixa o SDK SDL3 com SHA-256 fixado, gera os bancos privados e compila o runner. A primeira execução pode demorar e ocupar vários GB. O código gerado fica em `recompdata/build`.

O script exige acesso à internet durante a instalação das dependências. A preparação compila zlib e aplica correções de compilação no Windows ao ndsrecomp. Se um download for interrompido, mova a pasta incompleta em `recompdata/cache` para outro nome e repita a preparação. Os arquivos de jogo permanecem locais.

## Uso

Selecione a ROM no RecompLauncher, prepare e pressione Play. F1 abre o menu. Os controles padrão estão em `game.toml`. Saves ficam em `recompdata/saves` e logs de cada execução em `recompdata/logs`.

Para preparar sem o launcher, execute `CPOR.exe --prepare --game="caminho/rom.nds" --data="caminho/dados"`. Use `--play` com os mesmos argumentos para iniciar. A preparação cria uma nova build e só atualiza a seleção ativa após concluir.

## Desenvolvimento

`tools/generate_banks.py` valida a identidade da ROM e gera bancos ARM7, ARM9 e os overlays 26 a 39. Os arquivos em `config` contêm metadados e pontos de entrada. Não publique os resultados de `generated`, `build` ou `recompdata`.

Para criar o pacote, execute `tools/Package.ps1` no Windows. O script usa o compilador C# do .NET Framework para criar o iniciador e empacota apenas os arquivos declarados. Os componentes externos mantêm suas licenças nos respectivos repositórios.
