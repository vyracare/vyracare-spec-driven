# Validação do Financeiro em Dev e dos pacotes duais no Chromium

## Financeiro publicado

Dois cadastros em Dev retornaram HTTP 201, e os dois logins retornaram HTTP 200 com vínculos de proprietário de empresas distintas. Cada empresa registrou um lançamento planejado de R$ 1,00 (HTTP 201). Consultas autenticadas, filtradas pelos marcadores, encontraram apenas o lançamento da própria empresa, nos dois sentidos. Uma consulta anônima retornou HTTP 401.

No Chrome com viewport móvel, usei uma terceira conta de teste no formulário real de login do shell de Dev. O login retornou HTTP 200. Em `/financeiro/movimentacoes`, o `remoteEntry.js` publicado retornou JavaScript com HTTP 200, a API Finance de Dev respondeu HTTP 200 ao navegador e o lançamento planejado de teste apareceu na lista. Essa execução usou o frontend publicado e a API real de Dev.

Os testes deixaram três usuários, três empresas e três lançamentos planejados em Dev, todos sintéticos. Marcadores para inventário e eventual limpeza pelo procedimento autorizado:

- `smokefin-20261216-f47508518c-a` e `smokefin-20261216-f47508518c-b`
- `smokefin-web-20261216-35f5757a74`

O smoke PowerShell para leitura com contas autorizadas entrou no [PR #106](https://github.com/vyracare/vyracare-spec-driven/pull/106). Os resultados acima vieram do ensaio de cadastro, API e navegador registrado aqui. Perfis restritos no navegador, clientes antigos, reconciliação do fluxo novo e ativação continuam pendentes. O ADB retido em diretório temporário foi executado e não listou dispositivos. Falta executar o APK e confirmar o comportamento na WebView.

## Webpack e Native Federation

O [PR #156](https://github.com/vyracare/vyracare-app-shell/pull/156) adicionou o fallback Webpack do Dashboard quando as duas configurações Native estão vazias. A execução [#49832179815](https://github.com/vyracare/vyracare-app-shell/actions/runs/49832179815), no merge `8554fd5c1e65218287d208b4356c8957b0690eb5`, passou nos dois formatos com os cinco pacotes duais de Dev. O Chromium confirmou navegação, acesso direto, recarga e permissões sintéticas do Financeiro. O ensaio ocorreu no runner com APIs e sessão simuladas. O pacote do [ensaio anterior](https://github.com/vyracare/vyracare-app-shell/actions/runs/49825644621/artifacts/17014480585) permanece como artefato de referência. A entrega isolada pelo S3 e CloudFront e a validação autenticada do shell Native continuam pendentes.

## .NET e integração Auth/Tenancy

O [candidato sintético de Tenancy](dotnet11-tenancy-dev-target-2026-12-16.md) ocupa 67.766.628 bytes compactado e 159.854.278 bytes descompactado. Se um pacote apto ao piloto mantiver esse tamanho, o upload de código precisará usar S3 na região do Lambda, considerando também o limite descompactado de 250 MB com camadas. [Limites do Lambda](https://docs.aws.amazon.com/lambda/latest/dg/gettingstarted-limits.html) · [Upload por S3](https://docs.aws.amazon.com/lambda/latest/dg/troubleshooting-deployment.html)

O piloto Lambda continua aguardando um alvo isolado autorizado. A revisão automática rejeitou a provisão de recursos temporários na tentativa anterior. O [PR #112](https://github.com/vyracare/vyracare-api-authentication/pull/112) aguarda `TENANCY_READ_TOKEN` com leitura de conteúdo limitada ao repositório Tenancy. Promoção segue Dev → HML → Prod após as validações de cada ambiente.
