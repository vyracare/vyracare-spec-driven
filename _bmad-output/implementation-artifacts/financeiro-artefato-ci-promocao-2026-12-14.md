# Promoção do ensaio com artefato histórico — 14/12/2026

Após o sucesso da [esteira de navegador 49203785723](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/49203785723) e da suíte principal, o [PR #49](https://github.com/vyracare/vyracare-app-finance-mfe/pull/49) foi integrado. A revisão altera apenas o ensaio e sua esteira.

As publicações concluíram em [desenvolvimento 49204109076](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/49204109076), [homologação 49204338903](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/49204338903) e [produção 49204765654](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/49204765654), nessa ordem. Após cada publicação, o arquivo remoto do respectivo ambiente respondeu HTTP 200 com conteúdo JavaScript.

O artefato antigo utilizado foi produzido pelo CI de homologação, e a igualdade byte a byte com os arquivos anteriormente distribuídos não foi comprovada. O artefato expira em 08/03/2027; sua retenção deve ser tratada antes dessa data. O teste não cobriu Android WebView ou uso autenticado real, e o fluxo financeiro atômico continua desativado.
