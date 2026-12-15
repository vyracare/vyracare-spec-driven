# Evidência local do piloto de recuperação de Tenancy em .NET 11

**Data:** 15/12/2026  
**Tipo:** validação local em emulador Lambda, sem implantação  
**Repositório:** `vyracare-api-tenancy`  
**PR experimental:** [#37](https://github.com/vyracare/vyracare-api-tenancy/pull/37)  
**Workflow GitHub Actions:** [execução 49659109818](https://github.com/vyracare/vyracare-api-tenancy/actions/runs/49659109818)

## Objetivo

Verificar leitura e recuperação de registros de tenancy entre binários publicados em .NET 10 e .NET 11, com MongoDB sintético em replica set. O teste também exercita a repetição idempotente da criação de tenant e o isolamento das memberships por usuário.

## Versões e artefatos

- Baseline .NET 10: `vyracare-api-tenancy` no commit `79daa6064619b57df02aa635029a1b2c6dd82f92` (`main` fixada no workflow).
- Candidata .NET 11: base experimental `experiment/dotnet11-rie-tenancy-flow`, commit `28d9b7e34ebeae85f622d96e7ba0dc90c3c59e1f`.
- Alteração do cenário: commit `965d67bb0c7756b9a41092b4dbd9f4f0b7c7c073`, PR #37.
- SDKs: .NET SDK 10.0.404 e 11.0.101; runtimes publicados .NET 10.0.16 e 11.0.1. Os `runtimeconfig` de ambos foram conferidos.
- Emuladores: Lambda Runtime Interface Emulator, staging sintético da infraestrutura no commit `047cdb3c094fa9cb20157faae880bdc02cb498e6` e MongoDB fixado por digest `41e8195b2791692695e1dc9bd21cd51d0a3af05fff8ace9304a5c1acf94f1ae1`.

## Cenário executado localmente

1. A API .NET 10 criou um tenant e seu vínculo Owner com chave de idempotência sintética.
2. A API .NET 11 leu o vínculo criado pela versão anterior e repetiu a solicitação, recebendo os mesmos identificadores.
3. A API .NET 11 criou um segundo tenant e uma membership Administrator para o primeiro tenant.
4. O emulador .NET 11 foi encerrado.
5. A API .NET 10 recuperou os vínculos Owner do segundo tenant e a membership Administrator gravada pela candidata.
6. As consultas de cada usuário retornaram apenas o tenant correspondente.

Resultado local: **passou**. O script registrou `Both emulators provisioned synthetic tenants; the candidate read and replayed baseline data.` e `Baseline emulator recovered .NET 11 tenant and membership writes after shutdown; tenant separation passed.`. A execução foi feita com imagens Docker SDK 10.0.404/11.0.101 e o mesmo Mongo, staging e imagens RIE/Node fixados no workflow.

## Estado da CI remota

A execução GitHub Actions [49659109818](https://github.com/vyracare/vyracare-api-tenancy/actions/runs/49659109818) foi recusada antes de iniciar o runner: job sem etapas e anotação informando pagamentos recentes com falha ou limite de gastos do Actions. Portanto, essa execução **não avaliou o workflow nem o código**. Não houve novas tentativas após identificar o bloqueio. O PR #37 permanece aberto e não foi integrado; aguarda a restauração do Actions e CI verde.

## Segurança e limites

Os containers usaram apenas tenants, usuários, JWTs e chave interna sintéticos em rede Docker interna. O arquivo `appsettings.json` do baseline foi substituído antes da inicialização para remover nomes de parâmetros de produção do SSM; nenhuma credencial AWS foi configurada. O teste não consultou SSM, bases de ambientes, serviços AWS ou dados reais.

O resultado local valida a interoperabilidade dos binários e a leitura após parada do processo candidato sob o RIE local. **Não** valida o runtime Lambda gerenciado, integração com API Gateway, IAM, deploy, rollback de infraestrutura, observabilidade ou recuperação de dados de produção.

## Próximo passo

Restaurar o acesso do GitHub Actions e executar o workflow do PR #37. Integrar à branch experimental somente depois do CI verde; então repetir a CI pós-merge e complementar esta evidência. A promoção para dev, homologação e produção continua fora do escopo deste piloto.
