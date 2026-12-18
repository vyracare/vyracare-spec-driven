# Entrega Native Federation para produção

A publicação segue Dev → HML → produção. A entrega autenticada, a reversão do índice e os APKs de diagnóstico foram confirmados em [Dev](native-shell-versionado-webview-dev-2026-12-17.md) e [HML](native-promocao-rollback-webview-hml-2026-12-17.md).

## Correção da configuração de Procedimentos

O pacote candidato de Procedimentos herdou de develop a URL de dev em `environments.prod.ts`. O inventário da AWS confirmou que `eri1s9zq97` é o API Gateway de dev e que `ya4lnham1d` encaminha para o alias `live` da Lambda de produção. A branch main já tinha o endereço correto. A correção em develop mudou somente o arquivo de configuração de produção. O pacote candidato anterior ficou fora dos workflows de upload. [PR de Procedimentos](https://github.com/vyracare/vyracare-app-proceedings-mfe/pull/47).

A [nova esteira de build](https://github.com/vyracare/vyracare-app-shell/actions/runs/50282395005) conferiu os IDs dos API Gateways de produção por módulo antes de verificar o conteúdo dos dois formatos e o plano versionado. As quatro revisões restantes foram mantidas. Procedimentos usou `6868867`, com a correção de ambiente.

## Infraestrutura

O Terraform criou 35 recursos para os cinco destinos isolados e 20 para as dez roles e suas políticas de acesso. Os planos continham apenas criações. O Access Analyzer verificou as 20 políticas sem erros ou alertas de segurança. O environment `nf-oidc-production-pilot` foi limitado à branch de entrega em cada repositório, com audiência STS, workflow fixado por SHA e recursos exclusivos de produção. [Destinos e workflows](https://github.com/vyracare/vyracare-infra-pipes-angular/commit/de09abf17df93640b25b6f00470c1069a044cd40), [roles](https://github.com/vyracare/vyracare-infra-pipes-angular/commit/ddc63049493275a6cce7e3da6909b36b28dc8c88).

O [shell `4c37ae8`](https://github.com/vyracare/vyracare-app-shell/actions/runs/50281599688) foi compilado com os cinco destinos de produção. O ZIP versionado `17219866991` teve SHA-256 `022d5620bb841bd0a76f84b13dcfc0ddf402fe1de9434e095e982fee9f307275`. Os 39 objetos foram servidos pelo comportamento próprio `/shell-releases/production/*` do CloudFront e corresponderam aos hashes do plano. O comportamento padrão preserva a origem `/green/20261215112057` do bucket privado.

O CD legado passou a identificar a origem padrão pelo ID do comportamento e a restringir a limpeza aos diretórios com timestamps de 14 dígitos. Isso preserva os endereços versionados e a cópia de rollback quando o CloudFront tem duas origens. Os três casos reais de seleção de origem passaram. [Retenção de arquivos Native](https://github.com/vyracare/vyracare-infra-pipes-angular/pull/29), [seleção de origem](https://github.com/vyracare/vyracare-infra-pipes-angular/pull/30).

## Publicação e reversão do portal

Os workflows conferiram os arquivos do ZIP, assumiram as roles OIDC de produção e publicaram os cinco ponteiros com escrita condicional.

| Módulo | CloudFront de produção | Workflow |
| --- | --- | --- |
| Dashboard | `d3sds5ygadkhv7.cloudfront.net` | [Upload e promoção](https://github.com/vyracare/vyracare-app-dashboard-mfe/actions/runs/50282962882) |
| Usuários e pacientes | `d4k830p3xjyw0.cloudfront.net` | [Upload e promoção](https://github.com/vyracare/vyracare-app-user-mfe/actions/runs/50282964398) |
| Perfil e funcionários | `d3n9hgo8cj0zs0.cloudfront.net` | [Upload e promoção](https://github.com/vyracare/vyracare-app-profile-mfe/actions/runs/50282961545) |
| Procedimentos | `d3rrv346gf00mj.cloudfront.net` | [Upload e promoção](https://github.com/vyracare/vyracare-app-proceedings-mfe/actions/runs/50282962997) |
| Financeiro | `d1e1d7c97pcu7b.cloudfront.net` | [Upload e promoção](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/50282964414) |

O primeiro teste autenticado de prévia carregou os cinco módulos com as APIs de produção. O corte do portal foi feito pela substituição condicional do índice em S3. O índice Native tem SHA-256 `9a776c12c951a4dd3d6e978c03065284dda1b7ad8ef97ef2a680d29384b9ad2e` e o backup privado do índice Webpack tem `fa0d84eb5647a81f6f7513c0e3e373f3c5f330408b6e703ad4419a273753f586`. A sequência de invalidações foi `IAPPBJFQ8MJQM4AVLQL8RU854A`, `IBUQBJELVW3IGX4D0UFFEJBY1D` e `ICLW73RVV1WIN5FBAL9KOIEGHY`. A reversão restaurou o HTML Webpack e preservou o manifesto Native. O índice Native foi ativado novamente.

Os testes no portal público confirmaram as cinco rotas autenticadas com respostas reais no navegador e bloquearam a carga do remoto Financeiro antes do login. Uma execução pós-reativação excedeu o tempo de espera em Funcionários. O reteste específico retornou HTTP 200 no manifesto, na sessão e na lista de funcionários. A repetição completa passou nas cinco rotas e no bloqueio anônimo. Outra sessão usou o HTML Webpack salvo durante a ativação Native e carregou os cinco recursos legados pelos CloudFronts de produção. Com HTTP 503 simulado apenas no ponteiro de Perfil, a página exibiu o erro esperado. Dashboard e Pacientes continuaram acessíveis por navegação direta na mesma sessão autenticada.

Ao final, `/login` respondeu HTTP 200 com o índice Native de cada um dos três ambientes públicos. Os testes usaram contas sintéticas e consultas de leitura nos cinco módulos.

## Android e APIs

O APK debug de produção carregou os cinco manifestos e as cinco rotas autenticadas na WebView do Android API 35. A sessão temporária foi removida do GitHub após o teste. O APK distribuído na Play Store e o canal OTA continuam fora deste resultado. [Android de produção](https://github.com/vyracare/vyracare-app-mobile/actions/runs/50283155253).

As seis APIs nos três ambientes tiveram os 18 aliases `live` consultados na AWS. Todos estavam ativos e no runtime `dotnet10`. Os nove endpoints públicos `/health` de Atendimentos, Financeiro e Procedimentos responderam HTTP 200 com `status=ok`. O piloto .NET 11 continua pendente. A revisão automática anterior rejeitou a criação dos recursos temporários do Lambda para esse piloto.

## Pendências

A troca do índice web foi operada diretamente com ETags e cópias de recuperação. Faltam integrar o corte e a reversão à esteira do shell, concluir a política de retenção e validar a compatibilidade com os APKs distribuídos e OTA. As três URLs públicas de login foram verificadas e ainda não enviavam CSP. As demais pendências de financeiro, .NET 11, convites e revisão estão no [checklist](checklist-fechamento-migracao.md).
