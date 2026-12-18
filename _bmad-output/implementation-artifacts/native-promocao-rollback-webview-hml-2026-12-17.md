# Promoção e rollback do Native Federation em homologação

Os cinco microfrontends foram compilados para HML nas mesmas revisões que passaram no navegador e no Android de Dev. Cada pacote contém a entrada Webpack, o manifesto Native e um plano versionado. A esteira verificou os endpoints da configuração HML. [Build dos cinco pacotes](https://github.com/vyracare/vyracare-app-shell/actions/runs/50186273822).

## Entrega dos remotos

O Terraform criou 35 recursos nos cinco destinos S3/CloudFront isolados e 20 recursos para as suas roles e políticas OIDC. Os dois planos registraram zero alterações e zero destruições. O Access Analyzer inspecionou 20 políticas sem erros ou alertas de segurança. A confiança exige o repositório, a branch permitida, o environment `nf-oidc-hml-pilot`, a audiência STS e o workflow reutilizável fixado por SHA. [Destinos](https://github.com/vyracare/vyracare-infra-pipes-angular/commit/5ad54d4a5028e2f61e5ef2e34f6b5cd82c79262c), [workflows](https://github.com/vyracare/vyracare-infra-pipes-angular/commit/fbe4283164037face0225c727d151850872bc1b0), [roles](https://github.com/vyracare/vyracare-infra-pipes-angular/commit/79d762ec3e1b54778f73c86fc3df14cc21986e6c).

| Módulo | CloudFront isolado de HML | Workflow real |
| --- | --- | --- |
| Dashboard | `d15yqd5pbrwdud.cloudfront.net` | [50187715320](https://github.com/vyracare/vyracare-app-dashboard-mfe/actions/runs/50187715320) |
| Usuários e pacientes | `d2bd6w4o0b92ro.cloudfront.net` | [50187715922](https://github.com/vyracare/vyracare-app-user-mfe/actions/runs/50187715922) |
| Perfil e funcionários | `d2o78hztoi8xc.cloudfront.net` | [50187714063](https://github.com/vyracare/vyracare-app-profile-mfe/actions/runs/50187714063) |
| Procedimentos | `d2r7wwi7l31m8c.cloudfront.net` | [50187715931](https://github.com/vyracare/vyracare-app-proceedings-mfe/actions/runs/50187715931) |
| Financeiro | `d1iy4ytzngbghf.cloudfront.net` | [50187714176](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/50187714176) |

Cada workflow verificou o SHA-256 do ZIP original, enviou o pacote e promoveu `pointers/hml/current.json` com suas próprias roles.

## Shell público e rollback

O shell `192ed7c` foi compilado para os cinco CloudFronts de HML. O pacote versionado, artefato `17176689172`, teve o SHA-256 `402befb85c603353870bb45cba7aa087436cdf9041c4486ad05b2e0b060aedfd` verificado antes do upload de 39 objetos. O comportamento `/shell-releases/hml/*` ficou restrito à distribuição HML. O índice padrão continuou no caminho de origem `/blue/20261215111038`. [Build](https://github.com/vyracare/vyracare-app-shell/actions/runs/50187377001).

O teste autenticado de prévia conferiu os 39 hashes pela CDN. Depois do corte do índice com ETag, o Chromium abriu diretamente Dashboard, Pacientes, Funcionários, Procedimentos e Financeiro no shell público. Cada teste conferiu o manifesto Native, a resposta da API de HML e a tela renderizada. Com o índice Native ativo, outra sessão carregou o HTML Webpack anterior e os cinco remotos Webpack e APIs de HML seguiram respondendo.

A reversão restaurou o índice Webpack pelo backup privado, SHA-256 `1883b8cddb6ff4cb1e2142f381ac431999d17768b625fae56ff6d0cf2695adec`. Durante a reversão, o manifesto Native do shell permaneceu acessível no caminho imutável. Depois, voltou a servir o índice Native, SHA-256 `b79b3fb146f1f809b06e93b93ca810834c5b567da330eb9502d66cec57e82ace`, e o teste autenticado das cinco rotas passou novamente. Invalidações `IB1IEIRZ7TLNUMWNKWQ09GU7Q1`, `I63VPGOKM90KMTLPYMYQYN750D` e `I4YECBD4NVDG9I7PALR20RLONZ`.

## Android e esteira compartilhada

O APK debug, composto a partir do mesmo build de HML, executou as cinco rotas em Android API 35, consultou as APIs autenticadas e baixou os cinco manifestos do CloudFront. Ao terminar, a sessão temporária foi removida do GitHub. O teste cobre a WebView do APK diagnóstico. O canal OTA e o app publicado na Play Store continuam pendentes nesta migração. [Teste Android](https://github.com/vyracare/vyracare-app-mobile/actions/runs/50202383904).

A limpeza do CD Angular passou a identificar somente diretórios Webpack com timestamp de 14 dígitos. Os prefixos `shell-releases` e `shell-rollback` ficam fora da limpeza. Com mais de uma origem no CloudFront, a publicação e o rollback usam a origem escolhida pelo comportamento padrão. [Preservação de diretórios](https://github.com/vyracare/vyracare-infra-pipes-angular/pull/29), [Seleção de origem](https://github.com/vyracare/vyracare-infra-pipes-angular/pull/30).

O corte do índice do shell foi operado com ETag e backup. A incorporação à esteira, o ensaio de retenção, a validação do app da loja e os testes e a promoção de produção constam no checklist. [Checklist](checklist-fechamento-migracao.md).
