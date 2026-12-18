# Entrega Native Federation para produção

A publicação segue Dev → HML → produção. A entrega autenticada, a reversão do índice e os APKs de diagnóstico foram confirmados em [Dev](native-shell-versionado-webview-dev-2026-12-17.md) e [HML](native-promocao-rollback-webview-hml-2026-12-17.md).

## Correção da configuração de Procedimentos

O pacote candidato de Procedimentos herdou de develop a URL de dev em `environments.prod.ts`. O inventário da AWS confirmou que `eri1s9zq97` é o API Gateway de dev e que `ya4lnham1d` encaminha para o alias `live` da Lambda de produção. A branch main já tinha o endereço correto. A correção em develop mudou somente o arquivo de configuração de produção. O pacote candidato anterior ficou fora dos workflows de upload. [PR de Procedimentos](https://github.com/vyracare/vyracare-app-proceedings-mfe/pull/47).

A [nova esteira de build](https://github.com/vyracare/vyracare-app-shell/actions/runs/50282395005) conferiu os IDs dos API Gateways de produção por módulo antes de verificar o conteúdo dos dois formatos e o plano versionado. As quatro revisões restantes foram mantidas. Procedimentos usou `6868867`, com a correção de ambiente.

## Infraestrutura

O Terraform criou 35 recursos para os cinco destinos isolados e 20 para as dez roles e suas políticas de acesso. Os planos continham apenas criações. O Access Analyzer verificou as 20 políticas sem erros ou alertas de segurança. O environment `nf-oidc-production-pilot` foi limitado à branch de entrega em cada repositório, com audiência STS, workflow fixado por SHA e recursos exclusivos de produção. [Destinos e workflows](https://github.com/vyracare/vyracare-infra-pipes-angular/commit/de09abf17df93640b25b6f00470c1069a044cd40), [roles](https://github.com/vyracare/vyracare-infra-pipes-angular/commit/ddc63049493275a6cce7e3da6909b36b28dc8c88).

O [shell `4c37ae8`](https://github.com/vyracare/vyracare-app-shell/actions/runs/50281599688) foi compilado com os cinco destinos de produção. O ZIP versionado `17219866991` teve SHA-256 `022d5620bb841bd0a76f84b13dcfc0ddf402fe1de9434e095e982fee9f307275`. Os 39 objetos foram servidos pelo comportamento próprio `/shell-releases/production/*` do CloudFront e corresponderam aos hashes do plano. O comportamento padrão preserva a origem `/green/20261215112057` do bucket privado.

O CD legado passou a identificar a origem padrão pelo ID do comportamento e a restringir a limpeza aos diretórios com timestamps de 14 dígitos. Isso preserva os endereços versionados e a cópia de rollback quando o CloudFront tem duas origens. Os três casos reais de seleção de origem passaram. [Retenção de arquivos Native](https://github.com/vyracare/vyracare-infra-pipes-angular/pull/29), [seleção de origem](https://github.com/vyracare/vyracare-infra-pipes-angular/pull/30).
