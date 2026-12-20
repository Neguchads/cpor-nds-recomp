# Roadmap

| Etapa | Estado |
| --- | --- |
| Preparação da ROM USA e geração local | Implementada |
| Gameplay básico e save | Verificados na build experimental de desenvolvimento |
| Pacote e RecompLauncher | Pacote experimental disponível em Releases; ficha recebida para análise, ainda não listada |
| F1 em execução e desempenho em outras áreas | Validação pendente |
| Campanha até os créditos | Pendente |
| Release estável | Pendente de validação da campanha e regressões |

Cada versão experimental deve registrar a revisão das ferramentas, os resultados da preparação e as limitações observadas.

## Branches permanentes

`main` guarda versões publicadas, `dev` integra mudanças e `tests` acompanha `dev` para validação do pacote. Use branches `codex/<escopo>` temporárias para PRs e remova cada uma após o merge. Mantenha apenas `main`, `dev` e `tests` como branches remotas permanentes.
