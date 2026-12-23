## Resultado do smoke Android Dev — 21/12/2026 22:40 UTC

Smoke autenticado Dev [#50915839812](https://github.com/vyracare/vyracare-app-mobile/actions/runs/50915839812) concluído com sucesso.

- APK de diagnóstico compilado e sessão Dev autenticada no preflight.
- As cinco rotas carregaram no Android WebView após consumir o manifesto CloudFront e API autenticada: dashboard, user, profile, proceedings e finance.
- A etapa HML foi ignorada por escolha do alvo Dev. Isto não comprova smoke, OTA ou promoção HML/produção.
- Permanecem pendentes a verificação do OTA Dev em aparelho Android físico e os gates/promoções de HML e produção.

Esta evidência substitui a nota anterior que mostrava o run em andamento.

## Atualização verificável — shell Dev, OTA mobile e smoke Android em andamento (21/12/2026 22:37 UTC)

Esta nota substitui os estados anteriores descritos abaixo quando houver diferença.

- [x] Integrar o shell PR [#200](https://github.com/vyracare/vyracare-app-shell/pull/200) em `develop` (merge `b91e1741352e2e952acd94b6f728a068022cad0c`). O run [#50913675404](https://github.com/vyracare/vyracare-app-shell/actions/runs/50913675404) concluiu o deploy Webpack Dev com sucesso e produziu o artefato de origem para a orquestração mobile.
- [x] Corrigir a corrida de dispatch no Mobile. PR [#39](https://github.com/vyracare/vyracare-app-mobile/pull/39), merge `e5856910a25db3b2114eeb9eb3f9c14f1da16186`, espera até 15 minutos pela conclusão bem-sucedida do workflow de origem antes de baixar o artefato. Antes da correção, #50913889139 falhou porque conferiu o run ainda ativo imediatamente após o dispatch.
- [x] Orquestração OTA Dev [#50915387411](https://github.com/vyracare/vyracare-app-mobile/actions/runs/50915387411) passou: composição Capacitor e publicação do bundle/manifesto foram concluídas. Bundle `b91e1741352e-50913675404`; artefato `mobile-web-bundle` ID `17487527462`, digest Actions `sha256:bee0b01195eebf44d67e7fda5f54cde7cfe0ed01e87fb2e7d53b664312aad8b3`. O manifesto público e o ZIP do canal Dev responderam HTTP 200.
- [x] A infra PR [#50](https://github.com/vyracare/vyracare-infra-pipes-angular/pull/50) foi integrada em `7a6393b6598744e27b2c95ff0fbc3e4cc16c1deb`; os checks de scripts passaram. Isso corrige a validação do build duplo; não altera o Native pointer.
- [x] Após o OTA, o Native pointer Dev continuava na revisão `97045e5c-9277-4868-ace0-8179efaca6f1`, release `8c156422d77f9db83ebf00aff1b8854f767b592a/aa2c93d868450a72aca06ac423d4c80ac47a4c1cc304cb8364641fd87377456c`. O OTA WebView e o Native pointer são cadeias separadas.
- [ ] Smoke Android Dev atual [#50915839812](https://github.com/vyracare/vyracare-app-mobile/actions/runs/50915839812): APK/preflight build passou; `emulator-dev-smoke` estava em execução na última consulta, e HML foi ignorado por seleção de Dev. Não marcar o smoke como concluído até haver resultado terminal.
- [ ] Validar em aparelho Android que o app consome o OTA Dev recém-publicado. O HTTP 200 do manifesto/ZIP comprova publicação, não instalação/aplicação no aparelho.
- [ ] Executar depois o smoke Native autenticado em HML e promover Native/OTA conforme os gates. HML e produção não foram publicados nem alterados nesta rodada.

# Smoke autenticado Native no Android

## Rechecagem Dev, HML e Produção — 23/12/2026

- [x] Web autenticado: Dev [#51293513406](https://github.com/vyracare/vyracare-app-mobile/actions/runs/51293513406), HML [#51339844237](https://github.com/vyracare/vyracare-app-mobile/actions/runs/51339844237) e produção [#51331847971](https://github.com/vyracare/vyracare-app-mobile/actions/runs/51331847971) passaram no job correspondente.
- [x] Android WebView autenticado em emulador: Dev [#51332253394](https://github.com/vyracare/vyracare-app-mobile/actions/runs/51332253394), HML [#51339844055](https://github.com/vyracare/vyracare-app-mobile/actions/runs/51339844055) e produção [#51334518250](https://github.com/vyracare/vyracare-app-mobile/actions/runs/51334518250) passaram no job correspondente.
- [x] Os environments `native-dev-webview` e `native-hml-webview` possuem os nomes dos secrets JWT e dos pares e-mail/senha esperados. Valores nunca foram lidos ou exibidos.
- [ ] Esses smokes executam no emulador de CI. Ainda falta observar, em um aparelho Android físico com o app instalado, a busca e aplicação de um OTA WebView.
- [ ] Os smokes validam os pointers Native selecionados por ambiente; não liberam os PRs de integração em `REVIEW_REQUIRED` nem comprovam o rollout de um candidato diferente.

## Estado observado em 2026-12-21

O workflow `Native Federation Android WebView diagnostic`, execução [50906900309](https://github.com/vyracare/vyracare-app-mobile/actions/runs/50906900309), executou o preflight de autenticação e montou o APK de diagnóstico com sucesso. O teste do emulador Dev falhou ao carregar `/dashboard`; a etapa de HML foi ignorada porque a execução selecionou Dev.

No diagnóstico, as requisições feitas pelo app ao ponteiro `/pointers/dev/current.json` e à API `/api/appointments/notifications/unread` foram canceladas (`net::ERR_ABORTED`). Em seguida, probes diretos feitos pelo próprio diagnóstico receberam HTTP 200 para o ponteiro, o `native/remoteEntry.json` indicado por ele e a API autenticada. Não houve exceção JavaScript. Isso mostra que o endpoint estava acessível depois da falha, mas ainda não identifica por que as requisições do app foram canceladas.

A versão pública do ponteiro Dev continuava apontando para o release `8c156422…/aa2c93d8…`. O histórico somente leitura do objeto S3 indicou a última gravação em 2026-12-21 02:22:31 UTC, antes da execução do emulador (21:47–21:52 UTC). O APK de diagnóstico usa o artefato do shell validado em `SHELL_DIST_DIR`, copiando esse bundle Native para o WebView local; ele não troca o ponteiro público.

O diagnóstico mais rico de [PR #38](https://github.com/vyracare/vyracare-app-mobile/pull/38) foi integrado ao mobile em 2026-12-21, commit `c31efb2f1b9ebbcbee8707aaa6505cdbaa5db09d`. O smoke autenticado Dev [#50911713906](https://github.com/vyracare/vyracare-app-mobile/actions/runs/50911713906) concluiu com sucesso: preflight aceito, APK montado e as cinco rotas Native (dashboard, user, profile, proceedings e finance) renderizadas no Android WebView usando o manifesto CloudFront e API autenticada. HML foi ignorado e continua pendente. O timeout de 15 segundos está no artefato Native candidato construído após integrar o PR #199 à branch Native, sem publicar nem trocar ponteiros.


## Atualização do candidato Dev em 2026-12-21 22:12 UTC

O PR [#199](https://github.com/vyracare/vyracare-app-shell/pull/199) foi integrado somente à branch de build Native `native-five-route-loader-20261220`. O run [50911496119](https://github.com/vyracare/vyracare-app-shell/actions/runs/50911496119) terminou com sucesso: validação, build Native, suíte Jest, empacotamento e upload passaram. A configuração que entrou no build mantém 15 segundos para o ponteiro do dashboard Dev e 5 segundos nos outros quatro remotes Dev. HML e produção não foram alteradas.

Artefato imutável usado no smoke Android Dev #50911713906:

- Run: `50911496119`
- Source SHA: `66ce04b4aedb4ced60e877baa485a6f4a7024710`
- Nome: `native-dev-versioned-web-66ce04b4aedb4ced60e877baa485a6f4a7024710`
- Artifact ID: `17485548528`
- SHA-256: `0a8c6b34b8c3f2d93764c2419dd9fe86fc0f277ac5ee699374f604daeadc2ada`

O bundle alternativo para composição mobile tem ID `17486200507` e SHA-256 `e41c29fa1e7d47f72e1eaed0e36372edbf64582e36f96b0d823d34105f7049ff`. O workflow de build registra explicitamente `no deployment`: esses uploads não escreveram S3, não trocaram ponteiro e não invalidaram CloudFront. O ponteiro Dev público segue no release anterior.

O PR [#197](https://github.com/vyracare/vyracare-app-shell/pull/197) passou na validação estática no run [50910422017](https://github.com/vyracare/vyracare-app-shell/actions/runs/50910422017), mas foi fechado sem merge. O PR substituto [#200](https://github.com/vyracare/vyracare-app-shell/pull/200) foi integrado em `develop` no commit `b91e1741352e2e952acd94b6f728a068022cad0c`; seu deploy Webpack Dev consta abaixo. O PR #199 com o timeout Dev foi integrado somente à branch de build Native; o smoke Android #50911713906 usou o artefato Native imutável. O diagnóstico do PR #38 passou no Mobile CI e foi integrado no commit `c31efb2f1b9ebbcbee8707aaa6505cdbaa5db09d`. A correção da validação do build duplo em [infra PR #50](https://github.com/vyracare/vyracare-infra-pipes-angular/pull/50) também foi integrada em `7a6393b6598744e27b2c95ff0fbc3e4cc16c1deb`; os testes de scripts CI passaram antes do merge. Isso não publicou os cinco remotes Native nem trocou seus pointers.

Separadamente, o MFE financeiro publicou o bundle Webpack em Dev no run [50909230746](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/50909230746), a partir de `develop`; o pipeline criou branch/PR de release. Esse evento não publicou o Native shell nem mudou seus pointers e não promoveu HML/produção.

## Shell Webpack Dev e orquestração mobile em 2026-12-21 22:25 UTC

Após o merge do PR [#200](https://github.com/vyracare/vyracare-app-shell/pull/200) no commit `b91e1741352e2e952acd94b6f728a068022cad0c`, o run [50913675404](https://github.com/vyracare/vyracare-app-shell/actions/runs/50913675404) concluiu com sucesso o deploy Webpack do shell em Dev. A distribuição `dnhcnj7sdnfel.cloudfront.net` foi movida do origin path `/20261221152953` para `/20261221222414`, e a invalidação foi criada. Foi enviado o artefato `mobile-shell-dist` ID `17486313555` e disparado o workflow Mobile.

O Native pointer público foi consultado após o deploy e continuou apontando para `releases/dev/8c156422d77f9db83ebf00aff1b8854f767b592a/aa2c93d868450a72aca06ac423d4c80ac47a4c1cc304cb8364641fd87377456c/native/remoteEntry.json`, revisão `97045e5c-9277-4868-ace0-8179efaca6f1`. O workflow #50913675404 publicou somente o bundle Webpack/orquestração mobile; não alterou o Native pointer.

O workflow mobile [#50913889139](https://github.com/vyracare/vyracare-app-mobile/actions/runs/50913889139) falhou antes de compor ou publicar bundle mobile: `compose` parou em “Download tested shell artifact” e o job `publish` foi ignorado. O shell envia o dispatch enquanto o próprio run ainda está ativo, mas o consumidor verificava imediatamente se o run já tinha concluído com sucesso. O PR [#39](https://github.com/vyracare/vyracare-app-mobile/pull/39) acrescentou polling com timeout de 15 minutos; foi integrado em `e5856910a25db3b2114eeb9eb3f9c14f1da16186`. O Mobile CI [#50914569730](https://github.com/vyracare/vyracare-app-mobile/actions/runs/50914569730) passou.

No retry emitido depois do término do run de origem, mobile run [#50915387411](https://github.com/vyracare/vyracare-app-mobile/actions/runs/50915387411) terminou com sucesso: download do artefato, composição Capacitor, validação e publicação foram concluídos. O bundle publicado é `b91e1741352e-50913675404`, no canal `dev`, com `publishedAt=2026-12-21T22:33:39Z`. O manifesto público `https://d2jn6zv1s8t2bh.cloudfront.net/channels/dev.json` confirma o checksum `ebe0842fc618af199306eb7515fb36fa9f9678e1b280ebc11422f791989886bd`; a URL do ZIP responde HTTP 200. O artefato intermediário `mobile-web-bundle` tem ID `17487527462` e digest Actions `sha256:bee0b01195eebf44d67e7fda5f54cde7cfe0ed01e87fb2e7d53b664312aad8b3`.

Após esse publish, uma leitura pública do Native pointer Dev ainda mostrou a revisão `97045e5c-9277-4868-ace0-8179efaca6f1` e o release `8c156422d77f9db83ebf00aff1b8854f767b592a/aa2c93d868450a72aca06ac423d4c80ac47a4c1cc304cb8364641fd87377456c`: o OTA móvel não alterou o pointer Native. A confirmação foi HTTP/manifesto, não um teste de consumo desse novo OTA em aparelho Android.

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
7. No workflow **Actions → Native Federation Android WebView diagnostic → Run workflow**, selecione `dev` e informe o candidato atual: run `50911496119`, artifact ID `17485548528`, nome `native-dev-versioned-web-66ce04b4aedb4ced60e877baa485a6f4a7024710` e digest `0a8c6b34b8c3f2d93764c2419dd9fe86fc0f277ac5ee699374f604daeadc2ada`. Execute HML somente depois que o smoke Dev passar, selecionando `hml` e usando o artefato HML exato.

Se um token JWT expirar, gere outro autenticando-se no mesmo ambiente e atualize somente o secret daquele ambiente. Se a conta não tiver vínculo ativo ou o endpoint de preflight responder diferente de 200, o workflow deve parar antes de instalar/testar o APK.

## Próximos critérios

- [x] Integrar o diagnóstico seguro do PR #38.
- [x] Executar o smoke autenticado Android Dev #50911713906: preflight e APK passaram; dashboard, user, profile, proceedings e finance renderizaram no WebView.
- [x] Verificar que o artefato Native candidato do run #50911496119 carrega as cinco rotas Dev sem alterar o pointer público.
- [x] Integrar o PR #200 em `develop`; o deploy Webpack Dev #50913675404 terminou com sucesso. O Native pointer permaneceu inalterado.
- [x] Integrar o PR #39 e corrigir a espera pelo run de origem; Mobile CI #50914569730 passou.
- [x] Repetir a orquestração mobile: #50915387411 compôs e publicou o OTA do canal Dev; manifesto e bundle público respondem.
- [ ] Validar em aparelho Android a busca e aplicação do novo OTA Dev.
- [ ] Executar o smoke autenticado Android em HML com artefato Native HML imutável, somente após os gates de HML.
- [ ] Registrar resultado e validar qualquer rota adicional definida pela matriz de smoke, sem incluir tokens ou dados pessoais.
