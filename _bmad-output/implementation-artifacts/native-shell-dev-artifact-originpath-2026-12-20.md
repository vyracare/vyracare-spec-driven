# Evidência do artefato Native e correção de originPath — 20/12/2026

## Situação comprovada

- A role OIDC de CI do shell, restrita à leitura do CodeArtifact, foi aplicada por Terraform com state protegido; o secret `AWS_ROLE_ARN` foi configurado para o build privado. O valor do secret não é incluído nesta documentação. Essa role de build é distinta das roles de release `vyracare-native-shell-{dev,hml,production}`.
- O shell PR [#176](https://github.com/vyracare/vyracare-app-shell/pull/176) foi integrado em `develop`, merge commit `7c80c0934a9c7936a7d5ac79fd14a352b05f0c6e`. O PR [#177](https://github.com/vyracare/vyracare-app-shell/pull/177) foi substituído pela atualização de Design System incluída no #176 e está fechado.
- O workflow confiável [run #50668258805](https://github.com/vyracare/vyracare-app-shell/actions/runs/50668258805) passou por OIDC, autenticação CodeArtifact, `npm ci`, build Native, Jest, empacotamento e upload. O artefato verificado é `native-dev-versioned-web-457ca0e46497d4b4ad19f0e11b3904310fa54787`, ID `17383271672`, digest `sha256:2fb8d8433b585a670edc3a5b04b02a99fe4f8b4a61f15e3de44670eedff48883`. O validador oficial aceitou 37 caminhos.
- O merge do shell também acionou o CD Webpack normal de Dev, alterando o `OriginPath` root para `/20261220192010`. Isso não foi um release Native. O release Native [run #50668724395](https://github.com/vyracare/vyracare-infra-pipes-angular/actions/runs/50668724395) parou antes de qualquer escrita porque o script ainda esperava um timestamp antigo.
- No último retrato operacional recebido, as distribuições estavam `Deployed`: Dev `/20261220192010`, HML `/blue/20261220065111`, produção `/green/20261220103619`.

## Correção infra e dispatcher

O PR [#37](https://github.com/vyracare/vyracare-infra-pipes-angular/pull/37) foi integrado em `main` no commit `27dea56945a10bb322e870193bb2d2af755c86b0`. O check de PR [run #50670795323](https://github.com/vyracare/vyracare-infra-pipes-angular/actions/runs/50670795323) e o check após o merge [run #50670964056](https://github.com/vyracare/vyracare-infra-pipes-angular/actions/runs/50670964056) passaram. O código valida o formato do `OriginPath` por ambiente e deriva o `indexKey` da configuração retornada pela distribuição. A verificação repetida antes de substituir o index exige que o caminho continue igual ao inicial, para abortar com segurança se outro CD trocar o origin durante a operação.

O PR [#38](https://github.com/vyracare/vyracare-infra-pipes-angular/pull/38) foi integrado em `main` no commit `991cc5d89d2d14bdf47fcbe07d9f341842b32686`. O dispatcher agora chama #37 em `27dea56945a10bb322e870193bb2d2af755c86b0`; o check [run #50671619358](https://github.com/vyracare/vyracare-infra-pipes-angular/actions/runs/50671619358) passou. A suíte no head do PR passou 59/59 localmente e o workflow manual [run #50671455450](https://github.com/vyracare/vyracare-infra-pipes-angular/actions/runs/50671455450) também passou.

O release Dev [run #50671541480](https://github.com/vyracare/vyracare-infra-pipes-angular/actions/runs/50671541480) confirmou com sucesso o run/ID/digest do artefato e preparou os bytes verificados. A etapa de release falhou ao assumir OIDC: `Not authorized to perform sts:AssumeRoleWithWebIdentity`. A etapa que faria a operação ficou `skipped`; portanto não houve escrita em S3, publicação Native nem invalidação CloudFront. A inspeção read-only confirmou que, além da trust ainda fixada no SHA antigo, as policies `ReadShell` e `ReplaceOnlyCurrentIndex` permitiam apenas os índices timestamp de 15/12.

O PR [#39](https://github.com/vyracare/vyracare-infra-pipes-angular/pull/39) foi integrado no commit `992fca0e50ae585b94402f71d1513e919ef27117`; o check CI [run #50672753995](https://github.com/vyracare/vyracare-infra-pipes-angular/actions/runs/50672753995) passou. O plano novo, recalculado contra o state protegido `vyracare-terraform-state-510253726006/native-federation/shell/roles/terraform.tfstate`, apresentou exatamente `0 to add, 6 to change, 0 to destroy`, sem drift: três trusts atualizadas para workflow SHA `27dea56945a10bb322e870193bb2d2af755c86b0` e três policies para o padrão do ambiente com `?` × 14 (`/<14 chars>/index.html`, `/blue/<14 chars>/index.html`, `/green/<14 chars>/index.html`). O apply foi executado com esse plano salvo e concluiu `0 added, 6 changed, 0 destroyed`; não houve outros recursos nem mudanças. Leitura posterior via IAM confirmou os três `sub`/`ref`/`aud`, o SHA novo, os ARNs de index por ambiente e a condição `If-Match`.

Após o apply, foi executado um único publish Native Dev, [run #50673438268](https://github.com/vyracare/vyracare-infra-pipes-angular/actions/runs/50673438268), usando o artefato validado. O workflow terminou com sucesso. O resumo do release registrou `activeSha=f0c0e4afffe3fad8ab9ba8838eef3f9a242c66ceb1f0e1c01d669e09cb8a0d7b`, `previousSha=d940ecbdd4c46e7a3f2a0e77d7304894f078d7f2551fe11d93fcd5a4929db55b` e invalidação `ICOCTQHRXO0ZYU2LRQ9KFE92DZ`.

A distribuição CloudFront Dev `E1LO39H4YR2SCZ` permaneceu `Deployed` com `OriginPath=/20261220192010`. GET público para `/`, `/login` e `/dashboard` retornou HTTP 200; cada resposta corresponde ao index Native ativo, com SHA-256 `f0c0e4afffe3fad8ab9ba8838eef3f9a242c66ceb1f0e1c01d669e09cb8a0d7b`.

Os cinco ponteiros Dev em `/pointers/dev/current.json` retornaram HTTP 200. Os `nativeEntry` absolutos indicados por eles, em `/releases/dev/<source>/<digest>/native/remoteEntry.json`, também retornaram HTTP 200. Os manifests foram `vyracare-app-dashboard-mfe`, `vyracare-app-user-mfe`, `vyracare-app-profile-mfe`, `vyracare-app-proceedings-mfe` e `vyracare-app-finance-mfe`; todos expõem `./App` e `./Routes`. Uma requisição a `/remoteEntry.json` na raiz do domínio remoto retorna 403 porque o arquivo é versionado sob o caminho `nativeEntry` do ponteiro. Isso confirma disponibilidade dos artefatos e ponteiros públicos, não a execução de uma sessão autenticada.

HML e produção não foram despachados. Não houve smoke autenticado: nenhum token ou sessão válida de usuário estava disponível para essa verificação.

## Pendências

1. Executar smoke autenticado no Dev com uma sessão/token válido, cobrindo shell e as rotas dos cinco MFEs.
2. Confirmar/configurar pointers Native de HML, validar o fluxo e promover HML; depois repetir em produção, em ordem Dev → HML → produção, com smoke autenticado e rollback.

O PR documental #196 contém um retrato anterior e incorreto sobre role, secret e CI; esta nota o substitui.
