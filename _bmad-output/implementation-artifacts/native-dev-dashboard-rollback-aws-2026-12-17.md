# Promoção e reversão do Dashboard Native em dev — 17/12/2026

O [workflow do Dashboard](https://github.com/vyracare/vyracare-app-dashboard-mfe/actions/runs/50036494106) compilou o pacote duplo, enviou uma segunda revisão para o S3, promoveu o ponteiro com o ETag original e reverteu para a versão anterior usando o ETag da promoção. A publicação foi no alvo isolado de dev, com as roles existentes da esteira. A primeira revisão veio do [run 49921914697](https://github.com/vyracare/vyracare-app-dashboard-mfe/actions/runs/49921914697). A nova revisão, commit `37429907`, atualiza as instruções do piloto e gera outro pacote com caminho versionado.

| Etapa | Commit selecionado | Versão do objeto `pointers/dev/current.json` | ETag |
| --- | --- | --- | --- |
| Inicial | `0be1cff5` | `BpviNPQ6j4pyCaztXACuommkxUHOh6j_` | `4b2d405d42df1e7edaa823bae077638d` |
| Promoção | `37429907` | `ol5OokdhJMEbYaMZoB1ewnO9Jp14uqOi` | `de53877a082599820a8dd9441e46c42b` |
| Reversão | `0be1cff5` | `fdoxYKrr_waPFgTEuQ83gkGLNAWFcFKO` | `61f48da2e07365820b94e5dc95d04bb4` |

As três versões do ponteiro foram lidas do S3. Depois da reversão, a CDN retornou o ETag final e a URL da primeira revisão. As quatro entradas, Webpack e Native das duas revisões, continuaram respondendo HTTP 200 com o tipo de conteúdo esperado. Foram restauradas as configurações da esteira após retirar as três variáveis temporárias usadas para escolher o ETag e o artefato anterior. [Ponteiro do piloto](https://d2pa8v44197z59.cloudfront.net/pointers/dev/current.json).

O ponteiro, as entradas e o chunk Native amostrado retornaram `Cache-Control: no-cache`. O Terraform do piloto define cache desabilitado. O bucket estava com versionamento habilitado e a consulta ao S3 retornou `NoSuchLifecycleConfiguration`. O ponteiro e a entrada Native retornaram `Access-Control-Allow-Origin: *` para a origem web de dev. Falta validar a política final de cache, CORS e CSP, a retenção e o comportamento de uma sessão aberta durante a troca. A execução cobriu o Dashboard no alvo isolado. A integração autenticada do shell e dos cinco remotos e as promoções em dev, homologação e produção permanecem no checklist.

## Integridade dos pacotes na CDN depois da reversão

Foram baixados os artefatos `angular-dist` das duas execuções originais e comparados com os arquivos servidos pela CDN. Para cada revisão, o verificador conferiu o commit e os caminhos do manifesto, calculou o SHA-256 local e buscou os 65 arquivos pelos endereços versionados. Os 130 arquivos conferiram localmente e na CDN, incluindo 41 arquivos Native por revisão. O ponteiro consultado antes e depois permaneceu selecionando o commit `0be1cff5`. O alcance desta verificação é a disponibilidade e integridade dos arquivos após a reversão. O comportamento de sessões abertas continua no checklist. [Revisão inicial](https://github.com/vyracare/vyracare-app-dashboard-mfe/actions/runs/49921914697), [segunda revisão](https://github.com/vyracare/vyracare-app-dashboard-mfe/actions/runs/50036494106).
