# Captura e smoke dos bundles Native atuais — 2026-12-23

## Resultado

A execução manual [#51255857878](https://github.com/vyracare/vyracare-app-shell/actions/runs/51255857878), no commit do shell `b16a4d1e64a820598bbaa6b280570730c9d03ef6` da branch `experiment/native-five-remote-ci`, concluiu com sucesso a captura dos heads, a compilação, o empacotamento com proveniência e o smoke Chromium dos cinco remotes. O passo Chromium executou o smoke geral e a checagem específica de Financeiro.

Entradas: `plan_dual_release=false`, `upload_artifact=false`. A execução não enviou artefatos, não chamou S3/CloudFront para publicação e não promoveu nenhum ambiente. A opção Webpack dual também não foi executada. O build usou Node `26.15.1` e o pacote privado `@vyracare/design-system@2.2.0-dev.7.1`.

Na sequência, o [PR #220](https://github.com/vyracare/vyracare-app-shell/pull/220) corrigiu o alvo de build para `build-webpack:dev` e passou a verificar o `index.html` no caminho esperado antes do empacotamento. O PR foi integrado em `experiment/native-five-remote-ci` no commit `eccf5cd6d928ad3d4fdc85d1389a037ca394e01c`; os checks de pacote, build Angular, testes Angular e `open-pr-develop` passaram.

A execução manual [#51259077369](https://github.com/vyracare/vyracare-app-shell/actions/runs/51259077369), nesse commit, passou pela captura dos cinco heads, build Native, proveniência, build Webpack dual e planos locais de publicação versionada de Dev. O Chromium passou nos cinco remotes Native e nos cinco Webpack. Entradas: `plan_dual_release=true`, `upload_artifact=false`. Os planos e arquivos existiram somente no runner; nenhum bundle foi retido ou enviado a S3/CloudFront e nenhum ambiente foi promovido.

## Snapshot de origem

O auditor leu cada ref duas vezes e obteve os mesmos SHAs. Todas as entradas estavam marcadas `historical-pin` porque o head atual diferia do commit presente no lock usado pelo piloto.

| Remote | Ref configurada | Commit no lock | Head capturado |
| --- | --- | --- | --- |
| Dashboard | `develop` | `a5c842107308a868d6bc3a30a65f5cb4b69353c1` | `38dbe95ed40c5f354859fef6178d2545884b1c7f` |
| User | `main` | `a1a095dbf763ce8e94dbd50030bdfefb1154f2b0` | `ac274a056c1c7c70cda04e63196101b055704349` |
| Profile | `main` | `25719411eb9629448bd884401918f3092803dab3` | `06229924073cd0201c0262c959dc1a1304348179` |
| Proceedings | `main` | `f1cd543219c18e9c69f0da3f7b5e36aaa20e1272` | `a1d790d39429afc029b34f5f1406f1ec945e729f` |
| Finance | `main` | `ca78deb42ee067be7f708d0afb358e785d351164` | `85f59c16d28cda9c83fb70f10fd3afa0ffaed3b2` |

The workflow built the captured heads and wrote per-file provenance into runner storage. Because artifact upload was disabled, no retained downloadable bundle corresponds to this run. The captured hashes are evidence for this run only; the source refs may move later.

## Correções necessárias para executar o smoke

O auditor configurava `develop` para Dashboard, User, Profile e Proceedings. A API do GitHub retornou 404 para User, Profile e Proceedings porque esses repositórios não têm branch `develop`; seus heads de origem foram configurados como `main`. O empacotador também aceitava apenas `develop` para os remotes diferentes de Finance e foi alinhado à mesma matriz de refs.

- PR [#216](https://github.com/vyracare/vyracare-app-shell/pull/216), commit de merge `4779f17bb6d5380d2a4981a4b35b8abb5998b371`: captura das refs existentes e testes.
- PR [#218](https://github.com/vyracare/vyracare-app-shell/pull/218), commit de merge `b16a4d1e64a820598bbaa6b280570730c9d03ef6`: validação do empacotador alinhada às refs capturadas.
- PR [#220](https://github.com/vyracare/vyracare-app-shell/pull/220), commit de merge `eccf5cd6d928ad3d4fdc85d1389a037ca394e01c`: compila o alvo Webpack explicitamente e verifica a localização da saída antes de empacotar.
- Os três PRs foram integrados apenas em `experiment/native-five-remote-ci`. Os checks Angular, unitários e de pacote passaram; ainda não foram integrados em `main`.

## Limites e próximos gates

Os runs #51255857878 e #51259077369 demonstram que os cinco heads capturados compilam e passam os smokes isolados em Chromium nos formatos Native e Webpack com as dependências observadas. Não demonstram que esses heads estão aprovados para release, pois os cinco divergem dos pins. Também não demonstram autenticação real no app, isolamento tenant, fluxo de API Finance, WebView Android, upload imutável, upload/promote via OIDC, cache de CloudFront, HML, produção ou rollback de ambiente.

Antes de promover: integrar o conjunto Native no branch de entrega, revisar os cinco heads e definir commits aprovados, produzir e reter um artefato imutável, executar upload e promoção Dev com OIDC, validar Android e autenticação; só então seguir HML e produção com cache, rollback e evidência da mesma versão.
