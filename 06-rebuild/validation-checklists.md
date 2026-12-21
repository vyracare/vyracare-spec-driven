# Checklists de Validacao

Este documento consolida as validacoes minimas para afirmar que a reconstrucao do ecossistema chegou a um estado utilizavel.

## Checklist de fundacao

- `.github` publicado com README de organizacao
- `vyracare-spec-driven` publicado
- reusable workflows publicados
- templates publicados

## Checklist de design system

- pacote publicado no CodeArtifact
- major `2.0.0` publicada, compativel com Angular `22.2.6` e peers Angular `^22.0.0`
- playground e testes executam em modo zoneless
- 43 suites e 153 testes aprovados na migracao Angular 22
- build da biblioteca, playground e Storybook aprovados
- auditoria das dependencias de producao sem vulnerabilidades conhecidas
- playground acessivel
- Storybook acessivel
- shell e MFEs conseguem instalar `@vyracare/design-system`
- componentes macro reutilizaveis existem no Design System, com testes, acessibilidade e responsividade
- shell e MFEs nao mantem copias locais de macros compartilhados

## Checklist da onda Angular 22 - shell e profile

- [x] migrations oficiais executadas em sequencia Angular 20 -> 21 -> 22
- [x] shell e profile usam Design System `2.0.0`
- [x] Module Federation atualizado para `22.0.0`
- [x] Zone.js removido do runtime e dos testes
- [x] instalacao limpa pelo lockfile aprovada
- [x] builds de desenvolvimento e producao aprovados
- [x] 143 testes aprovados entre shell e profile
- [x] `remoteEntry.js` responde e expoe `./Routes` e `./App`
- [x] auditoria de dependencias de producao sem vulnerabilidades conhecidas
- [x] pipeline do shell usa reusable workflow e instalacao deterministica
- [ ] migrar Webpack Module Federation para Application Builder/Native Federation apos prova em MFE piloto
- [ ] restaurar extracao agregada de licencas na migracao do builder
- [ ] corrigir fallback local de URLs profundas na migracao do dev-server
- [ ] reduzir o SCSS do cadastro de funcionario abaixo do warning budget

## Checklist de frontend

- shell acessivel em `dev`, `hml` e `prod`
- cada MFE publica `remoteEntry.js`
- shell resolve os remotos corretos por ambiente
- `environment.ts` e apenas local
- `environment.dev.ts` representa `develop`
- `environment.hml.ts` representa `release/*`
- `environment.prod.ts` representa `main`
- viewport de `320px`, `375px` e `430px` sem rolagem horizontal
- navbar compacto, busca global e menus flutuantes contidos na viewport
- barra inferior com `Inicio`, `Agenda`, `Pacientes` e `Menu`, com estado ativo e areas seguras
- `Menu` abre o sidebar como bottom sheet e permite fechamento por botao, backdrop e tecla Escape
- tabelas operacionais convertidas em cartoes rotulados no celular
- formularios em uma coluna e alvos de toque com no minimo `44px`
- modais mobile limitados a viewport e com rolagem interna

## Checklist de backend

- Lambdas criadas nos tres ambientes
- API Gateways criados nos tres ambientes
- rotas principais respondem `200`, `201`, `401` ou `409` conforme o caso de uso
- Swagger UI acessivel nas APIs publicadas
- `PayloadFormatVersion` das integrations em `2.0`

### Runtime .NET para Lambda

- [x] Baseline gerenciado atual da AWS é `.NET 10` (`dotnet10`); 18 Lambdas em `us-east-1` estão nesse runtime
- [x] Não planejar `.NET 11` como runtime gerenciado: a AWS lista apenas versões LTS e aponta `.NET 12` para dezembro de 2027
- [ ] Piloto das seis APIs em `.NET 10` nas três fases e verificação de release/rollback

