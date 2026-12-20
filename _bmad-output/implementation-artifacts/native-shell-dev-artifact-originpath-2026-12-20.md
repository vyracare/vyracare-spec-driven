# Evidência do artefato Native e correção de originPath — 20/12/2026

## Situação comprovada

- A role OIDC de CI do shell, restrita à leitura do CodeArtifact, foi aplicada por Terraform com state protegido; o secret `AWS_ROLE_ARN` foi configurado para o build privado. O valor do secret não é incluído nesta documentação. Essa role de build é distinta das roles de release `vyracare-native-shell-{dev,hml,production}`.
- O shell PR [#176](https://github.com/vyracare/vyracare-app-shell/pull/176) foi integrado em `develop`, merge commit `7c80c0934a9c7936a7d5ac79fd14a352b05f0c6e`. O PR [#177](https://github.com/vyracare/vyracare-app-shell/pull/177) foi substituído pela atualização de Design System incluída no #176 e está fechado.
- O workflow confiável [run #50668258805](https://github.com/vyracare/vyracare-app-shell/actions/runs/50668258805) passou por OIDC, autenticação CodeArtifact, `npm ci`, build Native, Jest, empacotamento e upload. O artefato verificado é `native-dev-versioned-web-457ca0e46497d4b4ad19f0e11b3904310fa54787`, ID `17383271672`, digest `sha256:2fb8d8433b585a670edc3a5b04b02a99fe4f8b4a61f15e3de44670eedff48883`. O validador oficial aceitou 37 caminhos.
- O merge do shell também acionou o CD Webpack normal de Dev, alterando o `OriginPath` root para `/20261220192010`. Isso não foi um release Native. O release Native [run #50668724395](https://github.com/vyracare/vyracare-infra-pipes-angular/actions/runs/50668724395) parou antes de qualquer escrita porque o script ainda esperava um timestamp antigo.
- No retrato pós-merge de #179, CloudFront Dev está `Deployed` com origin padrão `/20261220203750`; HML `/blue/20261220065111` e produção `/green/20261220103619` eram os últimos originPaths lidos e não receberam Native shell dispatch.

## Correção infra e dispatcher

O PR [#37](https://github.com/vyracare/vyracare-infra-pipes-angular/pull/37) foi integrado em `main` no commit `27dea56945a10bb322e870193bb2d2af755c86b0`. O check de PR [run #50670795323](https://github.com/vyracare/vyracare-infra-pipes-angular/actions/runs/50670795323) e o check após o merge [run #50670964056](https://github.com/vyracare/vyracare-infra-pipes-angular/actions/runs/50670964056) passaram. O código valida o formato do `OriginPath` por ambiente e deriva o `indexKey` da configuração retornada pela distribuição. A verificação repetida antes de substituir o index exige que o caminho continue igual ao inicial, para abortar com segurança se outro CD trocar o origin durante a operação.

O PR [#38](https://github.com/vyracare/vyracare-infra-pipes-angular/pull/38) foi integrado em `main` no commit `991cc5d89d2d14bdf47fcbe07d9f341842b32686`. O dispatcher agora chama #37 em `27dea56945a10bb322e870193bb2d2af755c86b0`; o check [run #50671619358](https://github.com/vyracare/vyracare-infra-pipes-angular/actions/runs/50671619358) passou. A suíte no head do PR passou 59/59 localmente e o workflow manual [run #50671455450](https://github.com/vyracare/vyracare-infra-pipes-angular/actions/runs/50671455450) também passou.

O release Dev [run #50671541480](https://github.com/vyracare/vyracare-infra-pipes-angular/actions/runs/50671541480) confirmou com sucesso o run/ID/digest do artefato e preparou os bytes verificados. A etapa de release falhou ao assumir OIDC: `Not authorized to perform sts:AssumeRoleWithWebIdentity`. A etapa que faria a operação ficou `skipped`; portanto não houve escrita em S3, publicação Native nem invalidação CloudFront. A inspeção read-only confirmou que, além da trust ainda fixada no SHA antigo, as policies `ReadShell` e `ReplaceOnlyCurrentIndex` permitiam apenas os índices timestamp de 15/12.

O PR [#39](https://github.com/vyracare/vyracare-infra-pipes-angular/pull/39) foi integrado no commit `992fca0e50ae585b94402f71d1513e919ef27117`; o check CI [run #50672753995](https://github.com/vyracare/vyracare-infra-pipes-angular/actions/runs/50672753995) passou. O plano novo, recalculado contra o state protegido `vyracare-terraform-state-510253726006/native-federation/shell/roles/terraform.tfstate`, apresentou exatamente `0 to add, 6 to change, 0 to destroy`, sem drift: três trusts atualizadas para workflow SHA `27dea56945a10bb322e870193bb2d2af755c86b0` e três policies para o padrão do ambiente com `?` × 14 (`/<14 chars>/index.html`, `/blue/<14 chars>/index.html`, `/green/<14 chars>/index.html`). O apply foi executado com esse plano salvo e concluiu `0 added, 6 changed, 0 destroyed`; não houve outros recursos nem mudanças. Leitura posterior via IAM confirmou os três `sub`/`ref`/`aud`, o SHA novo, os ARNs de index por ambiente e a condição `If-Match`.

Após o apply, foi executado um único publish Native Dev, [run #50673438268](https://github.com/vyracare/vyracare-infra-pipes-angular/actions/runs/50673438268), usando o artefato validado. O workflow terminou com sucesso. O resumo do release registrou `activeSha=f0c0e4afffe3fad8ab9ba8838eef3f9a242c66ceb1f0e1c01d669e09cb8a0d7b`, `previousSha=d940ecbdd4c46e7a3f2a0e77d7304894f078d7f2551fe11d93fcd5a4929db55b` e invalidação `ICOCTQHRXO0ZYU2LRQ9KFE92DZ`.

A distribuição CloudFront Dev `E1LO39H4YR2SCZ` permaneceu `Deployed` com `OriginPath=/20261220192010`. GET público para `/`, `/login` e `/dashboard` retornou HTTP 200; cada resposta corresponde ao index Native ativo, com SHA-256 `f0c0e4afffe3fad8ab9ba8838eef3f9a242c66ceb1f0e1c01d669e09cb8a0d7b`.

Os cinco ponteiros Dev em `/pointers/dev/current.json` retornaram HTTP 200. Os `nativeEntry` absolutos indicados por eles, em `/releases/dev/<source>/<digest>/native/remoteEntry.json`, também retornaram HTTP 200. Os manifests foram `vyracare-app-dashboard-mfe`, `vyracare-app-user-mfe`, `vyracare-app-profile-mfe`, `vyracare-app-proceedings-mfe` e `vyracare-app-finance-mfe`; todos expõem `./App` e `./Routes`. Os 149 assets referenciados pelos cinco manifests foram verificados e responderam HTTP 200. Uma requisição a `/remoteEntry.json` na raiz do domínio remoto retorna 403 porque o arquivo é versionado sob o caminho `nativeEntry` do ponteiro. Isso confirma disponibilidade dos artefatos e ponteiros públicos, não a execução de uma sessão autenticada.

## Merge HML do shell, republish Native Dev e release Native HML

O shell PR [#179](https://github.com/vyracare/vyracare-app-shell/pull/179) foi integrado em `develop` no merge `8ae97e5876a4917b878e1008904d669cfe6bebc7`. O CD Webpack automático [run #50676851981](https://github.com/vyracare/vyracare-app-shell/actions/runs/50676851981) terminou com sucesso e mudou o origin padrão Dev para `/20261220203750`; a distribuição `E1LO39H4YR2SCZ` está `Deployed`. O run confiável Dev [#50676234251](https://github.com/vyracare/vyracare-app-shell/actions/runs/50676234251) construiu o artefato usado na recuperação: ID `17385974252`, nome `native-dev-versioned-web-8ab8edf6b8d3d4c58393167cd86005217e8b69e5`, digest `sha256:f26509fc236cb3b2c4a12044ae30a59a0766b1358f36b769aafe44b7ff1b9c85`.

O republish Native Dev [run #50677318548](https://github.com/vyracare/vyracare-infra-pipes-angular/actions/runs/50677318548) terminou com sucesso. Seu resumo confirmou `activeSha=5e34c1abee1e1f2877ef3fdfcef40659be5102548673be904076adff2e425500`, `previousSha=d940ecbdd4c46e7a3f2a0e77d7304894f078d7f2551fe11d93fcd5a4929db55b` e invalidação `I3Q9TPTUKLHG4Y47H76N6G0TPZ`. Leitura posterior confirmou CloudFront `Deployed`, origin padrão `/20261220203750`, e GET HTTP 200 para `/`, `/login` e `/dashboard`, todos com o SHA ativo `5e34c1abee1e1f2877ef3fdfcef40659be5102548673be904076adff2e425500`. Os cinco pointers Dev e seus manifests continuaram HTTP 200 com nomes esperados e `./App`/`./Routes`.

O release Native HML [run #50677677329](https://github.com/vyracare/vyracare-infra-pipes-angular/actions/runs/50677677329) terminou com sucesso. O resumo registrou `activeSha=0967313a306ebfe29ae9fe52e135397628f791495b353ad94d1f59a3aa094e1b` e invalidação `I49BBBBZEVL58WH0UACF3XAR2A`. A distribuição `E21HSV0KJOY9DD` está `Deployed`, com `OriginPath=/blue/20261220065111`. GET público para `/`, `/login` e `/dashboard` retornou HTTP 200 e SHA-256 `0967313a306ebfe29ae9fe52e135397628f791495b353ad94d1f59a3aa094e1b`.

Os cinco pointers HML e os `nativeEntry` versionados atuais foram conferidos por HTTPS: todos retornam HTTP 200, os manifests declaram os nomes esperados abaixo e expõem `./App` e `./Routes`.

| Remote esperado | Host Native HML | Manifest `name` confirmado |
| --- | --- | --- |
| Dashboard | `d15yqd5pbrwdud.cloudfront.net` | `vyracare-app-dashboard-mfe` |
| Usuários | `d2bd6w4o0b92ro.cloudfront.net` | `vyracare-app-user-mfe` |
| Perfil | `d2o78hztoi8xc.cloudfront.net` | `vyracare-app-profile-mfe` |
| Procedimentos | `d2r7wwi7l31m8c.cloudfront.net` | `vyracare-app-proceedings-mfe` |
| Financeiro | `d1iy4ytzngbghf.cloudfront.net` | `vyracare-app-finance-mfe` |

Não houve smoke autenticado em Dev ou HML: nenhuma sessão/token válido de usuário foi usado nesta verificação. Produção não recebeu Native shell dispatch.

## Pendências

1. Executar smoke autenticado no Dev com uma sessão/token válido, cobrindo shell e as rotas dos cinco MFEs. A publicação e os endpoints públicos foram verificados, mas não houve sessão/token válido neste passe.
2. Executar smoke autenticado em HML e validar recuperação/rollback com sessão válida. O release público e os cinco remote manifests foram verificados, mas ainda não houve smoke autenticado.
3. Preparar e revisar separadamente o build/artefato imutável Native de produção. Só depois do smoke autenticado HML, despachar produção e validar index, remotes, smoke autenticado e rollback.

O PR documental #196 contém um retrato anterior e incorreto sobre role, secret e CI; esta nota o substitui. O estado atual comprova release Native público em Dev e HML, mas não comprova fluxos autenticados nem publicação de shell Native em produção.
