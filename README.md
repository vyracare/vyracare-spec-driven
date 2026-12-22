# Vyracare Spec-Driven

Esta pasta consolida o estado atual da arquitetura, do processo de entrega e das convencoes operacionais do ecossistema Vyracare.

O objetivo nao e substituir o codigo-fonte nem os READMEs dos repositorios. O objetivo e manter uma base de especificacao navegavel, orientada ao BMAD Method, para:

- alinhar arquitetura e operacao entre frontend, backend, templates e infra
- documentar o fluxo real de ambientes `dev`, `hml` e `prod`
- registrar convencoes de naming, Parameter Store, buckets, lambdas, gateways e branches
- registrar padroes de exposicao de Swagger e observabilidade operacional
- servir como baseline para agentes, automacoes, revisoes tecnicas e onboarding

## Estrutura

### Fundacao
- [BMAD Method](./01-foundation/bmad-method.md)
- [AI-DLC (historico)](./01-foundation/ai-dlc.md)
- [Governanca de Desenvolvimento](./01-foundation/engineering-governance.md)
- [Panorama de Repositorios](./01-foundation/repository-landscape.md)
- [Matriz de Dependencias entre Repositorios](./01-foundation/repository-dependencies.md)

### Arquitetura
- [Arquitetura Frontend](./02-architecture/frontend-architecture.md)
- [Arquitetura Backend](./02-architecture/backend-architecture.md)
- [Indicadores do Dashboard](./02-architecture/dashboard-indicators.md)
- [Gestao Financeira e Notificacoes Operacionais](./02-architecture/financial-management.md)
- [Gestao de Pacientes](./02-architecture/patient-management.md)
- [Gestao de Funcionarios e Procedimentos](./02-architecture/clinical-catalog-management.md)
- [Perfil e Senha do Usuario](./02-architecture/self-service-profile.md)
- [Estrategia de Ambientes](./02-architecture/environment-strategy.md)
- [Roadmap de Evolucao para SaaS](./02-architecture/saas-evolution-roadmap.md)
- [Fundacao Multi-tenant](./02-architecture/multi-tenant-foundation.md)
- [Aplicativo Mobile](./02-architecture/mobile-application.md)
- [Modernizacao de Runtimes e Frameworks](./02-architecture/runtime-modernization.md)
- [Reauditoria do Piloto .NET 11 e Pré-requisitos AWS (22/12/2026)](./02-architecture/dotnet11-pilot-aws-readiness-2026-12-22.md)
- [Suporte .NET e runtimes AWS Lambda (20/12/2026)](./_bmad-output/implementation-artifacts/dotnet-support-and-lambda-runtime-2026-12-20.md)
- [Auditoria do piloto isolado .NET 11 em Dev (20/12/2026)](./_bmad-output/implementation-artifacts/dotnet11-dev-pilot-isolation-audit-2026-12-20.md)
- [Plano Native Federation, .NET e Mobile](./02-architecture/plano-native-federation-dotnet-mobile.md)

### Entrega
- [Esteiras Angular](./03-delivery/angular-pipelines.md)
- [Esteiras .NET](./03-delivery/dotnet-pipelines.md)
- [Templates e Scaffolding](./03-delivery/template-strategy.md)
- [Esteiras Mobile](./03-delivery/mobile-pipelines.md)
- [Automacao de Teste Interno Google Play](./03-delivery/google-play-internal-automation.md)

### Seguranca
- [Secrets e Configuracao](./04-security/secrets-and-config.md)
- [Runtime, IAM e Integracoes](./04-security/runtime-and-access.md)
- [Naming de Recursos AWS](./04-security/aws-resource-naming.md)
- [Catalogo de Variaveis e Secrets por Repositorio](./04-security/repository-config-catalog.md)

### Operacao
- [Runbooks e Diagnostico](./05-operations/runbooks.md)
- [Matriz de Ambientes e Acessos](./05-operations/environment-access-matrix.md)
- [Runbook de Recriacao por Ambiente](./05-operations/environment-rebuild-runbook.md)
- [Runbook de Reconciliacao de Membership](./05-operations/tenant-membership-reconciliation.md)
- [Runbook de Release Mobile](./05-operations/mobile-release-runbook.md)
- [Smoke financeiro autenticado somente leitura em Dev](./05-operations/scripts/smoke-financeiro-dev-readonly.ps1)
- [Caminho candidato .NET 11 para Dev (20/12/2026)](./_bmad-output/implementation-artifacts/cd-dotnet11-runtime-dev-candidate-2026-12-20.md)
- [Inventário read-only dos runtimes Lambda .NET (20/12/2026)](./_bmad-output/implementation-artifacts/dotnet11-readonly-runtime-inventory-2026-12-20.md)
- [Evidencia de preparacao financeira Dev/Android (16/12/2026)](./_bmad-output/implementation-artifacts/financeiro-dev-android-validacao-preparada-2026-12-16.md)

