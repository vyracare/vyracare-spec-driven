# Finance API: promoção e leitura de estado do gate — 22/12/2026

## Evidência coletada

Esta verificação usou metadados públicos do GitHub, uma consulta AWS somente de leitura e pedidos HTTP sem credenciais. Não foram enviados dados de negócio, credenciais ou escritas financeiras.

### PRs e esteiras

- A PR de infraestrutura [#50](https://github.com/vyracare/vyracare-infra-pipes-dot-net/pull/50) está integrada (`29956dbd14aa9f22dd66362f9882ee705ec5a6a9`). A PR da API [#76](https://github.com/vyracare/vyracare-api-finance/pull/76) está integrada (`bdd3aed7694fa30db78abb4959bf7fe2f204581b`) e sua esteira [#51065128315](https://github.com/vyracare/vyracare-api-finance/actions/runs/51065128315) publicou em produção com sucesso.
- A correção de CORS da API [#77](https://github.com/vyracare/vyracare-api-finance/pull/77) está integrada (`1e7e9b8ab9ef201bad95848a637f318206f96288`). Os checks de validação [#51065917518](https://github.com/vyracare/vyracare-api-finance/actions/runs/51065917518) passaram; o push em `main` acionou a publicação [#51066092905](https://github.com/vyracare/vyracare-api-finance/actions/runs/51066092905), que terminou com sucesso. Portanto, esta correção já chegou a produção pelo fluxo automático de `main`.
- O dispatcher ativo é `deploy-api-dev-hml-fresh.yml` (`Deploy one managed .NET API to Dev or HML`). A tentativa de pairing inválido [#51063206377](https://github.com/vyracare/vyracare-infra-pipes-dot-net/actions/runs/51063206377) falhou na validação; os jobs de deploy foram ignorados. As execuções de Dev [#51063328914](https://github.com/vyracare/vyracare-infra-pipes-dot-net/actions/runs/51063328914) e HML [#51064259607](https://github.com/vyracare/vyracare-infra-pipes-dot-net/actions/runs/51064259607) terminaram com sucesso. A evidência do dispatcher confirma a execução das esteiras e dos applies, não os fluxos financeiros autenticados.

### Estado implantado e preflight

- Leitura do alias `live` e do runtime das Lambdas financeiras: Dev v40, HML v47 e produção v18; as três funções reportam runtime `dotnet10`.
- A inspeção de nomes de variáveis de ambiente das três versões não encontrou configuração de `RequireEntryClientV2`, `RequireEntryClientV2ForTenants` ou `PauseEntryCreationForTenants`. No código publicado, o booleano tem valor padrão `false` e as listas têm valor padrão vazio. Nenhum tenant foi incluído ou exibido. Assim, o gate de cliente V2 não está ativado por configuração nessas versões.
- O `OPTIONS /api/finance/entries`, solicitando `content-type`, `idempotency-key` e `x-finance-entry-client-version`, respondeu HTTP 204 nos três ambientes. Em cada caso, `Access-Control-Allow-Origin` coincidiu com a origem shell do mesmo ambiente e os dois headers de criação foram permitidos.
- `GET /api/finance/entries/creation-policy` sem sessão respondeu HTTP 401 nos três ambientes. Isso confirma que a rota está protegida; não valida membership, permissão, resposta autenticada nem o estado de uma empresa específica.

### Testes e limites

- A suíte local da revisão de API `1e7e9b8` terminou com exit code 0: 45 aprovados e 8 ignorados. Foi executada sem `SYNTHETIC_MONGO_URI`, então os testes que exigem uma réplica Mongo descartável não foram executados. A máquina tem SDK 10.0.301 instalado, enquanto o repositório fixa 10.0.405; por isso, este resultado é evidência local limitada, e a validação remota da PR #77 continua sendo a evidência de CI da mudança CORS.
- O ensaio de integração sintética anterior [#50962006157](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/50962006157) passou nos jobs de armazenamento, operação e integração com Mongo descartável. Ele não substitui um smoke autenticado da revisão atual da API, nem prova o caminho completo de `entries` em AWS.

## Pendências de fechamento

- Executar smoke autenticado, com tenant sintético isolado, da revisão publicada em Dev e depois HML: leitura de política e criação V2, replay idempotente, conflito de payload e consulta da operação após resposta perdida. Não usar dados reais de cliente.
- Demonstrar a compatibilidade do cliente antigo e do V2 em Web e WebView Android com a mesma revisão de API, incluindo indisponibilidade/corrupção do IndexedDB cifrado e recuperação sem duplicar lançamentos. Não ativar o gate antes dessa evidência.
- Confirmar autorização e isolamento entre tenants em testes autenticados; preflight, 401 sem sessão e testes unitários não são prova suficiente.
- Demonstrar rollback da API e do cliente com versão antiga e nova, preservando operações pendentes. A publicação bem-sucedida não é evidência de rollback.
- Depois dos critérios acima, validar a sequência Dev → HML → produção. Produção já recebeu a API pela publicação automática da PR #77; não há aqui nova promoção ou escrita em produção.
