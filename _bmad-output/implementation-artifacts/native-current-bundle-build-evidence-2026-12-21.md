# Build Native atual com cinco remotes — 21/12/2026

## Resultado

O workflow [#50773427902](https://github.com/vyracare/vyracare-app-shell/actions/runs/50773427902) foi executado manualmente na branch `experiment/native-five-remote-ci` com `plan_dual_release=false` e `upload_artifact=true`. O run terminou com sucesso.

- A captura das refs fonte passou; os cinco MFEs foram verificados e compilados.
- Passou o teste do carregador Native/fallback Webpack, o build do shell para o smoke isolado, a verificação de proveniência e hashes por arquivo e o Chromium smoke dos cinco bundles Native.
- Artifact privado: ID `17426008085`, nome `native-five-current-sources-50773427902`, digest `sha256:b267db4c01a93e02e6ca4dab1c2efabc33e8e3ec9e73665326558165bcf59cc1`, expira em 20/01/2027.
- `package-tests` foi pulado porque o evento foi `workflow_dispatch`; os checks de PR #191 são evidência separada.
- O workflow não promoveu a AWS nem mudou o runtime servido. Só compilou e armazenou um artifact do GitHub. `plan_dual_release=false` também significa que a validação de pacote duplo Webpack não foi executada neste run.

## Alcance

Este resultado fecha a compilação empacotada e o smoke Chromium local dos cinco Native bundles a partir das refs capturadas. Ainda falta ligar esses bundles ao shell nos branches padrão, publicar em Dev, fazer smoke autenticado (incluindo Android) e, após sucesso, seguir Dev → HML → produção com rollback operacional. A promoção de pilotos antigos nas três regiões não substitui a publicação deste artifact atual.
