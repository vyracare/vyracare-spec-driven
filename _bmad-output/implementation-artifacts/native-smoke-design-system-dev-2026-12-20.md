# Design System Dev e smoke atual dos bundles Native

**Data:** 20/12/2026

## Correção do Design System

O PR [#8](https://github.com/vyracare/vyracare-design-system/pull/8) tornou as entradas do `VcAvatarComponent` opcionais e nulas seguras. A validação do Design System e a publicação de estágio passaram no [workflow 50602272729](https://github.com/vyracare/vyracare-design-system/actions/runs/50602272729): Jest, build da biblioteca, Storybook e Playground, publicação imutável do pacote `2.2.0-dev.7.1`, distribuição Dev e invalidação/verificação HTTP 200.

- [Storybook Dev](https://d2pws2zjq41jau.cloudfront.net/dev/index.html)
- [Playground Dev](https://dvgk2zjit84dn.cloudfront.net/dev/index.html)

## Execução dos cinco bundles atuais

O workflow [50602680012](https://github.com/vyracare/vyracare-app-shell/actions/runs/50602680012) capturou os cinco HEADs atuais de `develop`, instalou `@vyracare/design-system@2.2.0-dev.7.1` no shell e nos cinco MFEs, compilou Native e Webpack e passou pela validação de proveniência e hashes dos bundles.

O smoke Chromium Native **falhou** ao abrir o Dashboard. O erro de avatar visto na execução anterior não se repetiu; resta um `NG0203` num chunk do remote em `localhost:4301`. A tela não apresentou o conteúdo do Dashboard esperado. Como o job falhou, o teste Webpack de navegador foi pulado e nenhum artifact foi enviado. Nenhum ambiente foi publicado por esse workflow.

A instrumentação anterior limitava cada diagnóstico a 800 caracteres. O PR [#164](https://github.com/vyracare/vyracare-app-shell/pull/164), aberto para a branch experimental, aumenta o limite para preservar a pilha completa na próxima execução. Até repetir o smoke com a pilha completa, a origem do `NG0203` permanece em investigação.

## Estado

- Design System Dev: publicação e páginas HTTP 200 comprovadas.
- Build Native e Webpack dos cinco MFEs: compilação e proveniência comprovadas.
- Smoke integrado Native: pendente por `NG0203`.
- Smoke Webpack integrado: não executado porque o Native falhou antes.
- HML e produção: não promovidos nesta execução.