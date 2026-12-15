# Diagnóstico do OIDC no CI financeiro

Data: 15/12/2026

## Resultado

O job de instalação limpa do [PR #72 do MFE financeiro](https://github.com/vyracare/vyracare-app-finance-mfe/pull/72) falhou antes de acessar o CodeArtifact. O log da [execução 49607746483](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/49607746483) identifica o evento como `pull_request` e termina com `Not authorized to perform sts:AssumeRoleWithWebIdentity`.

A configuração OIDC do repositório usa subject imutável com prefixo `repo:vyracare@232079025/vyracare-app-finance-mfe@1455344612`. Esse dado veio da leitura da configuração OIDC do repositório no GitHub. O `AWS_ROLE_ARN` usado no workflow é um segredo mascarado e seu valor não pode ser confirmado pelo log.

## Role consultada na AWS

A role `arn:aws:iam::510253726006:role/vyracare-finance-mfe-ci-codeartifact` aceita audiência `sts.amazonaws.com` e subjects para refs `feat/*`, `fix/*`, `feature/*` e `release/*`. A policy associada concede leitura do repositório CodeArtifact do design system e a obtenção do token de serviço CodeArtifact.

O job que falhou ocorreu no evento `pull_request`, com base `release/v2026.12.15.33` e head `develop`. O evento não utiliza um subject de ref `refs/heads/...`. Se o segredo `AWS_ROLE_ARN` apontar para essa role, a confiança atual não corresponde ao contexto do job. A identidade da role referenciada pelo segredo continua sem confirmação.

O Terraform em `vyracare-app-finance-mfe/infra/ci-oidc/main.tf` também diverge do estado consultado na AWS. O código omite `release/*`, que está presente na trust policy atual. O README da pasta determina configurar backend de estado seguro, importar recursos existentes e revisar o plano antes de qualquer aplicação. A documentação pede que esse fluxo seja preservado.

## Tratamento adotado

Nenhuma política IAM foi alterada e nenhuma execução foi repetida sob outra branch ou outro contexto OIDC. As evidências disponíveis não permitem atribuir com certeza o segredo do workflow à role consultada.

Antes de mudar a confiança, confirmar com o administrador qual ARN está configurado em `AWS_ROLE_ARN`. Se for a role de leitura do CodeArtifact, avaliar o evento e o subject necessários junto ao workflow. O subject para `pull_request` não identifica a branch de destino, então acrescentá-lo à role ampliaria o acesso de todos os workflows compatíveis com esse evento. Não aplicar essa ampliação sem revisar o escopo dos workflows e o plano Terraform.

## Estado relacionado

O [PR #74](https://github.com/vyracare/vyracare-app-finance-mfe/pull/74) foi integrado em `develop`. Seus jobs de armazenamento passaram, mas isso não executou a instalação limpa nem a integração do formulário com API e MongoDB. O PR #72 continua aberto e os jobs de instalação limpa falham no passo OIDC.

Nenhuma execução AWS do backend, migração de dados, deploy ou alteração de ambiente foi feita nesta investigação.
