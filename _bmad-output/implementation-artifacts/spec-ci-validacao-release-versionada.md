# Validação de release versionada no CI Angular

**Estado:** integrado ao CI e validado após merge. Sem deploy. **Data:** 06/12/2026.

## Objetivo

Antes de disponibilizar o CD nativo, validar no CI dual a integridade do pacote, os manifests, as referências relativas e a criação de um plano de release por ambiente, commit e hash. O plano é calculado localmente com uma origem fictícia: não faz upload, promoção, exclusão ou alteração de recursos AWS.

## Evidências iniciais

A branch `feat/validate-versioned-release` da infraestrutura, commit `c4b9e93`, adiciona os validadores e os executa no CI dual. Passaram 30 testes locais em Node 24.15.0, incluindo rejeição de arquivos alterados ou extras, referências ausentes, imports inseguros e origem inválida.

O plano foi calculado localmente sobre artefatos de CI de perfil, pacientes, procedimentos e financeiro, para dev, hml e produção: 12 pacotes passaram. O ensaio verifica os arquivos e formatos reconhecidos pelos scripts, mas não comprova assinatura de procedência, segurança do bucket, cache, autenticação ou publicação.

O financeiro `7081803` passou nos CIs duais de [dev](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/47663294436), [hml](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/47663294373) e [produção](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/47663294375). O [CI Webpack padrão](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/47663313040) também passou. Os três pacotes financeiros foram baixados e validados novamente, com 63 arquivos em cada plano.

O [PR 8](https://github.com/vyracare/vyracare-infra-pipes-angular/pull/8) foi integrado à `main` como `36ca435c5902534a0da6aa5128bb3f0a67be5d54`. Depois do merge passaram os CIs duais de [dev](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/47663634121), [hml](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/47663634066) e [produção](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/47663634017), além do [CI Webpack](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/47663649717). O log de dev identificou o commit integrado. Esses fluxos não fazem deploy.

## Critérios pendentes

- [x] Confirmar os CIs duais das três configurações e o fluxo Webpack padrão, incluindo os artefatos.
- [x] Confirmar os CIs após a integração do validador à `main`.
- [ ] Validar separadamente upload, promoção condicional, retenção, IAM/OIDC, cache, rollback e app instalado antes de conectar qualquer CD nativo aos ambientes.