Referências: [runtimes Lambda](https://docs.aws.amazon.com/lambda/latest/dg/lambda-runtimes.html) e [anúncio AWS de .NET 10](https://aws.amazon.com/about-aws/whats-new/2026/01/aws-lambda-dot-net-10/).
## Checklist de dados e parametros

- `vyracare_db_dev` existente
- `vyracare_db_hml` existente
- `vyracare_db` existente
- parametros `/vyracare/shared/mongo-*` existentes
- parametros `/vyracare/shared/jwt-signing-*` existentes
- JSON dos parametros valido e sem BOM

## Checklist de pipelines

### Toolchains

- projetos Node possuem `.nvmrc` em `24.15.0` e `engines.node` em `>=24.15.0 <25`
- workflows Angular e mobile instalam Node `24.15.0`
- APIs e template .NET possuem `global.json` em `10.0.404`
- workflows .NET instalam SDK `10.0.404`
- instalacoes limpas usam os lockfiles versionados sem divergencia

### Angular

- PR para `develop` roda CI
- `develop` publica `dev` e abre PR para `release/<versionamento>`
- `release/*` roda CI, publica `hml` e abre PR para `main`
- `main` publica `prod`

### .NET

- PR para `develop` roda CI
- job de teste falha antes do build quando necessario
- `develop` publica `dev` e abre PR para `release/<versionamento>`
- `release/*` roda CI, publica `hml` e abre PR para `main`
- `main` publica `prod`

## Checklist da promoção sequencial do Finance MFE — 2026-12-20

- [x] [PR #104](https://github.com/vyracare/vyracare-app-finance-mfe/pull/104) integrada em develop; CI open-pr-develop e suíte sintética [run #50661235081](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/50661235081) aprovados
- [x] Dev publicado pela [run #50661823396](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/50661823396)
- [x] [PR #105](https://github.com/vyracare/vyracare-app-finance-mfe/pull/105) promoveu develop para release/v2026.12.20.46; HML publicado pela [run #50662096938](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/50662096938)
- [x] [PR #106](https://github.com/vyracare/vyracare-app-finance-mfe/pull/106) promoveu a release para main; Prod publicado pela [run #50662631065](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/50662631065)
- [x] HEAD de remoteEntry.js retorna HTTP 200 em [Dev](https://d3o6c5c7jpe5f0.cloudfront.net/remoteEntry.js), [HML](https://dfbztyfkhd77y.cloudfront.net/remoteEntry.js) e [Prod](https://d13ueuillnqp0s.cloudfront.net/remoteEntry.js)
- [x] Publicação limitada ao conteúdo de teste/workflow; feature gates permanecem sem alteração
- [ ] Regras de aprovação obrigatória configuradas e revisão formal de aprovador verificada
- [ ] Smoke test autenticado em Dev, HML e Prod
- [ ] Validar os fluxos autenticados no app Android/WebView

A evidência detalhada está em [_bmad-output/implementation-artifacts/financeiro-promocao-sequencial-dev-hml-prod-2026-12-20.md](_bmad-output/implementation-artifacts/financeiro-promocao-sequencial-dev-hml-prod-2026-12-20.md). HTTP 200 do artefato remoto não substitui validação autenticada.

## Checklist Native Federation Dev — 2026-12-20

- [x] Build dos cinco bundles correntes no [run #50692536632](https://github.com/vyracare/vyracare-app-shell/actions/runs/50692536632); pacote duplo validado com SHAs fixos
- [x] [PRs #40–#44](https://github.com/vyracare/vyracare-infra-pipes-angular/pulls) integrados: cache versionado, ETag condicional, validação de cache imutável e trust OIDC fixada
- [x] Os dez papéis OIDC do piloto aceitam o SHA exato do reusable workflow; claims de repo, branch, environment e audience foram preservados
- [x] Workflows Native fixados no SHA vigente e PRs dos cinco remotes integrados nas branches isoladas do piloto
- [x] Dashboard, User, Profile e Proceedings publicados em Dev; ponteiros e `native/remoteEntry.json` responderam HTTP 200 com CORS e cache imutável
- [x] Publicar Finance em Dev; run #50695869019, tentativa 5, passou; pointer e remoteEntry retornaram HTTP 200
- [ ] Executar smoke autenticado Android Dev; run #50698416138 falhou aguardando `input[type=password]` na WebView; investigar a rota inicial
- [ ] Cadastrar `NATIVE_HML_TEST_JWT` em `native-hml-webview` e executar smoke Android HML
- [ ] Após os smokes, promover os cinco remotes em `dev → homologação → produção` e validar shell/ponteiros em cada ambiente
- [ ] Reconciliar drift Terraform do CloudFront; não aplicar plano amplo que remova cache policy ou função ativa

O [relatório Native atualizado](../_bmad-output/implementation-artifacts/native-five-current-bundles-build-2026-12-20.md) contém as evidências, links das execuções e o passo a passo do secret HML.
## Checklist funcional minimo

- cadastro na autenticacao funciona
- login funciona
- shell consome a auth correta por ambiente
- shell carrega os MFEs corretos por ambiente
- APIs de client e proceedings respondem por gateway

## Checklist de governanca

- commits em portugues
- naming dos repositorios consistente
- naming dos recursos AWS consistente
- nenhuma credencial sensivel versionada
- READMEs dos repositorios centrais atualizados
- `.terraform.lock.hcl` versionado nos modulos Terraform executaveis
- nenhum diretorio `bin`, `obj`, `.terraform` ou `publish*` versionado
- especificacao atualizada para refletir o estado entregue e suas decisoes
- testes e builds proporcionais ao risco aprovados
- commits criados e enviados em todos os repositorios alterados
- impedimentos de push registrados explicitamente quando um remoto ou permissao nao existir
