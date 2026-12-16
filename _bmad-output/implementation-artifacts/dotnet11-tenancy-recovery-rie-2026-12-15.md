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

## Estado da CI remota e integração

A execução inicial [49659109818](https://github.com/vyracare/vyracare-api-tenancy/actions/runs/49659109818), em 15/12, foi recusada antes de iniciar o runner por bloqueio de cobrança do GitHub Actions; ela não avaliou workflow ou código.

O PR [#37](https://github.com/vyracare/vyracare-api-tenancy/pull/37) foi integrado em 16/12/2026 às 08:23 BRT à branch experimental `experiment/dotnet11-rie-tenancy-flow`, no merge `546370e2e615d19064791a77df8c8424115ca41b`. Após a integração, os dois workflows foram executados no evento `push` desse merge e concluíram `completed / success`:

- [Recovery .NET 10 → .NET 11 em emuladores](https://github.com/vyracare/vyracare-api-tenancy/actions/runs/49785060763) — publicou os dois baselines, conferiu as versões e concluiu a preparação e execução do cenário sintético de recuperação.
- [Pacote sintético .NET 11](https://github.com/vyracare/vyracare-api-tenancy/actions/runs/49785061378) — compilou e validou o diretório do pacote sem etapa de deploy.

## Segurança e limites

Os containers usaram apenas tenants, usuários, JWTs e chave interna sintéticos em rede Docker interna. O arquivo `appsettings.json` do baseline foi substituído antes da inicialização para remover nomes de parâmetros de produção do SSM; nenhuma credencial AWS foi configurada. O teste não consultou SSM, bases de ambientes, serviços AWS ou dados reais.

O cenário local e os dois workflows pós-merge validam os binários e o empacotamento no arranjo de emuladores/custom runtime com dados sintéticos. **Não** validam o runtime Lambda gerenciado, integração com API Gateway, IAM, deploy, rollback de infraestrutura, observabilidade ou recuperação de dados de produção. O tenancy real também não participou; o fluxo funcional usou o setup sintético descrito no workflow.

## Próximo passo

Usar esse resultado como evidência de piloto experimental. A validação em Lambda gerenciado e qualquer promoção para dev, homologação e produção continuam pendentes e exigem confirmação própria; nenhuma promoção foi executada nesta etapa.
