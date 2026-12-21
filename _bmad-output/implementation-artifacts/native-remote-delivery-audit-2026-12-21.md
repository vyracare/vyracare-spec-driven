# Auditoria da entrega Native dos cinco remotes — 21/12/2026

## Estado público de pointers e cache

Foi feito um GET somente leitura em cada pointer Dev, HML e produção, seguido pelo nativeEntry apontado. Os 15 pointers e 15 manifests retornaram HTTP 200. Os manifests correspondem aos cinco nomes esperados — dashboard, user, profile, proceedings e finance — e expõem ./App e ./Routes.

| Ambiente | Pointers e nativeEntry |
| --- | --- |
| Dev | 5/5 HTTP 200 |
| HML | 5/5 HTTP 200 |
| Produção | 5/5 HTTP 200 |

As respostas dos pointers retornam Cache-Control: no-cache. As entradas versionadas retornam Cache-Control: public, max-age=86400, immutable. O teste enviou Origin https://localhost e todas as respostas retornaram Access-Control-Allow-Origin: *. O conteúdo verificado é manifesto e pacote JavaScript público; isso não é uma barreira de autorização de API nem valida uma sessão de usuário.

A melhoria de auditoria foi integrada pelo [PR infra #45](https://github.com/vyracare/vyracare-infra-pipes-angular/pull/45), merge commit `08e4b4811eb5458a1de924923eba46f01bcdb664` (head do PR `86e494b9058ab86b854a323711788adfd9a69985`). O workflow manual/semanal valida as 15 combinações sem AWS, OIDC, secrets ou escrita. Os quatro testes Node passaram localmente e a execução GitHub [#50752211523](https://github.com/vyracare/vyracare-infra-pipes-angular/actions/runs/50752211523) passou; o probe público local marcou 15/15. O workflow não verifica todos os bytes dos assets, rotas autenticadas, CSP do shell ou comportamento do rollback.

## Entrega e recuperação por MFE

Leitura das três definições de workflow em main nos cinco repositórios mostrou que `.github/workflows/native-build-validation.yml` executa `build:native:dev`; `.github/workflows/publish.yml` chama o CD Angular genérico e o arquivo existente `.github/workflows/roolback.yml` (grafia usada nos cinco repositórios) chama `rollback-generic.yml`. O rollback genérico troca o OriginPath da distribuição e invalida CloudFront, mas não substitui o arquivo Native pointers/<environment>/current.json. Não encontrei nesta cadeia uma publicação versionada Native por MFE nem um rollback atômico do pointer Native.

Os pointers e manifests atuais estão saudáveis, mas isso não demonstra que uma nova versão dos cinco MFEs será produzida, promovida e revertida pela cadeia de releases aberta. Os cinco PRs de release permanecem abertos e CLEAN, com jobs de publicação Dev e criação de branches versionadas verdes: Shell [#190](https://github.com/vyracare/vyracare-app-shell/pull/190), Dashboard [#73](https://github.com/vyracare/vyracare-app-dashboard-mfe/pull/73), User [#64](https://github.com/vyracare/vyracare-app-user-mfe/pull/64), Profile [#57](https://github.com/vyracare/vyracare-app-profile-mfe/pull/57) e Proceedings [#52](https://github.com/vyracare/vyracare-app-proceedings-mfe/pull/52). Esses checks não substituem o smoke autenticado e não foram tratados como liberação para integrar ou promover os PRs.

## Gates restantes

As instruções de configuração dos quatro secrets de login e o requisito de conta Administrator estão em [native-smoke-auth-secret-setup-2026-12-21.md](native-smoke-auth-secret-setup-2026-12-21.md), integradas no spec-driven #229. Ainda falta o usuário configurar as credenciais diretamente nos environments e passar o smoke Android autenticado em Dev e depois HML. O run anterior #50738860874 usou o JWT fallback e falhou antes de abrir o emulador; não prova o fluxo novo de login por email/senha.

Depois dos smokes, a cadeia de entrega Native dos remotes precisa de uma decisão/implementação própria para build imutável, publicação condicional de pointer, controle de concorrência e rollback de current.json. A auditoria #45 monitora a saúde pública e não substitui essa entrega. Não houve merge dos cinco PRs nem alteração de ambiente nesta auditoria.
