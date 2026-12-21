# Idempotência de lançamentos financeiros — 21/12/2026

## Estado verificado — 02:35 BRT

### API Finance

- PR [#69](https://github.com/vyracare/vyracare-api-finance/pull/69) integrado em `develop` (`fdd9167`); API publicada em Dev pelo [run #50731299342](https://github.com/vyracare/vyracare-api-finance/actions/runs/50731299342).
- PR [#70](https://github.com/vyracare/vyracare-api-finance/pull/70) integrado ao branch de release (`ef95d36`); CI e deploy HML passaram no [run #50734415930](https://github.com/vyracare/vyracare-api-finance/actions/runs/50734415930).
- PR [#71](https://github.com/vyracare/vyracare-api-finance/pull/71) integrado em `main` (`583f8af`); publicação Prod passou no [run #50735534142](https://github.com/vyracare/vyracare-api-finance/actions/runs/50735534142).
- Os seis checks HTTP 200/401/204 foram repetidos conforme o ambiente: health 200, rota protegida sem JWT 401, preflight 204 permitindo a origem e o header `idempotency-key`.
- O runtime publicado continuou .NET 10. Os passos candidatos a .NET 11 foram ignorados por ausência da role de piloto; não contar esta release como piloto .NET 11.

### Cliente Finance

- A branch `develop` foi iniciada no baseline de produção `6fa1dc6`; o PR [#108](https://github.com/vyracare/vyracare-app-finance-mfe/pull/108), commit `f3f05ba`, passou build e testes no [run #50733510235](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/50733510235) e integrou em `develop` (`09b4825`). A cobertura inicial falhou em 77,15%; testes de capability e recuperação foram adicionados, e o CI final passou.
- Dev publicou pelo [run #50733908051](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/50733908051). O remote Finance Dev `d3o6c5c7jpe5f0.cloudfront.net/remoteEntry.js` respondeu HTTP 200.
- PR [#109](https://github.com/vyracare/vyracare-app-finance-mfe/pull/109) integrou no release (`280d2a4`); build/testes e deploy HML passaram no [run #50734967637](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/50734967637). O remote Finance HML `dfbztyfkhd77y.cloudfront.net/remoteEntry.js` respondeu 200.
- PR [#110](https://github.com/vyracare/vyracare-app-finance-mfe/pull/110) integrou em `main` (`87bacf3`); deploy Prod passou no [run #50736132343](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/50736132343). O remote Finance Prod `d13ueuillnqp0s.cloudfront.net/remoteEntry.js` respondeu 200 e corresponde ao domínio configurado pelo shell.

## Contrato da API

- `POST /api/finance/entries` aceita `Idempotency-Key` opcional no formato UUID.
- Com a chave, a API calcula um fingerprint canônico e grava o lançamento e o recibo na mesma transação MongoDB.
- Repetir a chave e o mesmo payload retorna o lançamento existente. Reutilizar a chave com payload diferente retorna HTTP 409. A chave é isolada por tenant.
- `GET /api/finance/entries/operations/{operationId}` consulta o resultado e envia `Cache-Control: no-store`.
- Chamadas sem a chave continuam compatíveis com clientes antigos, mas ainda podem duplicar uma escrita repetida após perda de resposta. O novo fluxo seguro só vale para clientes que persistem e reenviam a chave.
- O recibo armazena tenant, fingerprint e ID do lançamento; não duplica descrição, valor ou outros dados financeiros.

## Limites e pendências

- `entrySafeCreation` permanece `false` em Dev, HML e Prod. O caminho novo do cliente e o endpoint foram implantados, porém a escrita da UI ainda usa o comportamento legado até passar validação autenticada.
- Não houve smoke autenticado de cliente/API em nenhum ambiente. As respostas 401 sem JWT provam que a proteção está ativa, não que criação/retry/reconciliação funcionem com usuário.
- [ ] Configurar uma conta JWT de teste como secret de workflow sem enviar o token pelo chat. Validar em Dev criação, mesma chave, payload divergente (409), tenant diferente, resposta perdida, recuperação, IndexedDB indisponível/corrompido e falha parcial.
- [ ] Depois do smoke Dev, ativar a flag em Dev, repetir smoke, e então fazer HML e Prod gradualmente, com teste e rollback em cada etapa.
- [ ] Definir retenção dos recibos e observabilidade sem payload financeiro ou tokens; registrar política de compatibilidade com clientes antigos e rollback.
- [ ] Completar os smokes Android autenticados de Native Federation; cadastrar `NATIVE_DEV_TEST_EMAIL`/`NATIVE_DEV_TEST_PASSWORD` e `NATIVE_HML_TEST_EMAIL`/`NATIVE_HML_TEST_PASSWORD` nos environments correspondentes. Os JWT atuais ficam como fallback; o Dev expirou na run #50763074640.

Não houve migração nem alteração de registros financeiros de negócio nesta release. O teste v1→v2 usa somente uma base IndexedDB sintética no Chromium; não migrou dados reais. Os deploys anteriores foram aditivos e preservaram clientes antigos.

### Armazenamento cifrado de operações pendentes — PR #111

- Commit `b5a82f1836af3b54a19ab9d81ae6522b0ce0c480` adiciona cobertura no Chromium que semeia um banco v1 com o adaptador legado, confirma operação legada em texto e ausência de store `keys`, abre o adaptador v2 e verifica criação de chave e regravação cifrada.
- `operation-store` e `browser-store` passaram no [run #50766646633](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/50766646633), em Node 26.15.1. O PR permanece aberto, sem deploy e com `financePendingEncryptedStorage` desligada.
- A validação ainda não comprova compatibilidade de clientes antigos após downgrade, restauração/rollback de dados v2, integração autenticada com a API, isolamento real entre tenants ou falha/confirmação perdida. O build Angular/Jest aguarda workflow de CI com acesso autorizado ao CodeArtifact; não foi alterada a trust OIDC.
