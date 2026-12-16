# Entrega Native Federation em Dev: reversão e topologia CloudFront

## Ensaio de reversão

Executei `release-lifecycle-offline.cjs` para os cinco remotes em Dev. Cada par usou um pacote dual histórico fixado por commit e SHA-256 no lock do shell, e o pacote dual atual do [artefato #17014480585](https://github.com/vyracare/vyracare-app-shell/actions/runs/49825644621/artifacts/17014480585). Confira os comandos e testes do [PR #21 da infraestrutura Angular](https://github.com/vyracare/vyracare-infra-pipes-angular/pull/21), integrado à branch experimental após o [CI Linux e Windows](https://github.com/vyracare/vyracare-infra-pipes-angular/actions/runs/49828804045).

Os cinco casos passaram. O envio repetido verificou os objetos existentes. A promoção recusou conteúdo incompleto ou corrompido e a reversão recusou ETag antigo. Com a versão nova no ponteiro, a entrada anterior continuou acessível. Depois da reversão, a entrada da candidata continuou acessível. Foram verificados 322 objetos por conjunto, incluindo os manifestos de proveniência. O ensaio utilizou as rotinas do piloto com S3 e CloudFront representados em memória.

## Distribuições existentes

Em 16/12/2026, consultei as cinco distribuições CloudFront dos remotes de Dev. Todas encaminham a rota padrão a uma origem S3 com `OriginPath` apontando para uma pasta de publicação e reescrevem erros 403 e 404 como HTTP 200 com `index.html`. O CloudFront utiliza a configuração padrão para chaves sem comportamento correspondente. [Comportamentos de cache](https://docs.aws.amazon.com/AmazonCloudFront/latest/DeveloperGuide/DownloadDistValuesCacheBehavior.html) · [Respostas de erro](https://docs.aws.amazon.com/AmazonCloudFront/latest/DeveloperGuide/DownloadDistValuesErrorPages.html)

| Sonda HEAD para cada remoto | Resultado |
| --- | --- |
| `/remoteEntry.js` | 200, `text/javascript` |
| `/releases/dev/<commit>/<digest>/native/remoteEntry.json` do plano verificado | 200, `text/html` |
| `/pointers/dev/current.json` | 200, `text/html` |

A consulta AWS não retornou buckets, distribuições com origem em buckets ou roles com o prefixo `vyracare-nf-` previsto pelo piloto. No Dashboard, os environments permitem as branches `develop`, `release/*` e `main` para Dev, HML e Prod, respectivamente. Nenhum dos três mostrou proteção do tipo revisão obrigatória. Conferir claims reais e proteção do ambiente antes de ativar a confiança de entrega.

## Próximo ensaio na AWS

1. Usar um alvo isolado de Dev para um remoto. O Terraform em `experiments/native-delivery-isolated` coloca a origem na raiz do bucket, usa OAC e preserva erro de arquivo ausente. O ponteiro do piloto tem caminho fixo `pointers/dev/current.json`; cada remoto precisa do seu próprio alvo até existir um contrato de ponteiros por remoto.
2. Ligar um pacote previamente verificado ao uploader. O workflow existente espera um `angular-dist` de um único remoto, produzido na própria execução, com a revisão de origem igual a `github.sha`. O artefato do shell contém cinco pacotes com revisões distintas. A integração precisa selecionar e verificar a proveniência do remoto antes de reutilizar o fluxo de publicação.
3. Repetir upload idempotente, promoção com verificação HTTP e reversão condicional no alvo isolado. Conferir status, MIME, CORS, cache, hashes, retenção e acesso à versão anterior depois da troca. Em seguida, validar o shell com sessão real em Dev.
