# Evidências adicionais do fechamento — 20/12/2026

Este registro complementa o [checklist de fechamento](checklist-progresso-fechamento-2026-12-20.md). Ele separa checks locais de publicação e de validação em ambiente.

## Financeiro

- O PR [#100](https://github.com/vyracare/vyracare-app-finance-mfe/pull/100) integrou em `develop` a atualização do Design System para `2.2.1` e o build Native de validação.
- Os checks de build e testes Angular passaram no run [#50641373430](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/50641373430); o build Native com CodeArtifact passou no run [#50641373224](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/50641373224).
- Correção do registro anterior: a integração acionou publicação do MFE Financeiro em **Dev**, concluída no run [#50641654437](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/50641654437), com troca de origem CloudFront e invalidação de cache.
- O PR [#101](https://github.com/vyracare/vyracare-app-finance-mfe/pull/101) foi integrado em `release/v2026.12.20.45`. O run [#50644708075](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/50644708075) passou build/teste e publicou HML, incluindo deploy, troca de origem e invalidação de cache. A URL HML `https://d2ukbrzje889m2.cloudfront.net/` respondeu HTTP 200 e entregou o HTML do VyraCare.
- O PR [#102](https://github.com/vyracare/vyracare-app-finance-mfe/pull/102) foi integrado em `main`. A publicação de produção no run [#50645200384](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/50645200384) terminou com sucesso, incluindo deploy, troca de origem e invalidação de cache. Os shells dev/HML/prod responderam HTTP 200; as entradas `remoteEntry.js` do Financeiro também responderam HTTP 200 nos três ambientes. Isso confirma disponibilidade estática, não fluxo autenticado integrado.
- Validação de armazenamento seguro, cenários autenticados com a API e Android permanecem pendentes.
- A auditoria do código encontrou testes de migração localStorage → IndexedDB, corrupção e falha de persistência; porém o fluxo de migração segura continua desativado por padrão, assim como a barreira V2 da API. Não há prova de ativação autenticada nos aliases Lambda/DB reais nem de rollback operacional em Android.
- O run API [#50616574392](https://github.com/vyracare/vyracare-api-finance/actions/runs/50616574392) comprova atomicidade, indisponibilidade transacional sem gravação parcial, retry de commit ambíguo e perda da resposta HTTP após commit em Mongo descartável. Ainda falta o caso integrado de lote parcelado: falha interna, aborto sem parcelas/receipt parcial, retry da mesma chave e prova de exatamente três faturas e um receipt.
- O formulário integrado atual cobre resposta HTTP perdida usando um fixture de uma parcela. Não encontrei política operacional de expurgo/retention para receipts, que podem guardar cópias de dados pessoais e valores. Esses limites impedem tratar os mecanismos testados como rollout concluído.

## Native Federation

- A PR [#176](https://github.com/vyracare/vyracare-app-shell/pull/176) continua aberta. Seus checks falham em `configure-aws-credentials`, antes de instalar dependências ou construir o shell; não há evidência de build Native Federation dessa revisão.
- Na listagem consultada, o repositório do shell não apresenta o secret `AWS_ROLE_ARN`. A role de publicação existente é restrita a S3/CloudFront e não concede leitura do CodeArtifact; não deve ser reutilizada como role de build. Uma identidade administrativa precisa conferir o secret e a trust policy OIDC e fornecer acesso mínimo de leitura ao CodeArtifact, restrito ao branch de build.
- A auditoria não usou a instalação Angular/Node do checkout principal como evidência: o checkout do shell não tem dependências instaladas e não contém a configuração Native alvo.

## .NET 11

- As seis branches `develop` das APIs têm projeto-alvo `net11.0`; as branches `main` permanecem em `net10.0`. As 18 funções Lambda consultadas (seis APIs em três ambientes) continuam no runtime gerenciado `dotnet10`.
- O runtime gerenciado .NET 11 não está listado para AWS Lambda. Os fluxos de publicação bloqueiam a promoção de pacote `net11.0` para `dotnet10`. O piloto real requer integrar e revisar o runtime próprio `provided.al2023` na esteira e no Terraform. A PR [#19](https://github.com/vyracare/vyracare-infra-pipes-dot-net/pull/19) ainda não comprova esse caminho ponta a ponta.
- No smoke local, sem rede, credenciais ou serviços AWS, Auth e Appointments responderam `200` com OpenAPI via bootstrap `provided.al2023`. A única repetição de Client falhou no harness antes de enviar o evento por erro de quoting (`sh -c` com aspas desbalanceadas); Client segue não verificado, sem evidência de falha da aplicação. Finance deixou uma resposta de 13.598 bytes, mas o payload não foi classificado. Proceedings e Tenancy não foram executados. Portanto, a matriz RIE segue incompleta. Smokes locais não comprovam deploy, integrações reais ou observabilidade.

## Segurança e promoção

- O arquivo temporário local de autenticação npm do CodeArtifact ainda precisa ser removido com segurança. Uma tentativa de remoção foi rejeitada pela revisão automática; nenhum contorno foi tentado. Promoções e escritas remotas permanecem pausadas até a confirmação de remoção e de que `Test-Path` retorna `False`.
- Permanecem pendentes: concluir a matriz RIE, configurar a role mínima de OIDC do shell, integrar o runtime .NET 11 real, concluir validações integradas e Android, e promover sequencialmente Dev → HML → produção com documentação de cada etapa.
- Apple/TestFlight permanece adiado, conforme solicitado.
