# Auditoria de versões Angular e Native Federation — 23/12/2026

## Pacotes estáveis observados

Consulta somente leitura ao registro npm público em 23/12/2026:

- Angular Core: `22.3.4`.
- Angular CLI, Build e SSR: `22.3.2`.
- Native Federation: `22.3.3`.

## Estado do branch `main`

- Shell e os cinco MFEs (Dashboard, Usuários, Perfil, Atendimentos e Financeiro) fixam no manifest e lockfile Angular Core `22.3.4`, CLI `22.3.2` e Native Federation `22.3.2`. Portanto, Angular está no release estável atual; Native Federation está um patch atrás.
- Design System fixa Angular Core/Compiler `22.3.4` e CLI `22.3.2`.
- `templates-angular` fixa Core, CLI e Build `22.3.0`; precisa acompanhar as versões estáveis atuais e servir como base Native Federation.
- Os seis MFEs ainda mantêm `@angular-architects/module-federation` `22.0.0` além de Native Federation. Os publishers atuais fazem build dual Webpack/Native durante a transição. Não tratar a migração como concluída: produção Native segue bloqueada e o caminho HML não promove o mesmo digest validado em Dev.

## Pendências

- [ ] Atualizar Native Federation nos seis MFEs de `22.3.2` para `22.3.3` e confirmar compatibilidade do orchestrator.
- [ ] Atualizar `templates-angular` para Angular Core `22.3.4`, CLI/Build/SSR `22.3.2` e configurar Native Federation, com Webpack removido ou mantido somente se houver requisito de transição documentado.
- [ ] Revalidar lockfiles, builds, testes e os seis remotes após as atualizações. Os checks hospedados não iniciam enquanto a conta GitHub Actions permanecer bloqueada por billing.
- [ ] Documentar o ponto e a ordem em que o output Webpack deixa de ser publicado depois de a cadeia Dev → HML → produção Native estar aprovada.

O registro npm público apontou os versions acima. Esta auditoria não instalou pacotes, modificou lockfiles nem publicou artefatos.
