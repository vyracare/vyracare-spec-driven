# Barreira de versão para lançamentos financeiros — 21/12/2026

## Estado

O PR [#73 da API financeira](https://github.com/vyracare/vyracare-api-finance/pull/73) adiciona uma barreira versionada para o endpoint `POST /api/finance/entries`. O PR está aberto e não foi integrado nem publicado. Nenhuma variável de ambiente foi alterada. O suporte de configuração na esteira reutilizável está proposto no [PR #46 da infraestrutura .NET](https://github.com/vyracare/vyracare-infra-pipes-dot-net/pull/46); os chamadores da API e o cabeçalho CORS correspondente estão incluídos no PR #73.

A mudança mantém compatibilidade enquanto os novos controles estiverem desligados. Quando a barreira estiver ativa para um tenant, clientes sem o cabeçalho `X-Finance-Entry-Client-Version: 2` recebem HTTP 426 antes de qualquer escrita. Um cliente que declare versão 2 precisa também enviar uma chave UUID estável em `Idempotency-Key`; sem chave, recebe HTTP 400.

A PR #73 ainda está direcionada a `main`; o merge direto nesse destino aciona a publicação de Prod. Para respeitar Dev → HML → Prod, integrar primeiro a PR de infraestrutura #46, retargetar a mudança da API a `develop` depois de confirmar mergeabilidade e checks, e promover por `develop` → Dev, `release/**` → HML, e somente então `main` → Prod.

## Controles da API

- `Finance__RequireEntryClientV2`: requisito global; o padrão é `false`.
- `Finance__RequireEntryClientV2ForTenants`: lista explícita de IDs de tenant que exigem V2; vazia por padrão.
- `Finance__PauseEntryCreationForTenants`: pausa emergencial por tenant; vazia por padrão e responde HTTP 503.
- `GET /api/finance/entries/creation-policy`: informa `requiresClientV2` e `creationPaused` para o tenant autenticado; resposta sem cache.

A correspondência dos IDs de tenant é exata e diferencia maiúsculas de minúsculas. A descoberta de política e a escrita exigem a permissão financeira de gerenciamento.

## Contrato do cliente

O [PR #112 do MFE financeiro](https://github.com/vyracare/vyracare-app-finance-mfe/pull/112) adiciona `X-Finance-Entry-Client-Version: 2`, mantém uma chave idempotente, consulta `entries/creation-policy` com cache desativado e falha fechado se V2 for exigido sem armazenamento criptografado. O PR está aberto contra `develop`; os flags `entrySafeCreation`, `entryTenantPolicy` e `financePendingEncryptedStorage` seguem `false` em todos os ambientes.

A descoberta de política é somente leitura e não habilita gravações atômicas. A criação segura só será utilizada após os gates de política e armazenamento criptografado estarem habilitados, com a API V2 e recuperação autenticada validadas em conjunto.

A criação da branch ausente `develop` do MFE disparou o workflow `PR TO RELEASE` (run [#50909230746](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/50909230746)), que publicou em Dev o SHA principal existente `1e9acf6` (PR #111). Essa execução não continha o contrato novo do PR #112 nem ativou os gates; o job de HML não foi executado. A publicação em Dev é evidência do pipeline, não do fluxo V2 integrado.

Também é necessário demonstrar a recuperação autenticada do cliente com a API real em Dev, incluindo falha parcial e resposta de confirmação perdida. Os PRs #73 e #112 não ativam gravações, não habilitam armazenamento criptografado e não comprovam compatibilidade com versões antigas em produção.

## Validação registrada

- Testes locais da API: `dotnet test Vyracare.Api.Finance.Tests/Vyracare.Api.Finance.Tests.csproj --no-restore`.
- Resultado: 45 aprovados, 8 ignorados, 0 falhas.
- Cobertura adicionada: rejeição de cliente antigo antes da escrita, política isolada por tenant, exigência de chave na versão 2, pausa emergencial e gate desligado por padrão.
- Os 8 testes ignorados dependem do harness de integração MongoDB com replica set; não são evidência de execução contra uma API AWS.
- MFE PR #112: GitHub Actions executou build e testes com sucesso; validação local: 15 suítes e 82 testes aprovados, e `ng build --configuration development` concluído. O Node local é 25.2.1, fora da faixa do projeto (`>=26.15.1 <27`); repetir no Node 26.15.1 antes da promoção.
- A API, os ambientes e as configurações de Dev/HML/Prod não foram alterados por esta tarefa.

## Ordem de implantação e ativação

1. Integrar o PR #73 após revisão independente.
2. Integrar o contrato V2 correspondente no MFE e comprovar o cabeçalho, a chave estável e a reconciliação com armazenamento criptografado.
3. Implantar o código da API com todos os gates desligados e validar leituras, permissões, CORS e health.
4. Em Dev, primeiro habilitar a barreira de versão somente para o tenant de teste: confirmar que uma chamada sem V2 recebe 426 e não grava, e que o cliente V2 resolve criação normal, repetição, resposta perdida e confirmação incerta sem duplicar.
5. Repetir a mesma evidência em HML antes de qualquer alteração em Prod.
6. Só então avaliar ativação em Prod com janela, monitoramento e responsável de rollback registrados. O PR aberto não autoriza essa ativação.

## Rollback seguro

- Se uma criação falhar, habilitar `Finance__PauseEntryCreationForTenants` para o tenant afetado. A pausa responde 503 a todos os escritores e impede que clientes antigos retomem gravações sem chave.
- Manter o gate V2 ativo durante a pausa e restaurar um MFE que continue compatível com a versão 2; não desligar a barreira para contornar um erro do cliente.
- Preservar a chave pendente de operação até a API confirmar o resultado. Uma consulta `404` de operação não prova que a escrita original não possa confirmar depois; não criar uma operação substituta nesse estado.
- Depois que IndexedDB versão 2 tiver sido aberto, não fazer rollback para um MFE antigo que espera o esquema v1: o navegador pode retornar `VersionError`. Reverter usando uma compilação compatível com V2 ou um procedimento de migração/recuperação testado.
- A pausa não substitui backup, investigação de dados ou o teste completo de recuperação e rollback. Nenhuma mudança deve ser promovida automaticamente de Dev para HML ou Prod.

## Bloqueios restantes

- Revisão e integração independente do PR #73.
- Revisar e integrar MFE PR #112 em `develop`; a publicação Dev atual ainda é o build anterior do MFE.
- Testes integrados autenticados cliente/API contra Dev com estado de escrita real, falhas parciais e confirmação perdida.
- Validar CORS e WebView Android com o novo cabeçalho nos três ambientes.
- Comprovar cliente antigo/novo, armazenamento v1/v2, recuperação de corrupção e rollback em Dev e HML.
- Somente depois dessas evidências, decidir promoção sequencial para Prod.
