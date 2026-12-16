# Native Federation: correção e smoke Chromium sintético — 16/12/2026

## Estado desta etapa

Os cinco microfrontends foram compilados a partir de SHAs capturados dos respectivos ramos `develop`, e a provenance por arquivo foi gerada. A primeira validação Chromium, no run `49661879009`, falhou antes de confirmar os remotes porque o servidor estático do próprio piloto procurava os arquivos na raiz do pacote, embora estivessem sob `native/`. O harness foi corrigido e o smoke Chromium sintético pós-integração passou no run `49785866653`.

A correção foi integrada pelo [PR #153 do shell](https://github.com/vyracare/vyracare-app-shell/pull/153), merge SHA `1493f38c9312cc1285b53d6f0db0fbde9de10c8f`. A CI do PR [#49668179780](https://github.com/vyracare/vyracare-app-shell/actions/runs/49668179780) passou e a execução manual pós-merge [#49785866653](https://github.com/vyracare/vyracare-app-shell/actions/runs/49785866653) passou nos cinco remotes e nos cenários sintéticos descritos abaixo.

## SHAs capturados e saída dos builds

| MFE | SHA exato de `develop` | Diretório detectado | `remoteEntry.json` de origem | Caminho incluído no pacote |
| --- | --- | --- | --- | --- |
| Dashboard | `acda6282b8b0d4870272cb5fea2e16db8c322372` | `vyracare-app-dashboard-mfe/dist/native-dashboard/browser` | `browser/remoteEntry.json` | `native/remoteEntry.json` |
| Pacientes / User | `99112c90a2d231d5a9b8a262c7df4485b0dca050` | `vyracare-app-user-mfe/dist/native-user/browser` | `browser/remoteEntry.json` | `native/remoteEntry.json` |
| Perfil | `29bcd7dd3d6c9d2e0104ae3d1818443f0d0090e0` | `vyracare-app-profile-mfe/dist/native-profile/browser` | `browser/remoteEntry.json` | `native/remoteEntry.json` |
| Procedimentos | `a1b904ad33102ace4e6723bca7db29199830b583` | `vyracare-app-proceedings-mfe/dist/native-proceedings/browser` | `browser/remoteEntry.json` | `native/remoteEntry.json` |
| Financeiro | `3ae472b04bb3af9866e0623d6dd9ada907254120` | `vyracare-app-finance-mfe/dist/native-finance/browser` | `browser/remoteEntry.json` | `native/remoteEntry.json` |

O destino temporário de empacotamento no runner é `$RUNNER_TEMP/native-current-packages/<remote>`. A execução `49785866653` não persistiu esses diretórios após o job e não fez upload de artifact: `upload_artifact=false`.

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

## Smoke pós-integração — execução `49785866653`

A execução manual capturou novamente, em duas leituras estáveis, os mesmos cinco heads listados acima. Os builds e a verificação da provenance dos cinco pacotes passaram. O Chromium reportou:

- `PASS` nas rotas `/dashboard`, `/pacientes`, `/cadastro/funcionarios`, `/cadastro/procedimentos` e `/financeiro` dentro de uma sessão sintética;
- `PASS` em carregamento direto e reload de cada uma das cinco rotas;
- `PASS` no bloqueio de acesso direto a `/financeiro` para visitante anônimo e perfil `Member`;
- `PASS` no smoke financeiro de owner, leitura e acesso negado, usando claims sintéticas.

**Conclusão marcada como feita:** o smoke sintético dos cinco remotes e as verificações sintéticas de navegação e permissão passaram nessa revisão dos heads. A CI confirmou que o harness consegue carregar esses bundles no browser isolado.

**Fora do escopo e ainda não validado:** autenticação real e autorização com tokens de usuário, chamadas às APIs reais, CORS dos ambientes, uso no Android, promoção de ambientes e atualização/rollback em runtime. As APIs do browser smoke foram simuladas. O build leu o AWS CodeArtifact para obter as dependências privadas; não executou chamadas de negócio nem alterou recursos AWS. Não houve upload ou persistência dos bundles, deploy, ou promoção.

## Limites e próximo passo

- Avaliar separadamente o upload persistente dos bundles imutáveis ao GitHub Actions; ele permaneceu desativado nesta execução.
- Validar autenticação, APIs e CORS reais por ambiente, Android e promoção progressiva em outro fluxo autorizado.
- Nenhum deploy ou promoção de ambiente ocorreu. O workflow usou o CodeArtifact somente para leitura das dependências privadas; não alterou IAM, S3 ou CDN.

Este registro atualiza a pendência anterior em `native-current-head-artifact-generation-2026-12-15.md`: a validação de browser sintética foi concluída; persistência de artifacts e validações de integração reais continuam pendentes.
