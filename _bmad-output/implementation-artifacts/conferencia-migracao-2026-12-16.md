# Conferência das migrações em 16/12/2026

## Financeiro

Em `us-east-1`, os três API Gateways continuam com CORS configurado para `*`. A consulta `GET /api/finance/entries` retornou 401 sem token em Dev, HML e Prod. Para cada gateway, a sondagem `OPTIONS` retornou 204 e autorizou o cabeçalho `authorization` tanto para o domínio web do ambiente quanto para a origem simulada `https://localhost`.

A configuração Android do projeto usa HTTPS para conteúdo local. A origem da WebView ainda precisa ser observada no aplicativo instalado. As sondagens foram anônimas. Os testes de permissões de leitura e escrita, isolamento entre empresas, reconciliação e rollback do fluxo financeiro continuam como validações em ambiente.

## Native Federation

A execução [#49822620817](https://github.com/vyracare/vyracare-app-shell/actions/runs/49822620817) compilou e testou em Chromium os cinco remotes atuais com identidade e APIs simuladas. O workflow salvou o [artefato #17012391611](https://github.com/vyracare/vyracare-app-shell/actions/runs/49822620817/artifacts/17012391611), com expiração em **15/01/2027**. O download confirmou o digest do ZIP `898b3350f0b31a7c1b68a1ddc4736f1bd57fbb0660e85ad7d8fb5306a6ef15d6`. A verificação comparou as revisões ao manifesto das fontes e recalculou os SHA-256 dos 203 arquivos de pacote.

| Remote | Revisão de develop | Arquivos verificados |
| --- | --- | ---: |
| Dashboard | `acda6282b8b0d4870272cb5fea2e16db8c322372` | 41 |
| Pacientes | `99112c90a2d231d5a9b8a262c7df4485b0dca050` | 41 |
| Perfil | `29bcd7dd3d6c9d2e0104ae3d1818443f0d0090e0` | 40 |
| Procedimentos | `a1b904ad33102ace4e6723bca7db29199830b583` | 41 |
| Financeiro | `3ae472b04bb3af9866e0623d6dd9ada907254120` | 40 |

O [smoke dos artefatos históricos #49785826040](https://github.com/vyracare/vyracare-app-shell/actions/runs/49785826040) falhou com 404 no manifesto do Dashboard porque esse workflow passa diretamente o diretório `native/` ao servidor de teste. O [PR #154](https://github.com/vyracare/vyracare-app-shell/pull/154) passou nos [testes dos dois layouts](https://github.com/vyracare/vyracare-app-shell/actions/runs/49823107231) e foi integrado à branch experimental. O [smoke Chromium pós-merge #49823242461](https://github.com/vyracare/vyracare-app-shell/actions/runs/49823242461) dos pacotes históricos também passou.

O artefato serve ao piloto; a entrega via S3 e CloudFront, o cache, a retenção operacional, o rollback e o smoke autenticado seguem no checklist.

## .NET

A consulta de inventário da AWS encontrou 18 funções das seis APIs, distribuídas entre Dev, HML e Prod, em `us-east-1`. Todas usam `dotnet10` com pacote ZIP. A Microsoft oferece .NET 11 como STS. A AWS oferece .NET 10 como o runtime .NET gerenciado mais recente e orienta o uso de runtime próprio para versões que ela não fornece. [Suporte da Microsoft](https://dotnet.microsoft.com/en-us/platform/support/policy/dotnet-core) · [Runtimes do Lambda](https://docs.aws.amazon.com/lambda/latest/dg/lambda-runtimes.html)

O próximo piloto usa o pacote .NET 11 com runtime próprio em recursos Lambda isolados. A criação de recursos temporários para esse piloto recebeu rejeição da revisão automática na tentativa anterior. A execução depende de uma rota autorizada para a infraestrutura isolada. Validar inicialização, autenticação e integração, observabilidade e reversão antes de alterar as funções operacionais.
