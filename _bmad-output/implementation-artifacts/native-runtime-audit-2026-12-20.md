# Auditoria Native Federation: shell, cinco MFEs e pointers

Data da leitura: 20/12/2026. Esta auditoria é somente leitura; não houve alteração em IAM, secrets ou ambientes.

## Resultado por camada

| Camada | Estado confirmado | Evidência |
| --- | --- | --- |
| Cinco MFEs | Todos têm `@angular-architects/native-federation@22.3.2`, Angular Core 22.3.4 e targets `build-native`/`native-esbuild`; o `build` padrão ainda usa Webpack. | Leitura de `package.json` e `angular.json` da branch `main` nos cinco repositórios. |
| Artefatos e shell Native em Dev | O Native recovery #50680605774 publicou SHA `4a1980f6591c70495e2962d2a3efa3fe9d42960ae065a24a9c126d21733fc556` e os cinco pointers/entries Dev seguem HTTP 200; porém o CD Webpack #50681130249 voltou a trocar a raiz pública para SHA `d940ecbdd4c46e7a3f2a0e77d7304894f078d7f2551fe11d93fcd5a4929db55b`. É necessário reativar Native Dev. | Leitura CloudFront/HTTP e logs de recovery/CD; [evidência detalhada](native-shell-dev-artifact-originpath-2026-12-20.md). |
| Shell `develop` | Usa `loadFederatedRoutes`/`NATIVE_FEDERATION` com fallback legado `loadRemoteModule`; Dev, HML e produção têm pointers Native configurados, cada ambiente com target de build isolado. | `src/app/app.routes.ts` e environment files após merges #179/#181. |
| Shell Dev publicado | Houve releases Native Dev confirmados e recovery #50680605774; depois, o CD Webpack #50681130249 voltou a atualizar a raiz e sobrescreveu o index Native. Outro artifact confiável Dev está pronto para reativação, sem dispatch até aqui. | Releases #50673438268/#50677318548/#50680605774 e CD #50681130249; [evidência detalhada](native-shell-dev-artifact-originpath-2026-12-20.md). |
| HML e produção | Os domínios Native dedicados têm 10 pointers/entries válidos e os 298 assets do conjunto HML/produção foram verificados. Shell Native HML está publicado com hash `08259e...`; a config/build Production foi integrada via #181 e o artifact CI passou, sem release Native de produção. | `scripts/native-shell-csp-origins.json`, environment files, workflows/builds e leitura HTTP de 20/12/2026. |
| OTA Android | O shell #183 agora produz mobile-shell-dist Native para Dev/HML/Production (IDs 17388431565, 17388201502, 17388745207), mas o OTA #50681260487 publicou o artifact Webpack do CD #50681130249. PR mobile #13 integrou o diagnóstico WebView; smoke Dev segue bloqueado por JWT ausente. | PR mobile #13, OTA #50681260487 e diagnóstico #50681519127. |

## Pointers Dev observados

