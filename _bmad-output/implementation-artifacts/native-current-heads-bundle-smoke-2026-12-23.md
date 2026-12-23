# Captura e smoke dos bundles Native atuais — 2026-12-23

## Resultado

A execução manual [#51255857878](https://github.com/vyracare/vyracare-app-shell/actions/runs/51255857878), no commit do shell `b16a4d1e64a820598bbaa6b280570730c9d03ef6` da branch `experiment/native-five-remote-ci`, concluiu com sucesso a captura dos heads, a compilação, o empacotamento com proveniência e o smoke Chromium dos cinco remotes. O passo Chromium executou o smoke geral e a checagem específica de Financeiro.

Entradas: `plan_dual_release=false`, `upload_artifact=false`. A execução não enviou artefatos, não chamou S3/CloudFront para publicação e não promoveu nenhum ambiente. A opção Webpack dual também não foi executada. O build usou Node `26.15.1` e o pacote privado `@vyracare/design-system@2.2.0-dev.7.1`.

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
- Os dois PRs foram integrados apenas em `experiment/native-five-remote-ci`. Os checks Angular, unitários e de pacote passaram; ainda não foram integrados em `main`.

## Limites e próximos gates

Este resultado demonstra que os cinco heads capturados podem compilar e passar o smoke isolado em Chromium com as dependências observadas. Não demonstra que esses heads estão aprovados para release, pois os cinco divergem dos pins. Também não demonstra autenticação real no app, isolamento tenant, fluxo de API Finance, WebView Android, upload imutável, upload/promote via OIDC, cache de CloudFront, HML, produção ou rollback de ambiente.

Antes de promover: revisar os cinco heads e definir os commits aprovados; integrar a correção do workflow ao branch que será usado na entrega; produzir e reter um artefato imutável; executar o upload e a promoção Dev com OIDC; validar Android e autenticação; só então seguir HML e produção com cache, rollback e evidência da mesma versão.
