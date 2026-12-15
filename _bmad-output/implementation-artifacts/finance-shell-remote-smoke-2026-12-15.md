# Evidência do remoto financeiro no shell publicado — 15/12/2026

## Configuração por ambiente

As referências atuais de `develop`, `release/v2026.12.15.24` e `main` no repositório `vyracare-app-shell` definem o remote financeiro nos três ambientes. O checkout local inspecionado inicialmente estava em uma branch antiga e não representava esses refs. Não foi aberta alteração de configuração no shell.

| Ambiente | Shell | Remote financeiro |
| --- | --- | --- |
| Dev | `https://dnhcnj7sdnfel.cloudfront.net/` | `https://d3o6c5c7jpe5f0.cloudfront.net/remoteEntry.js` |
| HML | `https://d2ukbrzje889m2.cloudfront.net/` | `https://dfbztyfkhd77y.cloudfront.net/remoteEntry.js` |
| Prod | `https://d13ugmrrfi5a31.cloudfront.net/` | `https://d13ueuillnqp0s.cloudfront.net/remoteEntry.js` |

## Smoke estático do shell

Em 15/12/2026, foram consultados o `index`, o bundle principal, o chunk de rotas Finance (chunk webpack `694`) e o `remoteEntry.js` em cada ambiente. Todos responderam HTTP 200. O chunk de rotas publicado contém a URL do remote correspondente ao ambiente:

| Ambiente | Bundle principal | Chunk de rotas | Remote encontrado no chunk | Respostas |
| --- | --- | --- | --- | --- |
| Dev | `main.f883876c681e0808.js` | `694.5a26d469ebda1b9c.js` | `d3o6c5c7jpe5f0.cloudfront.net/remoteEntry.js` | index, main, chunk e remote: HTTP 200 |
| HML | `main.16e1a97778be1d4b.js` | `694.5566e7c6387636f5.js` | `dfbztyfkhd77y.cloudfront.net/remoteEntry.js` | index, main, chunk e remote: HTTP 200 |
| Prod | `main.bcda6ab74076962a.js` | `694.6cda43bad134cdd2.js` | `d13ueuillnqp0s.cloudfront.net/remoteEntry.js` | index, main, chunk e remote: HTTP 200 |

Este resultado confirma que os artefatos estáticos atualmente servidos pelo shell apontam para o MFE Finance correto em cada ambiente. Ele não valida login, `AuthGuard`/`FinanceGuard`, autorização por empresa, chamadas às APIs Finance nem fluxos de escrita/leitura autenticados.

## CI de integração financeira

- O [run 49610229954](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/49610229954) do PR #72 falhou em `configure-aws-credentials`: `Not authorized to perform sts:AssumeRoleWithWebIdentity`. `Install dependencies`, `Test invoice services` e `Build native development bundle` foram pulados.
- O [run 49532401889](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/49532401889) do PR #73 falhou pela mesma negação OIDC antes de autenticar no CodeArtifact, instalar dependências ou executar o build nativo.
- O [run #49609523608](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/49609523608) comprova o caminho CI central já autorizado: em evento `push` da branch `fix/align-finance-ci-oidc-trust-20261215`, a reusable workflow autenticou via OIDC, acessou CodeArtifact, instalou dependências, compilou e executou testes. A etapa de Access Keys foi pulada. Esse run não altera a autorização dos eventos `pull_request`, cujo subject OIDC difere do subject de branch.
- No PR #72, os jobs isolados `operation-store` e `browser-store` passaram (25 execuções de cada). Eles validam a chave/operação e o armazenamento/migração no navegador; não substituem a integração da aplicação com o backend Finance.
- Para tentar a integração sintética sem mexer na trust, foi criada a branch temporária exata `fix/finance-integrated-ci-20261215`, do `develop` SHA `3ae472b04bb3af9866e0623d6dd9ada907254120`, commit `2296a79649f2f927bf9e271bd7ba3652e7b26980`. O commit só acrescentou essa branch aos filtros de `invoice-durable-validation.yml` e `invoice-form-browser.yml`. Os [runs 49659163464](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/49659163464), [49659163461](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/49659163461) e [49659163979](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/49659163979) foram encerrados sem iniciar runners. A annotation do GitHub informa falha de pagamentos recentes ou limite de gastos excedido. Não houve validação OIDC, instalação ou teste nessa tentativa.
- O workflow `invoice-form-browser.yml` prepara backend sintético e MongoDB descartável com chave JWT sintética; o teste remove credenciais AWS do processo da API. Essa integração não precisa chamar a API nem o banco de produção. A instalação privada do Design System via CodeArtifact ocorre antes do teste e usa credenciais AWS. A tentativa em branch `fix/*` foi impedida pelo bloqueio de cobrança do Actions antes de chegar à etapa de autenticação ou instalação.

### Tentativa local

Em 15/12/2026, `npm test -- --runInBand` no checkout local terminou antes de iniciar o Jest: o shell reportou que `jest` não é reconhecido. Nenhum caso de teste foi executado. Este é um bloqueio de execução local, não um resultado de teste positivo ou negativo.

## Próxima validação

1. Regularizar a cobrança ou o limite de gastos do GitHub Actions; então reexecutar os workflows da branch temporária exata e confirmar instalação, build, formulário no Chromium e integração com o backend/Mongo sintéticos. O fluxo deve continuar no subject de branch `fix/*` já autorizado, sem fazer merge para desenvolver a partir da branch de experimento.
2. Se a instalação limpa continuar dependendo do CodeArtifact, reutilizar o CI central autorizado para leitura do pacote; não ampliar a trust OIDC nem introduzir credenciais de produção no teste.
3. Executar smoke autenticado da interface e API em dev, depois HML e produção, com conta de teste aprovada e validação de permissões e isolamento por tenant.

## Checklist financeiro

- [ ] Executar `clean-install`, testes dos serviços e build do MFE no CI; as tentativas ainda estão bloqueadas por cobrança do GitHub Actions.
- [ ] Executar formulário e integração com backend/Mongo sintéticos no CI; os jobs da branch temporária não iniciaram.
- [ ] Validar o formulário com API Finance autenticada em Dev, HML e Prod.
- [ ] Validar autorização e isolamento por empresa/tenant em cada ambiente.
- [x] Confirmar que os artefatos estáticos publicados do shell apontam para o `remoteEntry.js` Finance correspondente em Dev, HML e Prod.
- [x] Confirmar que `npm test -- --runInBand` local não iniciou casos por falta do executável `jest` no PATH.
