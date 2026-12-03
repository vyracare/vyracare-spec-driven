# Automacao do teste interno Google Play

Estado: workflow integrado em main; publicacao automatica desativada. A integracao so pode ser considerada operacional apos configurar o projeto Google Cloud e Play Console e executar publicacao de teste. Nenhuma credencial ou acesso Google foi fornecido nesta configuracao.

## Fluxo

O repositorio `vyracare-app-mobile` possui workflow `Publish Android HML to Play Internal`: execucao manual com run de build assinado, ou automatica apos build bem-sucedido em main quando `GOOGLE_PLAY_AUTO_PUBLISH` for `true`. A publicacao e restrita a `br.com.vyracare.app` e faixa `internal`; builds de outros canais nao sao publicados automaticamente. O processo valida o nome e origem do artefato, hash, assinatura e certificado de upload, configuracao do canal hml e ocorrencia da origem de autenticacao hml no bundle. A API confere o versionCode. Esses checks nao substituem a validacao funcional em dispositivo e a conferencia das configuracoes completas do bundle.

A conta de servico e autenticada por Workload Identity Federation; nao e necessario gravar chave JSON. A identidade da Play deve possuir apenas permissao para lancamentos em faixas de teste no aplicativo. A integracao nao solicita permissao para producao da loja. Para evitar cancelar uma revisao existente, o commit da API usa `ERROR_IF_IN_REVIEW`. A Google informa que um commit pode enviar tambem outras alteracoes pendentes do app; antes de ativar a automacao, revisar o estado de publicacao no Console e nao executar enquanto houver alteracoes nao relacionadas pendentes.

O workflow existente `Build Android Internal Release` continua manual e ainda exige versionCode crescente escolhido pelo operador. O novo workflow automatiza o envio depois desse build; a reserva automatica e concorrente de versionCode e um incremento futuro, ainda nao implementado. O primeiro upload nao deve ser afirmado como concluido ate a API e o dispositivo confirmarem.

## Configuracao inicial

1. No [Google Cloud Console](https://console.cloud.google.com/), abrir o seletor no topo e identificar o **ID** do projeto ou criar projeto dedicado; verificar os custos e requisitos da conta. O ID nao e o nome visual.
2. No projeto, habilitar Google Play Android Developer API, IAM, IAM Service Account Credentials e Security Token Service. Criar conta de servico dedicada para a publicacao interna.
3. Criar um Workload Identity Pool e provedor OIDC com issuer `https://token.actions.githubusercontent.com`. Mapear `google.subject=assertion.sub`, `attribute.repository_id=assertion.repository_id`, `attribute.repository_owner_id=assertion.repository_owner_id`, `attribute.ref=assertion.ref`, `attribute.environment=assertion.environment` e `attribute.workflow_ref=assertion.workflow_ref`. A condicao deve restringir no minimo os IDs imutaveis da organizacao `232079025` e do repositorio `1411971543`, a branch `refs/heads/main`, o ambiente GitHub `hml` e o workflow `.github/workflows/publish-play-internal.yml`. Validar os claims efetivos antes de ativar e nunca permitir todo o issuer GitHub. Conceder `roles/iam.workloadIdentityUser` sobre a conta de servico ao principalSet restrito ao repositorio/pool.
4. No Play Console, em Usuarios e permissoes, convidar o e-mail da conta de servico e conceder para o app `br.com.vyracare.app` a permissao **Liberar apps em faixas de teste** necessaria; nao conceder publicacao em producao nem acesso administrativo. Aceitar/concluir o fluxo conforme o Console exigir.
5. No GitHub, configurar no repositorio mobile (ou no environment `hml`, salvo a variavel de acionamento que precisa ser de repositorio):
   - `GOOGLE_PLAY_WIF_PROVIDER`: nome completo `projects/NUMERO/locations/global/workloadIdentityPools/POOL/providers/PROVIDER`;
   - `GOOGLE_PLAY_SERVICE_ACCOUNT`: e-mail da conta de servico;
   - `GOOGLE_PLAY_HML_AUTH_ORIGIN`: origem HTTPS da API de autenticacao hml, atualmente `https://jkvfvgsw4l.execute-api.us-east-1.amazonaws.com`;
   - `GOOGLE_PLAY_AUTO_PUBLISH`: manter ausente ou `false` ate concluir o teste manual e checar o estado da Play.
6. Executar manualmente o workflow com o ID de um build Android hml existente e valido e `verify-only=true` para validar o artefato sem acessar a Google Play. Em seguida, apos configurar a identidade, usar `verify-only=false` para publicar. Se o versionCode ja estiver utilizado, gerar outro maior. Confirmar a release no Console e atualizar o app pela Play Store usando conta testadora.
7. Verificar o app no celular, o canal hml e a renovacao de credenciais. So apos o teste ativar `GOOGLE_PLAY_AUTO_PUBLISH=true` como variavel do repositorio e gerar um novo build para validar a execucao automatica.

A configuracao do provedor deve seguir a [documentacao oficial do Google](https://cloud.google.com/iam/docs/workload-identity-federation-with-deployment-pipelines); o projeto, conta de servico e permissoes da Play sao configuracoes independentes. Nao registrar tokens, chaves ou credenciais na documentacao, logs ou repositorio.

## Validacao e recuperacao

- Testes de cliente simulam envio, validacao, associacao da faixa, divergencia de versionCode e recusa de permissao, sem chamar a Google.
- Se o workflow falhar em 400 por revisao em andamento ou em 403 por acesso, corrigir a causa; nao contornar com permissao ampla, cancelamento de revisao ou reenvio cego.
- Conferir falhas no GitHub Actions e no Play Console, o hash do artefato e o estado da faixa interna antes de repetir. A edicao temporaria e removida quando a operacao falha, se a API permitir.
- Reverter a release pela Play Console e investigar as alteracoes pendentes. Updates web assinados possuem procedimento proprio no [runbook mobile](../05-operations/mobile-release-runbook.md).

## Evidencia da preparacao

O PR 1 integrou o workflow de publicacao e o PR 2 adicionou validacao sem publicacao. O run `47017616072` validou em modo `verify-only` o artefato `vyracare-android-1.0.3-4` do run `46800839503`: testes do cliente, integridade e certificado, canal hml e origem de autenticacao passaram; os passos de autenticacao e publicacao foram ignorados. `GOOGLE_PLAY_HML_AUTH_ORIGIN` foi configurada no repositorio e `GOOGLE_PLAY_AUTO_PUBLISH` permanece `false`. Nao foram configurados provedor WIF ou conta de servico; nao houve chamada nem publicacao na Play.