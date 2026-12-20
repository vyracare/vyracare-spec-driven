# Auditoria do piloto isolado .NET 11 em Dev — 20/12/2026

## Decisão

O caminho do PR #37 ainda não deve ser usado para um piloto isolado. Ele protege o tráfego do alias `live` durante a tentativa, mas atualiza a Lambda indicada pelo caller e cria o alias candidato nessa mesma função. O fluxo não fornece hoje isolamento de função, de dados nem de role OIDC com escopo comprovado. Nenhuma mudança de IaC ou workflow foi aplicada nesta auditoria.

## Evidência do PR #37

O [PR #37](https://github.com/vyracare/vyracare-infra-pipes-dot-net/pull/37) foi integrado em `703ced3d1b7c1473d1ac15a748d89e90afa3a8a4`. Os checks `validate-dotnet11-release-path` e `guard` passaram antes do merge. O CI executou validação Terraform com provider AWS mockado e testes Python do gate e pacote; não executou deploy ou invocação em Lambda.

Na implementação integrada:

- `infra-generic/main.tf` aplica o runtime alternativo sobre `aws_lambda_function.backend_api`, cujo nome vem do caller. O alias `dotnet11-pilot` aponta para uma versão da mesma função. O alias `live` é mantido apontando para a versão anterior, então a rota atual continua no alias existente; isso não cria uma Lambda independente.
- O workflow exige que a função-alvo tenha um alias `live` antes do pacote candidato. Um recurso novo chamado `vyracare-dotnet11-pilot-dev` não satisfaz esse pré-requisito e o módulo também cria API Gateway, rotas e demais recursos do stack genérico.
- A role de execução criada pelo módulo permite `ssm:GetParameter` e `ssm:GetParameters` em `parameter/vyracare/*`. Esse escopo não é adequado para uma função piloto com acesso somente aos parâmetros isolados de Dev.
- O fluxo de artefato gera o bucket e o objeto versionado, porém usa a mesma role do deploy para Terraform e upload. O workflow chama `terraform init` sem backend configurado; o módulo não declara backend remoto para preservar state e suportar limpeza/reexecução auditável.

## Caller e role OIDC

O workflow reutilizável `.github/workflows/cd-generic-dot-net.yml` lê `secrets.AWS_DEPLOY_ROLE_ARN`, exige que esteja preenchido no modo custom e assume essa role por OIDC. O repositório de infraestrutura não contém a trust policy nem a policy de permissões dessa role. A role `lambda_exec` no Terraform é a role de execução da aplicação, não a role que GitHub Actions assume.

Na versão `main` consultada em 20/12/2026, os seis workflows `publish.yml` de Authentication, Client, Tenancy, Proceedings, Appointments e Finance são disparados por push em `main`, concedem `id-token: write` e não oferecem `workflow_dispatch` nem passam `lambda-runtime-mode`. Portanto, esses callers usam o default gerenciado; a tentativa custom exige a branch `develop` e não tem caller manual específico. Não foi possível confirmar, apenas pelo código versionado, uma role configurada com trust restrito ao repositório e branch do piloto. Nenhum valor de secret foi consultado.

## Dados de aplicação

Para a Finance API, `Program.cs` carrega parâmetros de Mongo e JWT no início. O `MongoFinanceIndexInitializer` também inicia com a aplicação. A configuração genérica atual aponta para parâmetros compartilhados de Dev e banco `vyracare_db_dev`. Reutilizá-los deixaria o piloto conectado ao banco de desenvolvimento compartilhado.

Um piloto isolado requer uma URI de Mongo com usuário restrito a um banco dedicado de teste e um parâmetro de JWT próprio para o piloto. Esses parâmetros, suas ARNs e o destino de dados ainda não estão definidos no código observado. A escolha da API para o primeiro piloto também precisa ser explícita.

## Interface proposta, fail-closed

Antes de habilitar deploy, o fluxo deve consumir um manifest versionado cuja chave seja `deploymentEnabled`, iniciando sempre em `false`. Se estiver `false`, se qualquer campo obrigatório estiver vazio ou se branch/repositório/função não coincidirem com os valores autorizados, o job deve encerrar antes de solicitar credenciais OIDC.

Esboço de interface (não é configuração executável):

```json
{
  "schemaVersion": 1,
  "deploymentEnabled": false,
  "functionName": "vyracare-dotnet11-pilot-dev",
  "backendRepository": null,
  "branch": "develop",
  "projectPath": null,
  "assemblyName": null,
  "region": null,
  "artifactBucket": null,
  "githubEnvironment": "dotnet11-dev-pilot",
  "deployRoleArnSecret": "AWS_DEPLOY_ROLE_ARN",
  "mongoParameterName": null,
  "jwtParameterName": null,
  "terraformState": {
    "backend": null,
    "bucket": null,
    "key": null
  }
}
```

O futuro workflow deve usar apenas o target fixo, não aceitar nomes arbitrários para funções. Deve chamar diretamente o alias `dotnet11-pilot` da Lambda candidata, sem API Gateway ou alias `live`, validar resposta de saúde e ter uma remoção/rollback explícita para função, alias, role e artefatos após a janela de retenção.

## Inputs que faltam para um PR de implementação seguro

1. API/repositório escolhido e caminho do projeto/assembly .NET 11 para o piloto.
2. Processo autorizado para criar a role OIDC de deploy e o ARN a disponibilizar como `AWS_DEPLOY_ROLE_ARN`. A trust deve restringir `aud` e `sub` ao repositório escolhido e ao environment `dotnet11-dev-pilot`, com o environment configurado para aceitar somente a branch `develop`. As permissões da role devem se limitar à função `vyracare-dotnet11-pilot-dev`, à role de execução dedicada, ao bucket/prefixo de artefato e aos logs do candidato.
3. URI e ARN do parâmetro SSM para Mongo isolado de Dev, nome do banco dedicado e ARN do parâmetro de JWT do piloto. Nenhum valor secreto deve entrar no manifest ou na documentação.
4. Nome/política de retenção do bucket versionado de artefatos, backend/state remoto e chave de state para permitir limpeza e reexecução sem state efêmero.
5. Caller `workflow_dispatch` restrito a `develop`, com `id-token: write`, manifest validado antes de OIDC e deploy desligado até todos os itens acima estarem provisionados.

## Limites desta auditoria

Esta análise foi somente de código e workflows versionados. Não inspecionou valores de secrets, trust policies existentes na conta, parâmetros SSM, dados Mongo, nem estado remoto. Não executou `terraform apply`, não criou/alterou funções AWS, roles ou buckets e não validou um piloto real. O PR #37 continua sendo um caminho candidato para o módulo genérico; não é evidência de um piloto isolado.
