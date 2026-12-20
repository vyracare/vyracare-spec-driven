# Evidência do artefato Native e correção de originPath — 20/12/2026

## Situação comprovada

- A role OIDC restrita do shell foi aplicada por Terraform com state protegido; o secret `AWS_ROLE_ARN` foi configurado no repositório. O valor do secret não é incluído nesta documentação.
- O shell PR [#176](https://github.com/vyracare/vyracare-app-shell/pull/176) foi integrado em `develop`, merge commit `7c80c0934a9c7936a7d5ac79fd14a352b05f0c6e`. O PR [#177](https://github.com/vyracare/vyracare-app-shell/pull/177) foi substituído pela atualização de Design System incluída no #176 e está fechado.
- O workflow confiável [run #50668258805](https://github.com/vyracare/vyracare-app-shell/actions/runs/50668258805) passou por OIDC, autenticação CodeArtifact, `npm ci`, build Native, Jest, empacotamento e upload. O artefato verificado é `native-dev-versioned-web-457ca0e46497d4b4ad19f0e11b3904310fa54787`, ID `17383271672`, digest `sha256:2fb8d8433b585a670edc3a5b04b02a99fe4f8b4a61f15e3de44670eedff48883`. O validador oficial aceitou 37 caminhos.
- O merge do shell também acionou o CD Webpack normal de Dev, alterando o `OriginPath` root para `/20261220192010`. Isso não foi um release Native. O release Native [run #50668724395](https://github.com/vyracare/vyracare-infra-pipes-angular/actions/runs/50668724395) parou antes de qualquer escrita porque o script ainda esperava um timestamp antigo.
- No último retrato operacional recebido, as distribuições estavam `Deployed`: Dev `/20261220192010`, HML `/blue/20261220065111`, produção `/green/20261220103619`.

## Correção infra e dispatcher

O PR [#37](https://github.com/vyracare/vyracare-infra-pipes-angular/pull/37) foi integrado em `main` no commit `27dea56945a10bb322e870193bb2d2af755c86b0`. O check de PR [run #50670795323](https://github.com/vyracare/vyracare-infra-pipes-angular/actions/runs/50670795323) e o check após o merge [run #50670964056](https://github.com/vyracare/vyracare-infra-pipes-angular/actions/runs/50670964056) passaram. O código valida o formato do `OriginPath` por ambiente e deriva o `indexKey` da configuração retornada pela distribuição. A verificação repetida antes de substituir o index exige que o caminho continue igual ao inicial, para abortar com segurança se outro CD trocar o origin durante a operação.

O PR [#38](https://github.com/vyracare/vyracare-infra-pipes-angular/pull/38) atualiza o dispatcher para chamar a revisão integrada do reusable workflow e inclui um check estático do pin e dos inputs. A branch atual passa localmente 59/59 testes. O workflow manual de validação [run #50671455450](https://github.com/vyracare/vyracare-infra-pipes-angular/actions/runs/50671455450) concluiu com sucesso. Nenhuma distribuição, objeto S3, role ou secret foi alterado por #37 ou #38. Não houve dispatch Native de Dev, HML ou produção.

## Pendências

1. Concluir o CI e a revisão/integração do PR #38.
2. Depois do merge, validar o caller e verificar o index Native em Dev; publicar o artefato aprovado somente se os bytes/caminhos esperados coincidirem. Completar smoke autenticado dos cinco remotes.
3. Confirmar/instalar pointers Native para HML e produção, promover em ordem Dev → HML → produção e comprovar rollback antes de concluir a migração.

O PR documental #196 contém um retrato anterior e incorreto sobre role, secret e CI; esta nota o substitui.
