# Token OIDC real do dashboard em dev — 14/12/2026

O [PR #60 do dashboard](https://github.com/vyracare/vyracare-app-dashboard-mfe/pull/60) foi integrado a `develop` no commit `534cce3b89dabea5fcb9b5671469b29607e6dea6`. A [execução 49325749829](https://github.com/vyracare/vyracare-app-dashboard-mfe/actions/runs/49325749829) concluiu com sucesso a verificação de assinatura e claims de um token GitHub real no environment `dev`, sem exibir o token. O teste usa o workflow reutilizável de verificação fixado por SHA e não assume role AWS.

O job de publicação do dashboard em dev da [execução 49325749459](https://github.com/vyracare/vyracare-app-dashboard-mfe/actions/runs/49325749459) concluiu com sucesso; no momento desta consulta a etapa posterior de release ainda aguardava execução. Isso não habilita Native Federation nem comprova teste funcional autenticado do dashboard implantado.

Este teste valida os claims do workflow específico de verificação, não os futuros workflows de upload ou promoção. Permanecem pendentes integração destes últimos, AssumeRoleWithWebIdentity real, permissões IAM combinadas, environments e claims de hml/prod, validação de retenção e rollback e Android. Uma consulta de leitura não encontrou role `vyracare-nf-oidc-pilot-*` existente na conta; nenhum recurso AWS foi criado ou alterado nesta etapa.

Após a consulta inicial, a execução de publicação terminou integralmente com sucesso. O remoteEntry do dashboard em dev respondeu a HEAD com HTTP 200 e Content-Type text/javascript. Isso não substitui validação funcional autenticada.
