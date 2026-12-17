# Piloto de recebimentos V2 no formulário publicado de dev — 17/12/2026

A correção da recuperação entre abas entrou pelo [PR #85 do Financeiro](https://github.com/vyracare/vyracare-app-finance-mfe/pull/85) e foi publicada [em dev](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/50055651022). A CI padrão passou com 63 testes. A regressão com Chromium/IndexedDB e a recuperação em compilação de teste com API real foram registradas na [evidência da política por empresa](financeiro-politica-v2-piloto-dev-2026-12-17.md).

Foi inscrita uma única empresa sintética pelo parâmetro temporário do [deploy #50053622253, tentativa 2](https://github.com/vyracare/vyracare-api-finance/actions/runs/50053622253/attempts/2). A consulta autenticada de política retornou `requiresClientV2: true`. Uma requisição compatível com o cliente antigo, sem versão nem chave de idempotência, recebeu HTTP 426 antes de criar recebimentos.

O Owner sintético entrou pelo shell publicado e abriu o formulário de dev no Chromium. A API retornou HTTP 201 a um único POST V2 e confirmou três parcelas. O teste descartou a resposta para o navegador. Após recarregar a página, o formulário encontrou a pendência no IndexedDB e consultou a API. O recibo retornou os três identificadores originais, que também conferiram na listagem, sem novo POST.

A empresa, a conta Owner e os três recebimentos sintéticos permanecem em dev, identificados pelo marcador `smokefin-dev-published-v2-f5f279bd2eac4e29`. O teste usou o navegador com viewport móvel. A validação da WebView, a instalação de versões antigas do app e as promoções para HML e produção continuam no checklist.

Após confirmar a recuperação, a variável temporária foi retirada e a [tentativa 3 da esteira](https://github.com/vyracare/vyracare-api-finance/actions/runs/50053622253/attempts/3) publicou a versão `21` no alias `live` de dev. A política voltou a `requiresClientV2: false` para a conta de teste e a listagem autenticada confirmou que as três parcelas permaneceram disponíveis. A retirada da configuração foi feita depois da reconciliação. O piloto voltou a ficar sem empresas inscritas.
