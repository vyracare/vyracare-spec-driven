# Native Federation: correção do harness Chromium — 15/12/2026

## Estado desta etapa

Os cinco microfrontends foram compilados a partir de SHAs capturados dos respectivos ramos `develop`, e a provenance por arquivo foi gerada. A validação Chromium do run `49661879009` falhou antes de confirmar os remotes. A causa foi localizada no servidor estático do próprio piloto: o pacote tinha os arquivos sob `native/`, mas o harness removia esse segmento da URL e respondia como se o arquivo estivesse na raiz do pacote.

A correção foi proposta no [PR #153 do shell](https://github.com/vyracare/vyracare-app-shell/pull/153), commit `52d8fb9`. A CI de PR [#49668179780](https://github.com/vyracare/vyracare-app-shell/actions/runs/49668179780) passou. A execução manual Chromium pós-integração continua pendente; por isso, os remotes atuais ainda não estão marcados como validados.

## SHAs capturados e saída dos builds

| MFE | SHA exato de `develop` | Diretório detectado | `remoteEntry.json` de origem | Caminho incluído no pacote |
| --- | --- | --- | --- | --- |
| Dashboard | `acda6282b8b0d4870272cb5fea2e16db8c322372` | `vyracare-app-dashboard-mfe/dist/native-dashboard/browser` | `browser/remoteEntry.json` | `native/remoteEntry.json` |
| Pacientes / User | `99112c90a2d231d5a9b8a262c7df4485b0dca050` | `vyracare-app-user-mfe/dist/native-user/browser` | `browser/remoteEntry.json` | `native/remoteEntry.json` |
| Perfil | `29bcd7dd3d6c9d2e0104ae3d1818443f0d0090e0` | `vyracare-app-profile-mfe/dist/native-profile/browser` | `browser/remoteEntry.json` | `native/remoteEntry.json` |
| Procedimentos | `a1b904ad33102ace4e6723bca7db29199830b583` | `vyracare-app-proceedings-mfe/dist/native-proceedings/browser` | `browser/remoteEntry.json` | `native/remoteEntry.json` |
| Financeiro | `3ae472b04bb3af9866e0623d6dd9ada907254120` | `vyracare-app-finance-mfe/dist/native-finance/browser` | `browser/remoteEntry.json` | `native/remoteEntry.json` |

O destino temporário de empacotamento no runner é `$RUNNER_TEMP/native-current-packages/<remote>`. A execução `49661879009` não persistiu esses diretórios após o job e não fez upload de artifact: `upload_artifact=false`.

## Falha e causa

O run [#49661879009](https://github.com/vyracare/vyracare-app-shell/actions/runs/49661879009) passou por captura estável dos cinco SHAs, acesso de leitura ao CodeArtifact, instalação das dependências, builds do shell e dos cinco MFEs, empacotamento e verificação de provenance/digests. O resumo de pacote confirmou, para todos, a origem `browser/remoteEntry.json` e o caminho empacotado `native/remoteEntry.json`.

O smoke Chromium expirou esperando `Visao geral da clinica`. O seletor não estava desatualizado: esse texto está presente no template do dashboard no SHA `acda6282b8b0d4870272cb5fea2e16db8c322372`. A incompatibilidade estava entre o URL que o shell solicita — `/releases/dev/<sha>/<digest>/native/remoteEntry.json` — e o mapeamento do harness. O processo cortava `/native/` e tentava servir `<bundle>/remoteEntry.json`, que não existe. O entry real está em `<bundle>/native/remoteEntry.json`; a resposta incorreta impedia carregar o remote e o título não aparecia.

## Correção e validação

O PR #153:

- preserva o diretório `native/` ao traduzir URLs versionadas em caminhos locais;
- adiciona teste de integração para o entry JSON, seu módulo JS relativo e o pointer sem cache;
- registra no Chromium smoke o URL final, título, texto da página, erros de console e JavaScript, requests com falha, respostas HTTP inválidas e status dos remote entries quando um wait expira;
- inclui teste do servidor e verificação sintática do script Chromium na CI de PR.

Validação local: 12 testes Node passaram; `node --check` do servidor, teste e smoke passou; `git diff --check` passou. A CI de PR #153 também passou no job `package-tests`; os jobs manuais que acessam secrets foram pulados no evento de PR.

## Limites e próximo passo

- Fazer a revisão e integração do PR #153 na branch experimental.
- Executar novamente o workflow manual para os heads atuais com `upload_artifact=false` e confirmar o smoke dos cinco remotes e os cenários de permissão.
- Se esse smoke passar, avaliar separadamente a persistência do artifact imutável. Nenhum artifact foi enviado nesta etapa.
- Nenhum deploy ou promoção de ambiente ocorreu. O workflow só leu o CodeArtifact para dependências e construiu arquivos dentro do runner; não alterou IAM, S3 ou CDN.

Este registro substitui, para a geração e validação dos bundles atuais, a pendência anterior em `native-current-head-artifact-generation-2026-12-15.md`. A conclusão de validação dos remotes depende do novo smoke Chromium pós-integração.