| Remote esperado | Revisão | `remoteEntry.json` |
| --- | --- | --- |
| `vyracare-app-dashboard-mfe` | `a959d676-d445-40d0-82a8-098abcc9463c` | [pointer](https://d2pa8v44197z59.cloudfront.net/pointers/dev/current.json) |
| `vyracare-app-user-mfe` | `3d7768a4-1689-4af0-a360-bf8c30fe2bea` | [pointer](https://d2710smrq75ddz.cloudfront.net/pointers/dev/current.json) |
| `vyracare-app-profile-mfe` | `7f8b6321-8f14-4a62-93b2-bf8f0fe95184` | [pointer](https://d1lpmzrhig7ps0.cloudfront.net/pointers/dev/current.json) |
| `vyracare-app-proceedings-mfe` | `99cd3ff1-aeb9-49a5-a5f4-797691bafa8d` | [pointer](https://ditp5s2gar1bq.cloudfront.net/pointers/dev/current.json) |
| `vyracare-app-finance-mfe` | `1bdc1239-0dc4-46d2-84cf-c90c9d9c76e1` | [pointer](https://d1kcvdw68tlji9.cloudfront.net/pointers/dev/current.json) |

Cada `current.json` e o `nativeEntry` indicado foram lidos por HTTPS após o publish Native Dev. Os cinco manifests retornaram HTTP 200, declararam os `name` acima e expõem `./App` e `./Routes`; os 149 assets referenciados nos manifests também retornaram HTTP 200. Os caminhos são versionados sob `/releases/dev/<source>/<digest>/native/remoteEntry.json`; uma requisição a `/remoteEntry.json` na raiz do domínio remoto não é o caminho do pointer.

## HML e produção

Na branch `develop`, os cinco `pointerUrl`/`allowedOrigin` do shell HML foram configurados pelo PR [#179](https://github.com/vyracare/vyracare-app-shell/pull/179), integrado no merge `8ae97e5876a4917b878e1008904d669cfe6bebc7`. O release Native HML mais recente [#50680848787](https://github.com/vyracare/vyracare-infra-pipes-angular/actions/runs/50680848787) deixou o SHA `08259e199beddf68d5498cd96d3c54860e0d563e096e87a13b5c5d44618c0c3e` ativo, invalidation `IEQTUTNYIV67CZ95U657ADC1TF`; os três caminhos principais retornam HTTP 200 e os cinco pointers/entries atuais têm nomes esperados com `./App`/`./Routes`. Os domínios Native dedicados HML/produção têm 10 pointers/entries válidos e os 298 assets do conjunto foram verificados com HTTP 200/CORS. O PR [#181](https://github.com/vyracare/vyracare-app-shell/pull/181) integrou os cinco production pointers e target build; o artefato CI passou, mas não houve release Native de produção.

| Remote | Native HML | Native produção |
| --- | --- | --- |
| Dashboard | `d15yqd5pbrwdud.cloudfront.net` | `d3sds5ygadkhv7.cloudfront.net` |
| Usuários | `d2bd6w4o0b92ro.cloudfront.net` | `d4k830p3xjyw0.cloudfront.net` |
| Perfil | `d2o78hztoi8xc.cloudfront.net` | `d3n9hgo8cj0zs0.cloudfront.net` |
| Procedimentos | `d2r7wwi7l31m8c.cloudfront.net` | `d3rrv346gf00mj.cloudfront.net` |
| Financeiro | `d1iy4ytzngbghf.cloudfront.net` | `d1e1d7c97pcu7b.cloudfront.net` |

## PRs, CI e bloqueios

- [Shell PR #176](https://github.com/vyracare/vyracare-app-shell/pull/176) foi integrado em `develop`; o build confiável e Jest passaram no [run #50668258805](https://github.com/vyracare/vyracare-app-shell/actions/runs/50668258805), produzindo o artefato verificado descrito na evidência detalhada.
- O PR IaC #36 foi integrado e a role de leitura do CodeArtifact/AWS_ROLE_ARN do build foi aplicada/configurada. Separadamente, o PR IaC [#39](https://github.com/vyracare/vyracare-infra-pipes-angular/pull/39) foi integrado e aplicado após plano remoto sem drift (`0 add, 6 change, 0 destroy`), corrigindo as roles de release Dev/HML/produção.
- O publish Native Dev [run #50673438268](https://github.com/vyracare/vyracare-infra-pipes-angular/actions/runs/50673438268) terminou com sucesso; index, rotas públicas, pointers e remotes estão documentados na evidência detalhada. Não foi executado smoke autenticado.
- O merge #179 acionou o CD Webpack Dev [run #50676851981](https://github.com/vyracare/vyracare-app-shell/actions/runs/50676851981), que terminou com sucesso e mudou o origin padrão para `/20261220203750`; CloudFront está `Deployed`.
- O republish Native Dev [run #50677318548](https://github.com/vyracare/vyracare-infra-pipes-angular/actions/runs/50677318548) terminou com sucesso usando o artefato do trusted build #50676234251: ID `17385974252`, digest `sha256:f26509fc236cb3b2c4a12044ae30a59a0766b1358f36b769aafe44b7ff1b9c85`. Index ativo SHA-256 `5e34c1abee1e1f2877ef3fdfcef40659be5102548673be904076adff2e425500`; `/`, `/login` e `/dashboard` retornam 200 com esse hash; os cinco Dev pointers/entries seguem HTTP 200.
- O merge #181 acionou CD Webpack #50680289550; CloudFront Dev passou para origin `/20261220211034`. A recuperação Native [run #50680605774](https://github.com/vyracare/vyracare-infra-pipes-angular/actions/runs/50680605774) publicou SHA `4a1980f6591c70495e2962d2a3efa3fe9d42960ae065a24a9c126d21733fc556`, invalidation `I8E5AXWA3EZSFDZ439YP1269E`, distribuição `Deployed` e rotas principais HTTP 200; cinco Dev manifests foram revalidados.
- O merge #179 (`8ae97e5876a4917b878e1008904d669cfe6bebc7`) integrou a cadeia de build HML. Runs trusted Dev/HML #50676234251 e #50676234279, mais o check #50676355333, passaram; artefato HML ID `17386556387`, digest `sha256:113723cace0238cd58e5b09728443e1ffd847296d32bf3e2ce02c305b8343d90`.
- O release Native HML [run #50677677329](https://github.com/vyracare/vyracare-infra-pipes-angular/actions/runs/50677677329) terminou com sucesso. Active SHA `0967313a306ebfe29ae9fe52e135397628f791495b353ad94d1f59a3aa094e1b`, invalidation `I49BBBBZEVL58WH0UACF3XAR2A`; distribuição `E21HSV0KJOY9DD` está `Deployed`, `OriginPath=/blue/20261220065111`; `/`, `/login` e `/dashboard` respondem HTTP 200 com esse hash. Os cinco pointers/entries atuais retornam HTTP 200 e os manifests têm nomes esperados com `./App`/`./Routes`.
- O release Native HML [run #50680848787](https://github.com/vyracare/vyracare-infra-pipes-angular/actions/runs/50680848787) substituiu o index por SHA `08259e199beddf68d5498cd96d3c54860e0d563e096e87a13b5c5d44618c0c3e`, invalidation `IEQTUTNYIV67CZ95U657ADC1TF`; distribuição `E21HSV0KJOY9DD` está `Deployed`, `OriginPath=/blue/20261220065111`. `/`, `/login` e `/dashboard` retornam HTTP 200 com o hash ativo; os cinco pointers/entries HML atuais foram revalidados como HTTP 200, nomes esperados e `./App`/`./Routes`.
- O PR Native Production [#181](https://github.com/vyracare/vyracare-app-shell/pull/181) foi integrado no merge `4c0428cb3d4460d64bde3bee72ca0fcc8935a521`. O build confiável [#50679872984](https://github.com/vyracare/vyracare-app-shell/actions/runs/50679872984), incluindo Jest e upload, passou; artifact ID `17387389397`, digest `sha256:cb91bd183c8388a016f41765cc9d294dadae89b546a99df78119cfd8f7b43d10`. Os builds Dev/HML #50679872948/#50679872879 e PR check #50679925590 também passaram. Nenhum dispatch/release Native de produção ocorreu.
- O PR Mobile artifact [#183](https://github.com/vyracare/vyracare-app-shell/pull/183) foi integrado no merge `9494c21ba5cc4ff347749f9a7ab2e1233c12b9ab`; builds confiáveis Dev/HML/Production #50680888805/#50680888847/#50680888859 e check #50680915610 passaram. Artifact `mobile-shell-dist` Dev/HML/Prod IDs `17388431565`, `17388201502`, `17388745207`. O shell release #50681130249 publicou Webpack Dev, origin `/20261220211820`, index hash `d940ec...`; o OTA mobile [#50681260487](https://github.com/vyracare/vyracare-app-mobile/actions/runs/50681260487) terminou em `success`, canal `dev`, source-run #50681130249 e bundle `9494c21ba5cc-50681130249`. Não consumiu o Native artifact.
- O PR documental anterior [spec-driven #191](https://github.com/vyracare/vyracare-spec-driven/pull/191) está integrado em `main` pelo merge `0255d31ef9a017e39608aaed89eb79f961a50bc3`.

## Próximos passos

1. Armazenar temporariamente NATIVE_DEV_TEST_JWT no environment Dev do app-mobile e repetir o diagnóstico Android; a attempt 2 do #50681519127 compilou o APK, mas o smoke de emulador falhou por variável vazia. A attempt 1 falhou antes dos steps do emulador. As policies agora permitem main; Dev preserva experiment/native-dev-webview-20261217 e HML preserva experiment/native-hml-webview-20261217. O PR mobile #14 (merge a770b7b338f652781a21f3dffa08537715099128, CI #50682289450 verde) adicionou preflight JWT antes do emulador.
2. Disponibilizar NATIVE_HML_TEST_JWT diretamente no environment HML do app-mobile, executar smoke autenticado e validar recuperação/rollback; o job HML do diagnóstico foi pulado.
3. Depois do smoke autenticado HML, promover produção e confirmar smoke autenticado e rollback; #181 já integrou a configuração/build, mas ainda não houve release Native de produção.
4. Avaliar a integração do artefato Native ao `Publish Web Update` do app mobile. Não publicar OTA HML/produção com o bundle Native até executar smoke em emulador Android; esta passagem não acessou chave privada de assinatura.

Estado atual: **5/5 remote pointers/entries Native Dev/HML respondem HTTP 200 e os 149 assets Dev foram verificados. HML está com Native ativo e SHA 08259e199beddf68d5498cd96d3c54860e0d563e096e87a13b5c5d44618c0c3e, invalidação IEQTUTNYIV67CZ95U657ADC1TF; Dev está em Webpack após #50681130249 e exige Native recovery. O candidato é #50680888805, ID 17388102628, digest sha256:6dc09caa6696da3a7efeac9e341a68641702b6b727e723c5256f742fe76f5488. Smokes autenticados Dev/HML e rollback continuam pendentes.**

## OTA Android

O app mobile publica OTA pelo fluxo `Publish Web Update`, que consome o artefato `mobile-shell-dist`. O PR shell [#183](https://github.com/vyracare/vyracare-app-shell/pull/183), integrado em `9494c21ba5cc4ff347749f9a7ab2e1233c12b9ab`, acrescentou esse artifact aos builds Native Dev/HML/Production. No run Native #50680888805 (Dev), #50680888847 (HML) e #50680888859 (Production), os IDs dos artifacts mobile-shell-dist são `17388431565`, `17388201502` e `17388745207`. Não foi publicado OTA usando esses artifacts. O CD shell Webpack #50681130249 acionou o `Publish Web Update` [run #50681260487](https://github.com/vyracare/vyracare-app-mobile/actions/runs/50681260487), que terminou com sucesso em `dev`, source-run `50681130249`, bundle `9494c21ba5cc-50681130249`; esse OTA consumiu o artifact da entrega Webpack, não Native. Os identificadores OTA registrados são Dev `8ae97e...-50676851981`, HML `7019e426010a-50593020070` e produção `60fb80f65d4c-50614112870`. Android declara min build 1/max 4 e ainda não está alinhado ao shell Native.

Pendente: executar smoke em emulador Android consumindo o bundle Native antes de qualquer OTA HML/produção Native. Nenhuma chave privada foi acessada e o `Publish Web Update` não foi invocado com o artifact Native.

O PR #183 integrou o artifact `mobile-shell-dist` nos builds Native; o workflow apenas o disponibiliza para download pela esteira mobile e não publica OTA automaticamente. A publicação Native mobile exige selecionar o source-run correto no fluxo `Publish Web Update` após smoke Android.

## Proteção e revisão no GitHub

A API organizacional /orgs/vyracare/rulesets respondeu HTTP 403 (Upgrade to GitHub Team). A leitura de 21 repositórios encontrou quatro proteções legadas de main com zero approvals exigidas e uma proteção (templates-angular) com uma aprovação; nos demais repositórios não foi encontrada proteção legada ou a leitura estava bloqueada. Rulesets de repositório acessíveis retornaram zero. O plano atual bloqueou a leitura/configuração de finance-mfe, api-tenancy, app-mobile e infra-mobile; os oito nomes/alvos originais não apareceram nesta leitura. A organização tem apenas lenin123, identidade do token atual, então o autor não pode aprovar o próprio PR e será necessário outro colaborador com escrita. Nenhuma política foi alterada; não criar alvos inferidos. GitHub informa que rulesets por repositório estão disponíveis em Free para repositórios públicos e rulesets organizacionais exigem Team.
