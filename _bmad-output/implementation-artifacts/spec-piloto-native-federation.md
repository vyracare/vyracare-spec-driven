---
title: Piloto isolado Native Federation no shell e dashboard
type: feature
created: 2026-12-03
status: in-review
route: dispatch
baseline_commit: '42d29dcbc491faa5d724ee808d70146f63ffc43b'
review_loop_iteration: 0
context: []
---

<frozen-after-approval reason="plano autorizado pelo usuario">

## Intent

**Problema:** shell e remotos usam Webpack Module Federation; a viabilidade de migrar gradualmente para Native Federation ainda nao foi demonstrada.

**Abordagem:** criar piloto isolado com shell e dashboard em Native Federation e testar, com evidencias, a convivencia com remotos Webpack e a estrategia de corte por ambiente.

## Boundaries & Constraints

**Sempre:** manter Angular e versoes compativeis; proteger contratos e sessoes; executar em checkouts isolados; registrar resultados reais, dependencias, riscos e alternativas; usar dados sinteticos nos testes.

**Nunca:** publicar combinacao incompativel, sobrescrever alteracoes locais, modificar bancos reais ou presumir coexistencia; promover depois apenas na ordem dev, hml e prod com testes e rollback.

## I/O & Edge-Case Matrix

| Cenario | Entrada | Esperado |
| --- | --- | --- |
| Dashboard | host e remoto Native Federation | rotas e componentes carregam com dependencias compativeis |
| Remoto legado | host Native Federation e remoto Webpack existente | avaliar carregamento e identidade Angular; registrar erro se falhar |
| Remoto ausente | manifesto indisponivel | falha controlada sem travar login ou host |
| Regressao | sessao e navegacao existentes | login, guards e rotas preservados com servicos simulados |

</frozen-after-approval>

## Code Map

- `vyracare-app-shell/angular.json`, `webpack.config.js` e `src/main.ts`: builder, compartilhamento singleton e bootstrap.
- `vyracare-app-shell/src/app/app.routes.ts` e `src/environments/`: carregamento dos cinco remotos e URLs por ambiente.
- `vyracare-app-dashboard-mfe/webpack.config.js`, `angular.json` e `src/app/app.routes.ts`: expor `./Routes` e `./App`.
- `vyracare-spec-driven/02-architecture/plano-executavel-native-federation-dotnet11.md`: compatibilidade, gates, mobile e rollout.

## Tasks & Acceptance

- [x] Preparar checkouts isolados em revisoes registradas e ferramenta Node suportada.
- [x] Construir host e dashboard com adapter Native Federation compativel com Angular 22.3.
- [x] Testar dashboard e ao menos um remoto Webpack em navegador; demonstrar limites de compartilhamento ou registrar falha.
- [x] Testar recuperacao de remoto indisponivel, roteamento e viewport mobile, com dados sinteticos.
- [x] Registrar passos reproduziveis, evidencias, revisoes, decisao sobre corte e impactos em CI/CD e mobile.

**Acceptance Criteria:** Dado o host do piloto, quando abre dashboard, entao carrega as rotas sem erro de runtime. Dado remoto Webpack, quando navega pelo host, entao seu funcionamento ou incompatibilidade e comprovado. Dado remoto inacessivel, quando usuario tenta acessar, entao o resultado nao deve bloquear o login e o erro deve ser registrado.

## Implementation Notes

As branches experimentais foram publicadas sem implantar. O carregador legado direto falhou; a ponte com bibliotecas pre-carregadas permitiu os testes locais. O manifesto local e os ajustes experimentais nao estao prontos para deploy. Evidencias e limitacoes: [relatorio do piloto](../../02-architecture/native-federation-piloto.md).

## Spec Change Log

## Review Triage Log

Revisao manual: registrada como pendencia a API depreciada do loader nativo, o uso experimental de `loaded`, a configuracao por ambiente, a verificacao do host remoto ausente, CORS/CSP, CI/CD, rollback, sessao real e aplicativo instalado. Nao foi efetuada revisao independente automatizada.

## Verification

Node 24 em container: builds de desenvolvimento e producao, shell 129 testes e dashboard 37 testes. Chromium com viewport mobile, cinco areas e APIs simuladas, mais teste de indisponibilidade de remoto e manifesto; detalhes e limitacoes no relatorio. O piloto nao foi publicado em dev, hml ou prod.

## Falha do manifesto do host

O shell experimental `48c6148` exibe aviso e recarregamento quando a inicializacao do host falha. Chromium simulou indisponibilidade do manifesto e recuperacao para login em viewport mobile; build development e 149 testes unitarios passaram. CSP real, revisao e integracao continuam pendentes.
O incremento `338f619` separou o CSS do fallback em arquivo do shell; build e teste de navegador passaram novamente, inclusive verificando o estilo. A CSP efetiva dos ambientes continua sem validacao.
O commit `6de40b7` evita processamento critico indevido do CSS de recuperacao; build otimizado e teste do fallback no Chromium passaram sem o aviso anterior. CSP real permanece pendente.
O teste CSP sintetico identificou falha anterior ao JavaScript quando scripts `blob:` sao bloqueados. O commit `e6adafd` adicionou mensagem HTML inicial com link de recarregamento; build e teste Chromium passaram para manifesto ausente e bloqueio de blob. Isso nao valida o aplicativo sob CSP nem resolve o requisito de blob do runtime; politica final permanece pendente.