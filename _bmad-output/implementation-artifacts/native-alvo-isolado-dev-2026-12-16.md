# Alvo Native Federation isolado de Dev

O alvo dedicado do Dashboard contém o bucket privado e versionado `vyracare-nf-dev-pilot-9c54b2e817ae`, a distribuição `E1FSZRRHNC7A7E` em `https://d2pa8v44197z59.cloudfront.net` e as roles isoladas de manutenção, upload e promoção. Nenhum shell foi redirecionado para o alvo durante o provisionamento.

| Etapa | Resultado |
| --- | --- |
| Terraform da topologia e manutenção | 9 criações, 0 alterações, 0 exclusões |
| Terraform das duas roles de entrega | 4 criações, 0 alterações, 0 exclusões |
| CloudFront | `Deployed`, origem S3 regional do piloto, OAC ativo |
| Bucket | Bloqueio de acesso público completo, `BucketOwnerEnforced`, versionamento habilitado |
| Consulta do ponteiro antes do primeiro release | HTTP 403, sem fallback HTML da aplicação |

As políticas das roles foram verificadas com o Access Analyzer. Restaram a sugestão de conferir o tipo da audiência OIDC e o aviso sobre o asterisco literal em uma condição de cabeçalho S3. As roles usam a branch `experiment/native-federation-dashboard`, o environment `nf-oidc-pilot` e as referências imutáveis `4132bf17b1b2c4a963920fafe42c3d4cec2235cd` dos workflows de upload e promoção. O [PR #65 do Dashboard](https://github.com/vyracare/vyracare-app-dashboard-mfe/pull/65) alinhou as referências chamadas.

O plano e o estado Terraform operacionais ficam no diretório local `.vyracare-runtime/native-dev-pilot-9c54b2e817ae`. Para alterações futuras, usar o estado existente e revisar o plano antes de aplicar. A topologia veio de `experiments/native-delivery-isolated`; as duas roles de entrega usam o gerador do [PR #23](https://github.com/vyracare/vyracare-infra-pipes-angular/pull/23).

## Primeiro release no alvo isolado

A [execução 49921914697](https://github.com/vyracare/vyracare-app-dashboard-mfe/actions/runs/49921914697) compilou a revisão `0be1cff5b93404a8f296fb64686ae421e8ce6113` e assumiu as roles de upload e promoção. O job de upload gravou 65 objetos. A promoção conferiu os hashes e cabeçalhos dos arquivos pela CDN antes de criar o ponteiro com escrita condicional.

O ponteiro `pointers/dev/current.json` respondeu HTTP 200 com MIME JSON e `Cache-Control: no-cache`. Seu `nativeEntry` aponta para a mesma revisão sob o digest `9b619f4e2c3dd4ff3633188061f1155d3236e5101a97585a7fca102649ca3f9f`. As entradas Webpack e Native responderam HTTP 200 com MIME JavaScript e JSON, respectivamente. Ambas retornaram `no-cache` e CORS para os artefatos públicos do piloto.

Falta testar a promoção de uma segunda revisão, o rollback nesse alvo, as sessões autenticadas com o shell, Android e a validação dos demais ambientes.
