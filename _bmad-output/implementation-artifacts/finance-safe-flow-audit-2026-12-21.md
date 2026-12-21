# Auditoria atual do fluxo financeiro seguro — 21/12/2026

Este registro substitui as observações anteriores deste arquivo que ficaram obsoletas após as promoções de idempotência. O checklist central mantém as atualizações cronológicas e aponta os itens operacionais ainda pendentes.

## Estado do código integrado

Fontes verificadas nas branches de produção em 21/12/2026:

- Finance MFE `main`: `87bacf390786a7fe4216bc59a7ca43a6cb84a495` (PRs [#108](https://github.com/vyracare/vyracare-app-finance-mfe/pull/108), [#109](https://github.com/vyracare/vyracare-app-finance-mfe/pull/109), [#110](https://github.com/vyracare/vyracare-app-finance-mfe/pull/110)).
- Finance API `main`: `583f8af515a769514a1f485f54307057059270c5` (PRs [#69](https://github.com/vyracare/vyracare-api-finance/pull/69), [#70](https://github.com/vyracare/vyracare-api-finance/pull/70), [#71](https://github.com/vyracare/vyracare-api-finance/pull/71)).

O cliente de lançamentos já possui um caminho seguro integrado. `FinanceService.createEntryAtomic` envia `Idempotency-Key`, e `lookupEntryOperation` consulta o recibo. `FinanceEntrySafeFlowService` retém a chave e a impressão digital do payload em armazenamento persistente; `PendingInvoiceStore` não grava o payload financeiro. O formulário bloqueia um segundo payload enquanto há uma operação sem resultado e oferece consulta da operação pendente. Se a consulta retorna 404, o estado permanece não resolvido, pois isso não prova que a gravação anterior deixou de ocorrer.

O armazenamento durável usa IndexedDB e Web Locks. A migração do registro antigo de `localStorage` preserva a cópia de origem até confirmar a cópia de destino. A suíte cobre destino indisponível, registro corrompido e conflito. O caminho seguro falha fechado quando IndexedDB, Web Locks, Web Crypto, tenant ou usuário não estão disponíveis.

Na API, `POST /api/finance/entries` aceita `Idempotency-Key` opcional. Com uma chave UUID válida, a API grava o lançamento e o recibo na mesma transação MongoDB. A repetição da mesma chave e do mesmo conteúdo devolve o lançamento existente; reutilizar a chave para outro conteúdo resulta em HTTP 409. O identificador do recibo é derivado do tenant e da chave; as leituras também filtram pelo tenant. `GET /api/finance/entries/operations/{operationId}` exige a política de gerenciamento e responde com `Cache-Control: no-store`.

Chamadas sem a chave mantêm compatibilidade com clientes antigos, mas não têm garantia de idempotência: uma repetição depois de perder a resposta pode criar outro lançamento. O cliente seguro precisa persistir e reenviar a mesma chave para obter a proteção.

## Flags e execução

| Configuração do MFE | local | Dev | HML | Prod |
| --- | --- | --- | --- | --- |
| `entrySafeCreation` | `false` | `false` | `false` | `false` |
| `invoiceSafeCreation` | `false` | `false` | `false` | `false` |
| `invoiceTenantPolicy` | `false` | `true` | `true` | `false` |

Os valores estão em `src/environments/environments*.ts`. Portanto, o suporte de idempotência de lançamentos foi publicado, mas a tela continua usando o fluxo legado até `entrySafeCreation` ser ativada. A API aceita a chave independentemente dessa flag do cliente. `invoiceTenantPolicy` só habilita a consulta à política da API; não é a configuração que exige V2 no servidor.

Na API, `FinanceOptions` define `RequireInvoiceClientV2` (default `false`) e `RequireInvoiceClientV2ForTenants` (default vazio); `appsettings.json` não substitui esses defaults. O workflow sintético de piloto configura o primeiro como `true` apenas durante o smoke isolado do gate. Não consultei a configuração efetiva em AWS nesta auditoria, então o estado server-side de V2 para Dev, HML e Prod não está comprovado aqui. Os valores de build do cliente acima também não devem ser usados para inferir a configuração do servidor.

As promoções da API foram concluídas pelos runs [Dev #50731299342](https://github.com/vyracare/vyracare-api-finance/actions/runs/50731299342), [HML #50734415930](https://github.com/vyracare/vyracare-api-finance/actions/runs/50734415930) e [Prod #50735534142](https://github.com/vyracare/vyracare-api-finance/actions/runs/50735534142). As promoções do MFE foram concluídas pelos runs [Dev #50733908051](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/50733908051), [HML #50734967637](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/50734967637) e [Prod #50736132343](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/50736132343). O CI de idempotência do cliente [#50733510235](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/50733510235) e o CI da API [#50731017718](https://github.com/vyracare/vyracare-api-finance/actions/runs/50731017718) terminaram com sucesso.

Os checks operacionais registrados no checklist incluem `remoteEntry` e health HTTP 200, endpoint protegido sem JWT HTTP 401 e CORS preflight HTTP 204 permitindo `idempotency-key`. O 401 sem credencial confirma a proteção da rota; não comprova criação, repetição, isolamento de tenant nem recuperação autenticada.

## Cobertura comprovada no código/CI

- Cliente: `finance-entry-operation-coordinator.spec.ts` cobre repetição com a mesma chave, payload divergente enquanto pendente, confirmação perdida, reconciliação sem nova gravação e resultado ainda não encontrado. `finance-entry-safe-flow.service.spec.ts` cobre armazenamento, reconciliação e falha fechada. `entry-form.component.spec.ts` cobre o caminho seguro condicionado à flag.
- Armazenamento: `invoice-indexeddb-storage.spec.ts` cobre durabilidade estrita e falhas de leitura/escrita. `invoice-storage-migration.spec.ts` cobre migração idempotente, conflito e retenção da cópia antiga quando o destino falha ou está corrompido.
- API: `FinanceServiceTests.cs` cobre replay, conflito de payload, fingerprint e recuperação de resposta perdida. `AtomicInvoiceRepositoryTests.cs` cobre lançamento/recibo atômicos, isolamento por tenant, rollback, retry e perda da resposta de commit com MongoDB sintético em replica set.

Esses testes unitários e de integração sintética não são um smoke autenticado contra o tenant real nem um teste Android.

## Limites que continuam pendentes

- Falta um JWT de teste válido, guardado como secret do ambiente, para executar em Dev o fluxo real MFE/API: criação, replay, payload diferente (409), tenant diferente, resposta perdida e reconciliação. Depois de evidência verde, a ativação deve avançar Dev → HML → Prod, com validação e reversão por etapa. Não há evidência de ativação da flag nesta auditoria.
- O recibo de idempotência não possui campo de expiração nem índice TTL no código atual. Não há política aprovada de retenção ou observabilidade que preserve a janela de retry sem registrar payload financeiro ou tokens. Evitar apagar recibos até definir e testar essa política.
- A auditoria de TTL limita-se ao modelo e repositório versionados; nenhum índice Mongo existente ou estado de banco foi inspecionado. A ausência de TTL no código não prova que não haja índice criado externamente.
- Não foram comprovados smoke autenticado em Android, recuperação em rede real ou rollback operacional do fluxo ativado.
- A compatibilidade com cliente antigo é mantida por chamadas sem `Idempotency-Key`; esse caminho continua sujeito a duplicidade após resposta perdida.

## Próximo passo seguro

Obter uma identidade de teste com claims de tenant e permissão de gerenciamento, armazenar seu JWT apenas em secret de GitHub e executar o smoke integrado sintético em Dev com a flag ainda desligada no restante dos ambientes. Só com resultado verificável decidir a ativação gradual e a política de retenção. Nenhum dado financeiro real foi lido ou alterado nesta auditoria.