### Reconstrucao
- [Visao Zero to Platform](./06-rebuild/zero-to-platform.md)
- [Baseline de GitHub](./06-rebuild/github-baseline.md)
- [Baseline de AWS e Dados](./06-rebuild/aws-baseline.md)
- [Checklists de Validacao](./06-rebuild/validation-checklists.md)
- [Golden Path para Novo Dominio](./06-rebuild/golden-path-new-domain.md)
- [Auditoria de Conformidade Arquitetural](./06-rebuild/architecture-compliance-audit.md)

## Escopo atual

Esta base reflete o que esta implementado ate o momento nos seguintes grupos:

- `vyracare-app-shell`
- `vyracare-app-user-mfe`
- `vyracare-app-profile-mfe`
- `vyracare-app-dashboard-mfe`
- `vyracare-app-proceedings-mfe`
- `vyracare-app-finance-mfe`
- `vyracare-app-mobile`
- `vyracare-api-authentication`
- `vyracare-api-client`
- `vyracare-api-tenancy`
- `vyracare-api-proceedings`
- `vyracare-api-appointments`
- `vyracare-api-finance`
- `templates-angular`
- `template-dot-net-api`
- `vyracare-infra-pipes-angular`
- `vyracare-infra-pipes-dot-net`
- `vyracare-infra-pipes-mobile`
- `vyracare-design-system`
- `.github`

## Leitura recomendada

1. Comecar por [BMAD Method](./01-foundation/bmad-method.md)
2. Ler [Governanca de Desenvolvimento](./01-foundation/engineering-governance.md)
3. Ler [Panorama de Repositorios](./01-foundation/repository-landscape.md)
4. Ler [Matriz de Dependencias entre Repositorios](./01-foundation/repository-dependencies.md)
5. Ler [Estrategia de Ambientes](./02-architecture/environment-strategy.md)
6. Ler [Visao Zero to Platform](./06-rebuild/zero-to-platform.md)
7. Ler [Baseline de GitHub](./06-rebuild/github-baseline.md)
8. Ler [Baseline de AWS e Dados](./06-rebuild/aws-baseline.md)
9. Ler [Esteiras Angular](./03-delivery/angular-pipelines.md)
10. Ler [Esteiras .NET](./03-delivery/dotnet-pipelines.md)
11. Ler [Matriz de Ambientes e Acessos](./05-operations/environment-access-matrix.md)
12. Consultar [Runbook de Recriacao por Ambiente](./05-operations/environment-rebuild-runbook.md)
13. Ler [Golden Path para Novo Dominio](./06-rebuild/golden-path-new-domain.md)
14. Consultar [Checklists de Validacao](./06-rebuild/validation-checklists.md)
15. Consultar [Runbooks e Diagnostico](./05-operations/runbooks.md) durante incidentes
16. Ler [Roadmap de Evolucao para SaaS](./02-architecture/saas-evolution-roadmap.md) antes de iniciar multi-tenancy ou comercializacao
17. Ler [Fundacao Multi-tenant](./02-architecture/multi-tenant-foundation.md) para contratos, onboarding e isolamento do primeiro incremento
18. Consultar [Runbook de Reconciliacao de Membership](./05-operations/tenant-membership-reconciliation.md) quando uma conta existente for direcionada indevidamente ao cadastro de empresa
19. Ler [Aplicativo Mobile](./02-architecture/mobile-application.md), [Esteiras Mobile](./03-delivery/mobile-pipelines.md) e [Runbook de Release Mobile](./05-operations/mobile-release-runbook.md) antes de ativar Android, iOS ou live updates
20. Ler [Modernizacao de Runtimes e Frameworks](./02-architecture/runtime-modernization.md) antes de alterar Angular, Node, .NET ou dependencias estruturais

## Principios desta pasta

- descrever o estado real antes do estado ideal
- manter nomes, fluxos e recursos como estao implementados
- documentar tradeoffs quando a solucao atual nao for a mais elegante
- separar claramente arquitetura, processo e operacao
- manter a convencao de commits em portugues nos repositorios da organizacao
- criar componentes macro reutilizaveis primeiro no Design System e consumi-los como pacote publicado
- concluir cada incremento com especificacao atualizada, validacao, commits e pushes dos repositorios alterados
- permitir que o ecossistema seja recriado do zero com o minimo possivel de inferencia externa
