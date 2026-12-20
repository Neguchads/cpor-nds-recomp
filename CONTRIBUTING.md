# Contribuição

## Branches

- `main` guarda as versões publicadas.
- `dev` integra mudanças revisadas.
- `tests` acompanha `dev` como branch permanente de validação do pacote.
- Para mudanças, use uma branch temporária `codex/<escopo>` e abra PR para `dev`. Depois do merge, remova a branch temporária.
- Para publicar, sincronize `dev` em `tests`, valide o pacote e abra PR de `dev` para `main`. Depois do merge, sincronize `main` de volta para `dev` e `tests`. Mantenha somente `main`, `dev` e `tests` como branches remotas permanentes.

Execute a preparação com uma ROM compatível e registre os resultados sem incluir ROMs, saves, código gerado ou caminhos pessoais. Use mensagens Conventional Commits.

Os componentes obtidos na preparação mantêm as licenças de seus projetos de origem.
