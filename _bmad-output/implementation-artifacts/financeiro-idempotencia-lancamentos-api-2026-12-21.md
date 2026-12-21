# Idempotência de lançamentos financeiros — 21/12/2026

## Estado verificado — 02:10 BRT

- API Finance: PR [#69](https://github.com/vyracare/vyracare-api-finance/pull/69) integrado em `develop`, merge commit `fdd9167`.
- O [workflow pós-merge #50731299342](https://github.com/vyracare/vyracare-api-finance/actions/runs/50731299342) concluiu CI e publicação em Dev. A função publicada ainda usa runtime gerenciado .NET 10; os passos candidatos a .NET 11 foram ignorados.
- Dev: `GET /health` retornou 200; endpoints protegidos sem JWT retornaram 401; preflight CORS para `https://dnhcnj7sdnfel.cloudfront.net` retornou 204 e permitiu `authorization, content-type, idempotency-key`.
- A promoção da API para HML está representada pelo [PR #70](https://github.com/vyracare/vyracare-api-finance/pull/70), ainda aberta. Nenhuma promoção HML/Prod deste novo fluxo foi feita.
- MFE Finance: branch `develop` foi criada a partir do baseline de produção `6fa1dc6` e publicada em Dev no [workflow #50731479185](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/50731479185). Isso publicou somente o código anterior ao fluxo de idempotência.
- A implementação do cliente está no commit `f3f05ba`, branch `feature/finance-entry-idempotency-20261221`. O run anterior [#50733048895](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/50733048895) compilou com sucesso e executou 71 testes, mas falhou porque o coverage de branches ficou em 77,15% (limite global 80%). Foram adicionados testes de capabilities e recuperação; o novo [workflow #50733510235](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/50733510235) aguarda execução.
- `entrySafeCreation` permanece `false` em Dev, HML e Prod. A alteração não deve ser ativada até que cliente e API passem o smoke autenticado e a reconciliação de uma confirmação perdida em Dev.

## Contrato da API

- `POST /api/finance/entries` aceita `Idempotency-Key` opcional no formato UUID.
- Com a chave, a API calcula um fingerprint canônico e grava o lançamento e o recibo na mesma transação MongoDB.
- Repetir chave e payload retorna o lançamento existente. Reutilizar a chave com payload diferente retorna HTTP 409. A chave é isolada por tenant.
- `GET /api/finance/entries/operations/{operationId}` consulta o resultado e envia `Cache-Control: no-store`.
- Chamadas antigas sem a chave continuam no caminho legado e ainda podem duplicar uma escrita repetida após perda de resposta. O fluxo seguro só vale para clientes que persistem e reenviam a chave.
- O recibo armazena tenant, fingerprint e ID do lançamento; não duplica descrição, valor nem outros dados financeiros.

## Evidências e limites

- No PR #69, os testes de repetição, conflito, isolamento por tenant, rollback e retry/reconciliação após resposta HTTP perdida passaram no CI com MongoDB replica set descartável. O pacote gerenciado e CI .NET também passaram. A perda da resposta do próprio commit Mongo depende do proxy local dedicado e permanece ignorada no CI.
- O smoke sem credenciais prova apenas disponibilidade, proteção de acesso e CORS. Ele não prova criação, replay, conflito, isolamento de tenant nem reconciliação autenticada.
- A validação local do xUnit compilou, mas o Windows Application Control bloqueou o carregamento da DLL pelo runner; a evidência executável válida é o CI remoto.
- A identidade AWS local conseguiu consultar a identidade; não foi usada para alterar IAM. Não há alteração de dados financeiros registrada neste passe.

## Pendências

- [ ] Concluir os checks do MFE no PR criado pelo workflow `PR TO DEVELOP`; não integrar antes do CI da revisão `f3f05ba` passar.
- [ ] Com MFE e API em Dev, validar com conta de teste: criação, repetição da mesma chave, payload divergente (409), tenant diferente, confirmação perdida, reconciliação e armazenamento local corrompido/indisponível.
- [ ] Obter/configurar JWT de teste sem publicá-lo no chat; autenticação é necessária para o smoke ponta a ponta. Manter os JWTs como secrets de GitHub.
- [ ] Definir retenção operacional dos recibos e observabilidade sem payload financeiro ou tokens; validar compatibilidade de versões antigas, recuperação e rollback.
- [ ] Só após Dev passar, promover API e MFE em ordem Dev → HML → Prod; repetir smokes e rollback em cada ambiente.
- [ ] Ativar `entrySafeCreation` gradualmente, começando em Dev, somente após as validações autenticadas; hoje permanece desligado em todos os ambientes.

## Smoke autenticado Android

Cadastre `NATIVE_DEV_TEST_JWT` e `NATIVE_HML_TEST_JWT` como environment secrets no repositório `vyracare-app-mobile`, nos environments `native-dev-webview` e `native-hml-webview`. Insira JWTs de contas de teste correspondentes diretamente no GitHub. Não envie os valores pelo chat nem os versione. O smoke Android continua pendente até os secrets existirem e o workflow concluir as chamadas autenticadas.
