# Evidência do PR #176: validação sem credenciais e bloqueio de build

Data: 20/12/2026

## Alteração revisada

O PR [#176 do shell](https://github.com/vyracare/vyracare-app-shell/pull/176), branch `native-five-route-loader-20261220`, está aberto contra `develop`. O head atual é `48046cca3835226eb493b5a15eb2c2f906abfea8`.

O workflow separa os eventos. Em `pull_request`, executa somente validação estática com Node.js e sem OIDC, AWS, CodeArtifact, `npm ci` ou Jest. Em `push`, somente na branch confiável, tenta assumir a role configurada em `AWS_ROLE_ARN`, autenticar no CodeArtifact e executar instalação, build Native de dev e testes. Não publica artefato nem faz deploy.

O script `scripts/validate-native-shell-pr-static.cjs` verifica a separação Webpack/Native, os cinco remotos e `./Routes`, guards, comportamento de pointer/fallback, configuração dos ambientes, consistência de package/lock e a separação de credenciais no workflow. O check de PR para o head atual passou no [run 50661243614](https://github.com/vyracare/vyracare-app-shell/actions/runs/50661243614).

## Versão do Native Federation

A consulta ao registry público do npm em 20/12/2026 confirmou `@angular-architects/native-federation@22.3.2` como `latest`. O peer dessa versão é `@angular/build ~22.3.0`, compatível com `@angular/build@22.3.2` do shell. `package.json` e `package-lock.json` foram atualizados para 22.3.2; a árvore travada inclui `@softarc/native-federation@4.13.0`, `@sheriff-arch/sheriff-core@0.21.1` e `es-module-lexer@3.0.6`.

A geração do lock foi feita em uma cópia temporária com arquivos de configuração npm vazios, sem usar o `.npmrc` do checkout. O Node disponível localmente é 25.2.1, fora do intervalo declarado pelo projeto (`>=26.15.1 <27`); portanto, essa operação validou apenas a geração do lock e não constitui build ou teste do Angular.

## Resultado e limite atual

O check estático local e `git diff --check` passaram. O job de build/testes de push do head atual falhou antes do CodeArtifact, no passo de credenciais AWS, com `Could not load credentials from any providers`, no [run 50661238014](https://github.com/vyracare/vyracare-app-shell/actions/runs/50661238014). Assim, não há evidência de `npm ci`, build Native ou Jest neste head. A role proposta está no [PR de IaC #36](https://github.com/vyracare/vyracare-infra-pipes-angular/pull/36), limitada à branch confiável; ainda exige aplicação administrativa da role e configuração do secret `AWS_ROLE_ARN`. Não houve alteração IAM nem configuração de secrets.

No shell, quando o runtime Native está ausente, o loader mantém o caminho Webpack. Com runtime Native presente, pointer ausente usa `fallbackEntry`; quando pointer e fallback estão vazios, o loader retorna a rota de erro e não troca para Webpack. A validação estática confirma que os cinco pointers e fallbacks de HML e produção estão vazios. Esse check não carrega remotes nem valida autenticação real.

Ainda faltam: habilitar a role/secret por administrador, repetir o build e Jest em CI, configurar/confirmar os pointers de release, obter revisão e merge do PR, e só então validar a promoção dev → HML → produção com smoke autenticado e rollback. Nenhuma publicação foi feita neste PR.
