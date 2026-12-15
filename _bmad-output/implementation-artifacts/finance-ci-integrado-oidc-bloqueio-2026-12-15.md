# Bloqueio de CI integrado do MFE financeiro

Data: 15/12/2026

## Verificação dos PRs

- O [PR #72](https://github.com/vyracare/vyracare-app-finance-mfe/pull/72) executa o workflow `Invoice durable integration validation` como evento `pull_request`, com `develop` como origem e `release/v2026.12.15.33` como destino. A [execução 49610229954](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/49610229954) falha no `configure-aws-credentials` com `Not authorized to perform sts:AssumeRoleWithWebIdentity`, antes da instalação npm.
- O [PR #73](https://github.com/vyracare/vyracare-app-finance-mfe/pull/73) usa a branch `experiment/native-finance-current-ci`. A [execução 49532401889](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/49532401889) também falha em `AssumeRoleWithWebIdentity`.
- A instalação limpa precisa do pacote privado `@vyracare/design-system@2.0.1`, cujo `resolved` no `package-lock.json` aponta para o CodeArtifact privado. O workflow `invoice-durable-validation.yml` tenta obter acesso ao CodeArtifact por OIDC. O workflow de formulário também baixa dependências privadas e testa a migração com API simulada e MongoDB descartável.

## Conclusão

Não há alteração somente de workflow que permita reproduzir a instalação limpa e o teste integrado usando esse pacote privado sem uma forma de autenticação ao repositório. Remover o passo OIDC faria a instalação falhar por falta de acesso ao CodeArtifact. Usar um pacote ou build previamente empacotado mudaria a validação para um artefato preexistente e não testaria a instalação das dependências do commit do PR.

O [PR #74](https://github.com/vyracare/vyracare-app-finance-mfe/pull/74) tem CI verde para os jobs isolados de armazenamento, que não acessam AWS. Isso confirma esses testes e não substitui build limpo nem teste do formulário/API.

## Ação para o administrador

1. Confirmar se o segredo de Actions `AWS_ROLE_ARN` aponta para `arn:aws:iam::510253726006:role/vyracare-finance-mfe-ci-codeartifact`.
2. Para o teste de PR, decidir uma forma de autenticar o acesso ao CodeArtifact com menor privilégio. O subject padrão do evento `pull_request` não limita a branch de destino. Não adicionar esse subject genérico à role sem revisar a exposição a todos os workflows de PR do repositório.
3. Para o teste Native da branch experimental, somente autorizar um subject de branch específico depois de confirmar que a role e o workflow são os pretendidos. A trust policy consultada permite refs `feat/*`, `fix/*`, `feature/*` e `release/*`, sem incluir `experiment/native-finance-current-ci`.
4. Depois da decisão de identidade e trust, repetir a instalação limpa e o formulário Angular/API/Mongo em dados descartáveis.

Nenhuma credencial foi adicionada, nenhuma confiança AWS foi alterada e nenhum workflow foi modificado nesta análise. As execuções mantiveram o bloqueio em `AssumeRoleWithWebIdentity`.