# Cinco microfrontends no CloudFront isolado de dev

## Publicação

As quatro esteiras selecionaram seus pacotes a partir do ZIP agregado do [Actions do shell](https://github.com/vyracare/vyracare-app-shell/actions/runs/50129855648), artefato `17150059340`. O SHA-256 do ZIP era `0b627a811b7d683ff5a5613f13f48154303076ec906cb323874a201851c9669f`. A verificação conferiu 317 arquivos antes da seleção. O Dashboard continuou na revisão já verificada após o rollback em Dev.

| Módulo | Revisão carregada | CloudFront isolado | Publicação |
| --- | --- | --- | --- |
| Dashboard | `0be1cff` | `d2pa8v44197z59.cloudfront.net` | [Rollback comprovado](native-dev-dashboard-rollback-aws-2026-12-17.md) |
| Usuários e pacientes | `99112c9` | `d2710smrq75ddz.cloudfront.net` | [Upload e promoção](https://github.com/vyracare/vyracare-app-user-mfe/actions/runs/50136725363) |
| Perfil e funcionários | `29bcd7d` | `d1lpmzrhig7ps0.cloudfront.net` | [Upload e promoção](https://github.com/vyracare/vyracare-app-profile-mfe/actions/runs/50136726346) |
| Procedimentos | `a1b904a` | `ditp5s2gar1bq.cloudfront.net` | [Upload e promoção](https://github.com/vyracare/vyracare-app-proceedings-mfe/actions/runs/50136726846) |
| Financeiro | `f4e40cf` | `d1kcvdw68tlji9.cloudfront.net` | [Upload e promoção](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/50137068547) |

O Terraform criou 28 recursos de entrega, 8 roles e 8 políticas inline em planos isolados. A origem S3 é privada e só serve os prefixos de Dev via CloudFront. Cada role fica restrita ao repositório, à branch experimental, ao environment `nf-oidc-pilot`, ao workflow reutilizável e ao destino do seu remoto. As 16 políticas passaram pelo IAM Access Analyzer. [Alvos](https://github.com/vyracare/vyracare-infra-pipes-angular/pull/25), [políticas](https://github.com/vyracare/vyracare-infra-pipes-angular/pull/26), [revisão Financeiro](https://github.com/vyracare/vyracare-infra-pipes-angular/pull/28).

A primeira esteira do Financeiro parou na obtenção do artefato por indisponibilidade do segredo organizacional. A publicação bem-sucedida leu o artefato do repositório público com o token padrão do job e conferiu o mesmo digest. [Commit](https://github.com/vyracare/vyracare-app-finance-mfe/commit/93dca5263ab06b110baa77855d8973957948d4c4).

## Validação do shell

O [build da configuração Dev](https://github.com/vyracare/vyracare-app-shell/actions/runs/50175800331) passou no commit `725d1f0` e gerou o artefato `17170454792`, SHA-256 `7fa7dcd4bde6d18c7778459ce47e79d3c2901bfd80185b66ffa30ba27bf608fd`. A [esteira sintética dos cinco remotos](https://github.com/vyracare/vyracare-app-shell/actions/runs/50175800436) também passou nesse commit.

No Chromium em resolução móvel, o teste serviu o artefato do shell localmente sob a origem de Dev, com seus arquivos intactos. O navegador baixou os cinco ponteiros e entradas nativas diretamente dos respectivos CloudFronts e consultou as APIs reais de Dev. Em cada rota, o teste exigiu manifesto HTTP 200, resposta autenticada de leitura e renderização do conteúdo esperado. A conta usada era um Owner sintético. O shell público e o canal mobile permanecem na versão anterior.

Os cinco ponteiros retornaram `Cache-Control: no-cache`. Os manifestos em caminhos versionados também retornaram `no-cache` na política atual do piloto. Os arquivos estáticos públicos usam CORS com origem curinga e sem credenciais. A política de cache de entrega, a revisão CSP, o rollback conjunto e a preservação de abas abertas continuam no checklist.

## Próximas verificações

Validar a esteira de publicação do shell e a convivência do pacote de atualização Android com a versão vigente. Depois do teste no shell publicado de Dev, seguir para HML e produção com roles, revisão e validação autenticada de cada ambiente. O checklist também acompanha a ativação financeira, o piloto de .NET 11 e o rollback operacional de convites. [Checklist](checklist-fechamento-migracao.md).
