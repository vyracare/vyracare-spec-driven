# Preparação de CORS para cliente financeiro — 11/12/2026

O piloto da API financeira prevê o cabeçalho `X-Invoice-Client-Version` para uma futura barreira de compatibilidade, atualmente desativada. A configuração existente da esteira de publicação financeira acrescenta apenas `idempotency-key` aos cabeçalhos aceitos no API Gateway. Portanto, um cliente web que passe a enviar a versão poderá ser bloqueado no preflight antes de chegar à API.

O [PR #31 da API financeira](https://github.com/vyracare/vyracare-api-finance/pull/31) acrescenta `x-invoice-client-version` à lista de cabeçalhos extras da esteira, mantendo a chave existente. A mudança prepara o CORS e não ativa a barreira, não altera autenticação nem integra o formulário. Seu teste é a [esteira 48851567754](https://github.com/vyracare/vyracare-api-finance/actions/runs/48851567754).

Para validar a publicação, inspecionar o resultado da esteira e fazer preflight para cada origem de ambiente, confirmando que ambos os cabeçalhos são permitidos; seguir a ordem desenvolvimento, homologação e produção. O sucesso do preflight não prova que o fluxo financeiro seja atômico, seguro ou compatível com abas antigas e WebView. A ativação do novo fluxo continua condicionada à integração e aos testes de migração, recuperação e rollback.
