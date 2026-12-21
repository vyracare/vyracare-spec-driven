# Barreira de versão para lançamentos financeiros — 21/12/2026

## Estado atual

A implementação do bloqueio de clientes antigos para `POST /api/finance/entries` foi integrada pelo [PR #74 da API financeira](https://github.com/vyracare/vyracare-api-finance/pull/74) em `develop` no merge `05a05ad1`. O PR #73, que apontava para `main` e poderia acionar Prod, foi fechado como substituído; não foi integrado. A infraestrutura necessária está no [PR #46](https://github.com/vyracare/vyracare-infra-pipes-dot-net/pull/46), já integrado em `main`.

O PR #74 implementa: pausa de escrita por tenant com HTTP 503; requisito V2 por tenant com HTTP 426 antes de qualquer gravação; exigência de chave idempotente UUID para cliente V2; endpoint de política sem cache; e o cabeçalho `X-Finance-Entry-Client-Version` no CORS dos callers de ambiente. Com as opções padrão (`RequireEntryClientV2=false` e listas de tenants vazias), os clientes antigos continuam compatíveis. Os valores efetivos das GitHub Variables consumidas no deploy não foram verificados; não há nesta auditoria evidência de ativação de tenant.

O [PR #112 do MFE financeiro](https://github.com/vyracare/vyracare-app-finance-mfe/pull/112) foi integrado em `develop` no merge `2b042342` em 21/12/2026 às 22:19 UTC. O workflow [#50913012314](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/50913012314) publicou o bundle em Dev; build, validação do artefato, upload, troca de origem e invalidação de cache passaram. O código V2 está no bundle Dev, porém `entrySafeCreation`, `entryTenantPolicy` e `financePendingEncryptedStorage` continuam desligados. O fluxo seguro do MFE está desativado; o estado efetivo da barreira no Lambda ainda não foi consultado.

O workflow [#50914062785](https://github.com/vyracare/vyracare-api-finance/actions/runs/50914062785) publicou a API em Dev com Terraform Apply e atualização da versão/alias concluídos; as etapas .NET 11 foram ignoradas. Uma leitura somente da configuração da Lambda Dev confirmou `Finance__RequireEntryClientV2` ausente (default `false`) e listas de tenants de requisito e pausa vazias (0 itens cada). Nenhum valor de tenant foi exposto ou alterado. Revalidar a configuração antes de qualquer ativação futura.

No API Gateway Dev `mspd7uj8ne`, um `GET /api/finance/entries/creation-policy` sem autenticação respondeu HTTP 401, como esperado para a rota protegida. O preflight CORS (`OPTIONS`) para a origem do shell Dev `https://dnhcnj7sdnfel.cloudfront.net` respondeu 204 e permitiu `x-finance-entry-client-version` e `idempotency-key`. Isso confirma somente deploy e CORS; não é smoke autenticado nem valida escrita ou recuperação.

## Contrato e configuração

- `Finance__RequireEntryClientV2`: requisito global; `false` por padrão.
- `Finance__RequireEntryClientV2ForTenants`: tenants que exigem cliente V2; vazio por padrão.
- `Finance__PauseEntryCreationForTenants`: tenants com pausa emergencial; vazio por padrão, HTTP 503 quando inscrito.
- `GET /api/finance/entries/creation-policy`: retorna `requiresClientV2` e `creationPaused` para o tenant autenticado, sem cache.
- Um cliente V2 envia `X-Finance-Entry-Client-Version: 2` e um UUID estável em `Idempotency-Key`. Se V2 for exigido, versões antigas recebem HTTP 426 antes da escrita; a versão 2 sem chave recebe HTTP 400.
- A correspondência dos IDs de tenant é exata e diferencia maiúsculas de minúsculas. Política e escrita exigem permissão financeira de gerenciamento.

`pr-to-develop.yml` executa CI e abre PR para `develop`; ele não publica Dev. A integração na branch `develop` aciona `pr-to-release.yml`, que usa o workflow reutilizável da infra em `@main`, recebe as variáveis Dev e libera o cabeçalho V2 no CORS. A API Dev foi publicada pelo run #50914062785. Promoções para HML e Prod ocorrem em etapas posteriores; nenhum deploy de HML ou Prod foi realizado nesta validação.

## Validação registrada

- [PR #74 / run de CI #50913250388](https://github.com/vyracare/vyracare-api-finance/actions/runs/50913250388): testes .NET e build passaram; o job criou o PR para `develop`. Nenhum deploy ocorreu nesse run.
- [Deploy API Dev #50914062785](https://github.com/vyracare/vyracare-api-finance/actions/runs/50914062785): Terraform Apply, publish de versão Lambda e atualização do alias passaram. A verificação sem autenticação retornou 401; o preflight CORS da origem do shell Dev retornou 204 com os dois headers V2 permitidos.
- [Piloto isolado #50913548877](https://github.com/vyracare/vyracare-api-finance/actions/runs/50913548877): os jobs de testes, transação com Mongo descartável, build e pacote passaram. É evidência sintética de API e transação; não chamou a API AWS nem publicou em Dev.
- Leitura read-only da configuração da Lambda Finance Dev: requisito global ausente e, portanto, default `false`; listas de tenants que exigem V2 e de pausa vazias (0 itens cada). Nenhum valor foi exibido ou alterado.
- `dotnet build` local da API e do projeto de testes passou com zero avisos e zero erros. A execução local do xUnit foi bloqueada pelo Windows Application Control (0x800711C7) ao carregar a assembly; o job de testes do GitHub Actions passou.
- MFE PR #112 foi integrado em `develop`; o publish de Dev #50913012314 passou. Nenhum fluxo integrado autenticado cliente/API com gates ativados foi executado.
- Nenhum valor de gate foi alterado por esta tarefa. No momento da leitura, o gate Dev estava efetivamente desligado; revalidar antes de qualquer ativação por tenant.

## Sequência de implantação e ativação

1. [Concluído] Integrar o PR #74 em `develop` e publicar a API em Dev pelo run #50914062785. Leitura read-only confirmou default false e listas vazias; o preflight CORS passou e a rota sem token retornou 401.
2. Validar com login em Dev o endpoint de política, permissões e gravações V1/V2 com chaves idempotentes. O bundle MFE V2 já está em Dev, mas ainda não há prova de fluxo cliente/API autenticado.
3. Em tenant sintético, validar login, cliente antigo e V2, escrita, replay, conflito de payload, perda de resposta, confirmação incerta e recuperação por IndexedDB criptografado. Também validar migração/corrupção e barreira antes de habilitar um gate por tenant.
4. Só após evidência integrada aprovada, considerar um piloto controlado em Dev. A pausa deve continuar disponível e o rollback deve manter o cliente compatível com V2.
5. Repetir validações em HML após a promoção sequencial. Promover para Prod somente após HML, aprovação independente, variáveis verificadas e rollback documentado.

## Rollback seguro

- Para interromper criação, configurar a pausa do tenant, que responde 503 a todos os escritores. Preservar o gate V2 enquanto a pausa estiver ativa.
- Preservar a chave da operação até a API confirmar o resultado. Um `404` na consulta não prova que uma escrita anterior não possa confirmar; não gerar outra chave nesse estado.
- Depois que IndexedDB versão 2 tiver sido aberto, não fazer rollback para um cliente antigo que só aceita o esquema v1. Reverter para uma compilação compatível com V2 ou usar procedimento de migração/recuperação testado.
- Nenhuma ativação, promoção ou alteração de tenant deve acontecer automaticamente entre Dev, HML e Prod.

## Pendências

- Revalidar o estado do gate no Lambda antes de qualquer ativação; na leitura atual o global estava ausente/default false e as duas listas estavam vazias. O deploy API #50914062785 e o preflight CORS passaram.
- Executar teste autenticado MFE/API real em Dev com falhas parciais, perda de confirmação, cliente antigo e novo, IndexedDB criptografado, recuperação e rollback.
- Validar o cabeçalho CORS e a recuperação em Android WebView.
- Manter os gates desligados até essas evidências. HML e Prod ainda não foram validados para este contrato; seguir Dev → HML → Prod.
