# Alinhar o Terraform do OIDC financeiro com a role ativa

Data: 15/12/2026

## Alteração

A configuração `vyracare-app-finance-mfe/infra/ci-oidc/main.tf` passa a incluir exatamente o subject de ref `release/*` na lista existente da role `vyracare-finance-mfe-ci-codeartifact`.

A alteração acompanha a trust policy lida na AWS. Mantém o subject imutável do repositório, a audiência `sts.amazonaws.com`, e os subjects atuais `feat/*`, `fix/*` e `feature/*`. Não adiciona subjects ou permissões. A policy CodeArtifact, os recursos e as roles de deploy não foram modificados.

Commit da alteração: `814036a` na branch `fix/align-finance-ci-oidc-trust-20261215`. O [PR de código #76](https://github.com/vyracare/vyracare-app-finance-mfe/pull/76) foi integrado em `develop` no merge `3ae472b04bb3af9866e0623d6dd9ada907254120`, após o [CI aprovado](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/49609523608).

## Validação local

- `terraform fmt -check infra/ci-oidc/main.tf`: passou.
- `terraform -chdir=infra/ci-oidc validate -no-color`: configuração válida com provider AWS 6.75.0.
- Revisão do diff: somente uma entrada `release/*` na lista de subjects.

Nenhum plano foi gerado e nenhum `terraform apply` foi executado. O merge atualiza somente o código em `develop`. A role ativa na AWS não foi alterada. O README da pasta exige configurar backend seguro, importar os recursos existentes e revisar o plano antes de gerenciar as roles com Terraform.

## Limite da correção

O OIDC do job de pull request continua sem validação. A execução do [PR #72](https://github.com/vyracare/vyracare-app-finance-mfe/pull/72) falha no evento `pull_request`, que não corresponde a uma ref `refs/heads/release/*`. Esta alteração reconcilia a configuração Terraform com o estado ativo para refs de branch. Ela não amplia a confiança para eventos de pull request e não corrige por si só a falha desse job.
