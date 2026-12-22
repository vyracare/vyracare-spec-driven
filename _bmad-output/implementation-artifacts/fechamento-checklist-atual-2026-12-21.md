# Checklist atual de fechamento — 21/12/2026

Este registro substitui as listas anteriores quando houver conflito. Os estados abaixo refletem a revalidação desta interação; smoke sintético, GET público e build não são tratados como prova de autorização ou operação real.

## Concluído nesta interação

- [x] Conferido o índice ativo de Dev, HML e produção pelo workflow AWS OIDC de verificação: [Dev #50949276378](https://github.com/vyracare/vyracare-infra-pipes-angular/actions/runs/50949276378), [HML #50949396468](https://github.com/vyracare/vyracare-infra-pipes-angular/actions/runs/50949396468) e [produção #50949550934](https://github.com/vyracare/vyracare-infra-pipes-angular/actions/runs/50949550934).
- [x] Restaurado o shell Native em Dev com artefato versionado e protegido: [release #50949719077](https://github.com/vyracare/vyracare-infra-pipes-angular/actions/runs/50949719077).
- [x] Restaurado o shell Native em HML, depois de Dev: [release #50949990178](https://github.com/vyracare/vyracare-infra-pipes-angular/actions/runs/50949990178).
- [x] Confirmados os shells Native ativos nos três ambientes. `/`, `/login` e `/dashboard` responderam HTTP 200. Os índices observados após a promoção são Dev `8b510631d9e0aba432a2a53c1f76631bb0ee44b8bb5d039005c35d541ef80fcc`, HML `8d86bd20a576c50dfba45edca2f624ff46ab2a1d79db423ffd2ba50ffec937f0` e produção `1942e28772e24bda74f8889bf817e0b383ba4912ed47161edb8198f45cedcd85`.
- [x] Confirmada a integridade dos artefatos de Dev/HML usados nos smokes Android autenticados; os runs [Dev #50939408047](https://github.com/vyracare/vyracare-app-mobile/actions/runs/50939408047) e [HML #50943918680](https://github.com/vyracare/vyracare-app-mobile/actions/runs/50943918680) passaram.
- [x] Revalidada a disponibilidade dos 15 ponteiros Native dos cinco MFEs nos três ambientes pelo [audit #50947578315](https://github.com/vyracare/vyracare-infra-pipes-angular/actions/runs/50947578315). Os manifests e os entrypoints `./Routes` estavam presentes.
- [x] Criado e enviado o [PR mobile #40](https://github.com/vyracare/vyracare-app-mobile/pull/40) para adicionar smoke Android autenticado em produção. O `npm run check` local passou: 18 testes do app, 5 testes de diagnóstico WebView e validação da configuração. O Mobile CI [run #50951120914](https://github.com/vyracare/vyracare-app-mobile/actions/runs/50951120914) também passou nos jobs contract, Android e iOS.

## Checklist de fechamento

### Financeiro

- [ ] Revisar e integrar o [PR #115](https://github.com/vyracare/vyracare-app-finance-mfe/pull/115). Os checks estão verdes, mas a mudança preserva compatibilidade de armazenamento e ainda não prova recuperação real autenticada.
- [ ] Executar em Dev o fluxo cliente/API com IndexedDB cifrado, cliente antigo, falha parcial, resposta perdida, retry idempotente, reconciliação e isolamento de tenant.
- [ ] Validar recuperação de armazenamento corrompido e rollback com a versão anterior do cliente; manter as flags desligadas até a evidência passar.
- [ ] Validar CORS e permissões com sessão real em Dev e Android; depois repetir em HML e produção.
- [ ] Promover em ordem Dev → HML → produção e conferir os dados/aliases após cada etapa.

### Native Federation e Angular

- [x] O shell Native está ativo em Dev, HML e produção após as releases acima.
- [x] Os cinco remotes publicam ponteiros Native nos três ambientes e expõem `./Routes`.
- [ ] Integrar smoke Android autenticado em produção pelo [PR mobile #40](https://github.com/vyracare/vyracare-app-mobile/pull/40), depois executar com o secret `NATIVE_PRODUCTION_TEST_JWT`. O smoke de produção existente [#50283155253](https://github.com/vyracare/vyracare-app-mobile/actions/runs/50283155253) foi executado em branch experimental e não fez preflight autenticado.
- [ ] Migrar os builders e as esteiras padrão dos cinco MFEs para Native Federation. O shell ainda tem `build` padrão com builder Webpack, e `publish.yml` chama o `cd-angular.yml` convencional. Essa esteira substituiu os índices Native de Dev/HML por bundles Webpack antes da restauração atual; sem correção, um próximo deploy convencional pode repetir a regressão.
- [ ] Criar uma entrega Native automática por artefato imutável para cada MFE e bloquear releases Webpack que possam sobrescrever o destino Native. Validar retenção, cache, segurança e rollback.
- [ ] Executar smoke web autenticado e Android nas versões efetivamente integradas, em Dev → HML → produção.
- [ ] Equalizar a versão Angular dos cinco MFEs. A auditoria observou Angular `22.3.4` em Dev e `22.3.0` em HML/produção.

### .NET 11

- [ ] Provisionar o piloto isolado de uma API .NET 11. A consulta atual não encontrou a Lambda `vyracare-dotnet11-pilot-dev`; as APIs gerenciadas existentes continuam em `dotnet10`.
- [ ] Resolver a permissão IAM mínima para provisionar e observar o piloto. A identidade local recebeu `AccessDenied` para `ssm:DescribeParameters`; nenhum valor secreto foi lido ou alterado.
- [ ] Integrar o caminho de deploy do runtime customizado com OIDC, Terraform remoto com locking, artefato imutável, SSM SecureString/KMS e rollback.
- [ ] Validar runtime, autorização, tenant, integrações, logs/metrics e falhas no piloto real; só depois avaliar as outras cinco APIs.
- [ ] Promover uma API de cada vez em Dev → HML → produção e confirmar runtime/alias de todas as seis APIs.

### Tenants, usuários e convites

- [ ] Repetir com contas de teste não produtivas em cada ambiente: convite, aceite, membership ativa, emissão de JWT novo, autorização, isolamento e tratamento de falha parcial.
- [ ] Confirmar a paridade de empresas, memberships e perfis autorizados sem copiar contas de teste ou segredos de HML para produção.

### CORS de produção

- [ ] Substituir as origens wildcard observadas em cinco APIs de produção por origens explícitas do shell web e do Android (`https://localhost`), validar preflight/headers e promover após Dev → HML.
- [ ] Revalidar autorização e chamadas do app Android após a restrição; só depois aplicar em produção.

### Governança GitHub e IAM

- [ ] Ativar um plano GitHub que permita revisão obrigatória em repositórios privados; a organização atual tem apenas `lenin123` e a API de rulesets retornou 403 no plano atual.
- [ ] Adicionar um revisor independente e configurar uma aprovação obrigatória nos oito repositórios. `lenin123` não pode aprovar a própria PR; se necessário, tratar bypass administrativo como exceção separada e auditada.
- [ ] Verificar as regras via API e uma PR de teste. Não remover checks nem contornar a revisão.
- [ ] Obter auditoria independente de CloudTrail/Access Analyzer e confirmar findings IAM; o usuário AWS local atual não tem as permissões de leitura necessárias.

## Pendências de governança desta entrega

- [ ] O [PR de documentação #275](https://github.com/vyracare/vyracare-spec-driven/pull/275) está aberto; precisa de revisão independente antes do merge.
- [ ] O [PR mobile #40](https://github.com/vyracare/vyracare-app-mobile/pull/40) está aberto com CI verde. Precisa de revisão/integração antes de executar o smoke autenticado de produção.
- [ ] Atualizar a lista novamente depois de cada evidência de execução e promoção; não marcar o projeto como fechado enquanto os itens acima seguirem pendentes.

Apple/TestFlight permanece adiado, conforme decisão anterior.
