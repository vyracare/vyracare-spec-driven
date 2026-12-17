# Pausa de gravação, recuperação de armazenamento e publicação financeira

## Validação em dev

A [API do Financeiro](https://github.com/vyracare/vyracare-api-finance/pull/55) e o [formulário](https://github.com/vyracare/vyracare-app-finance-mfe/pull/89) aplicam a pausa por empresa e deixam a consulta de recibos disponível. A [esteira compartilhada](https://github.com/vyracare/vyracare-infra-pipes-dot-net/pull/33) restringe a configuração do piloto ao ambiente de dev do Financeiro.

- A [publicação da pausa](https://github.com/vyracare/vyracare-api-finance/actions/runs/50123800764/attempts/2) ativou a configuração apenas na empresa sintética `smokefin-dev-android-v2-91bd146219944a68`, com V2 desativado. O primeiro deploy falhou com HTTP 504 durante a instalação do Terraform e foi repetido.
- Quatro tentativas de gravação, incluindo chamadas legadas e V2 de uma sessão autenticada, receberam HTTP 503 e criaram zero registros. O recibo já confirmado continuou acessível pela chave original e a empresa de controle `smokefin-dev-pause-control-2b2d38d50976` ficou fora da pausa. A tentativa preliminar da verificação criou outra empresa sintética com prefixo `smokefin-dev-pause-control-` antes de constatar que o deploy ainda não tinha sido publicado. Essa tentativa não executou POSTs financeiros.
- O [formulário publicado](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/50123811916) exibiu o aviso de pausa e desabilitou o envio no Chromium.
- A [retirada da pausa](https://github.com/vyracare/vyracare-api-finance/actions/runs/50123800764/attempts/3) publicou a versão `30` no alias `live`, sem pausas e sem exigência V2. Um novo cadastro legado sintético voltou a receber HTTP 201.
- Em um perfil temporário do Chromium, foram gravados valores ilegíveis nas duas cópias locais da empresa de teste. O formulário preservou ambas, bloqueou o envio e não chamou o POST. A cobrança de teste foi localizada para conciliação por uma referência independente. O ensaio manteve a pendência local bloqueada em vez de tentar reparo automático. [Procedimento](financeiro-recebimentos-operacao-e-reversao.md).

A empresa de teste manteve cinco parcelas sintéticas em dev. Três são da [reconciliação Android](financeiro-recuperacao-android-dev-confirmada-2026-12-17.md), uma é do recibo consultado durante a pausa e uma foi criada depois da retirada da pausa.

## Publicação e smoke em homologação

O [deploy da API](https://github.com/vyracare/vyracare-api-finance/actions/runs/50125403395) e o [deploy do formulário](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/50125391898) passaram. Uma sessão real de homologação consultou a listagem de funcionários com HTTP 200. O formulário do shell publicado enviou um único recebimento sintético e recebeu HTTP 201. A parcela apareceu na lista do navegador e na consulta da API, com o marcador `smokefin-hml-fechamento-eb94bbebe2354ed9-smoke-hml`. A política retornou `requiresClientV2: false` e `creationPaused: false`. A reversão com V2 ativo e com pendências de outros dispositivos continua no checklist.

## Publicação e verificação em produção

A promoção ocorreu após o smoke autenticado de homologação. Os deploys da [API](https://github.com/vyracare/vyracare-api-finance/actions/runs/50126511293) e do [frontend](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/50126497473) concluíram com sucesso. A API financeira usa a versão `10` no alias `live`, no runtime `dotnet10`. A configuração foi conferida sem empresa inscrita no V2 e sem empresa pausada. O frontend de produção segue com as opções de ativação desligadas.

O endpoint de saúde, a página de login e a entrada JavaScript do Financeiro responderam HTTP 200. Os preflights para criação de recebimentos retornaram HTTP 204 com as origens corretas para web e Android. Uma consulta anônima à política recebeu HTTP 401. Acesso autenticado, gravação e reconciliação em produção continuam pendentes.

