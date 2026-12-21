# Smoke autenticado Native no Android

## Estado observado em 2026-12-21

O workflow `Native Federation Android WebView diagnostic`, execução [50906900309](https://github.com/vyracare/vyracare-app-mobile/actions/runs/50906900309), executou o preflight de autenticação e montou o APK de diagnóstico com sucesso. O teste do emulador Dev falhou ao carregar `/dashboard`; a etapa de HML foi ignorada porque a execução selecionou Dev.

No diagnóstico, as requisições feitas pelo app ao ponteiro `/pointers/dev/current.json` e à API `/api/appointments/notifications/unread` foram canceladas (`net::ERR_ABORTED`). Em seguida, probes diretos feitos pelo próprio diagnóstico receberam HTTP 200 para o ponteiro, o `native/remoteEntry.json` indicado por ele e a API autenticada. Não houve exceção JavaScript. Isso mostra que o endpoint estava acessível depois da falha, mas ainda não identifica por que as requisições do app foram canceladas.

A versão pública do ponteiro Dev continuava apontando para o release `8c156422…/aa2c93d8…`. O histórico somente leitura do objeto S3 indicou a última gravação em 2026-12-21 02:22:31 UTC, antes da execução do emulador (21:47–21:52 UTC). O artefato do shell usado na etapa inicial era do commit `17b4e736…`; a etapa o valida e extrai, mas não o usa para trocar o ponteiro público.

A correção do teste em [PR #38](https://github.com/vyracare/vyracare-app-mobile/pull/38) adiciona duração e loader ID às falhas, URLs de recursos públicos relevantes sem query string e marcadores de renderização sem gravar texto da página. Ela melhora o diagnóstico e não altera o comportamento do app. O smoke precisa ser repetido em Dev após a integração dessa mudança. HML permanece bloqueado até Dev passar. O cancelamento também é compatível com o timeout de 5 segundos do resolver de ponteiros Native. [PR #197](https://github.com/vyracare/vyracare-app-shell/pull/197) propõe 15 segundos somente para o ponteiro do dashboard Dev; a causa ainda precisa ser confirmada repetindo o smoke depois da integração. O ajuste não foi implantado.

## Secrets do smoke

O workflow lê secrets de ambiente no repositório [vyracare-app-mobile](https://github.com/vyracare/vyracare-app-mobile). O valor de um secret não pode ser consultado depois que ele foi salvo. É possível conferir os nomes existentes, mas a tela não mostra seus valores.

1. Abra o repositório `vyracare-app-mobile` e escolha **Settings → Environments**.
2. Abra o ambiente **native-dev-webview**. Em **Environment secrets**, confira os nomes:
   - `NATIVE_DEV_TEST_JWT`
   - `NATIVE_DEV_TEST_EMAIL` e `NATIVE_DEV_TEST_PASSWORD` (opcionais, mas devem ser definidos juntos)
3. Se usar JWT, clique em **Add environment secret**, informe `NATIVE_DEV_TEST_JWT` e cole o token de uma sessão criada em **Dev**. Não envie o token por chat, issue ou PR. O preflight valida expiração, empresa/vínculo ativo e autorização de leitura de `employees/manage?limit=1`.
4. Como alternativa ao JWT, crie `NATIVE_DEV_TEST_EMAIL` e `NATIVE_DEV_TEST_PASSWORD` para a conta de smoke de Dev. O workflow faz login na API Dev e obtém uma sessão nova. Não informe apenas um deles. Se os três secrets existirem, o fluxo de email/senha obtém a sessão e a reutiliza para o teste.
5. Para HML, repita os passos no ambiente **native-hml-webview**, usando `NATIVE_HML_TEST_JWT` ou o par `NATIVE_HML_TEST_EMAIL` / `NATIVE_HML_TEST_PASSWORD`. A conta precisa estar vinculada a uma empresa de **HML**; uma sessão Dev não funciona em HML.
6. Salve os secrets na seção **Environment secrets** do ambiente correspondente, não no repositório nem no ambiente do outro estágio. Não altere os aprovadores ou as regras de proteção do environment para executar o smoke.
7. No workflow **Actions → Native Federation Android WebView diagnostic → Run workflow**, selecione `dev` e use os IDs do artefato Dev solicitados pelo workflow. Execute HML somente depois que o smoke Dev passar, selecionando `hml` e usando o artefato HML exato.

Se um token JWT expirar, gere outro autenticando-se no mesmo ambiente e atualize somente o secret daquele ambiente. Se a conta não tiver vínculo ativo ou o endpoint de preflight responder diferente de 200, o workflow deve parar antes de instalar/testar o APK.

## Próximos critérios

- [ ] Integrar o PR #38 e repetir o smoke Android autenticado em Dev.
- [ ] Corrigir a causa real do cancelamento das requisições do app e repetir Dev até renderizar as rotas Native.
- [ ] Só então executar o smoke autenticado em HML.
- [ ] Validar as rotas restantes de acordo com a matriz de smoke e registrar a evidência sem tokens ou dados pessoais.
