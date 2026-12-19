# Pré-verificação IAM do piloto .NET 11 — 19/12/2026

## Resultado sem alterações na AWS

Consultei o caller identity ativo e executei `iam:SimulatePrincipalPolicy` para a identidade local. O simulador retornou `allowed` para 12 ações de preparação e promoção do piloto:

- Lambda: `CreateFunction`, `UpdateFunctionConfiguration`, `UpdateFunctionCode`, `CreateAlias`, `UpdateAlias`.
- IAM: `PassRole`, `CreateRole`, `PutRolePolicy`.
- S3: `CreateBucket`, `PutBucketPolicy`.
- CloudFront: `CreateDistribution`, `UpdateDistribution`.

Para `cloudtrail:DescribeTrails` e `cloudtrail:LookupEvents`, o simulador retornou `implicitDeny`. Uma chamada real somente de leitura a `DescribeTrails` confirmou: `AccessDeniedException`, pois não há política baseada em identidade que permita `cloudtrail:DescribeTrails`.

A simulação usou `Resource: "*"`; ela não comprova os limites de condições, SCPs, permission boundaries ou permissões efetivas das roles OIDC do Actions. Não criei, alterei nem removi recursos ou políticas.

## Permissão necessária para liberar a consulta de auditoria

Se a organização autorizar que esta identidade consulte metadados de trilhas e eventos de gerenciamento, um administrador AWS pode conceder apenas estas ações de leitura à identidade auditora apropriada:

```json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Sid": "ReadCloudTrailConfigurationAndManagementEvents",
      "Effect": "Allow",
      "Action": [
        "cloudtrail:DescribeTrails",
        "cloudtrail:LookupEvents"
      ],
      "Resource": "*"
    }
  ]
}
```

O AWS Service Authorization Reference não lista tipos de recursos para essas duas ações, por isso a política usa `Resource: "*"`. Isso habilita leitura no escopo da conta; não concede criação, alteração ou exclusão de trilhas. A administração da AWS ainda pode restringir a identidade por SCP, boundary ou política de sessão. [Referência oficial de ações e recursos do CloudTrail](https://docs.aws.amazon.com/service-authorization/latest/reference/list_cloudtrail.html).

## Relação com o piloto .NET 11

O [PR de infraestrutura #19](https://github.com/vyracare/vyracare-infra-pipes-dot-net/pull/19) segue como rascunho. Ele mantém `dotnet10` por padrão e acrescenta uma opção explícita `provided.al2023`; a validação ali descrita é estrutural/sintética e não prova execução de APIs no Lambda. O PR #25 também valida uma condição do pacote, não a implantação real.

Em 19/12/2026, .NET 11 é suportado pela Microsoft como STS até novembro de 2028, enquanto o runtime gerenciado mais recente listado pela AWS Lambda é `dotnet10`; para executar .NET 11 no Lambda será necessário o runtime próprio. [Política de suporte .NET](https://learn.microsoft.com/dotnet/core/releases-and-support), [runtimes do Lambda](https://docs.aws.amazon.com/lambda/latest/dg/lambda-runtimes.html).

## Próxima confirmação

O bloqueio de auditoria só fecha quando uma identidade autorizada liberar as duas ações e as consultas reais passarem. Para o piloto, ainda é necessário validar o pacote real e as roles OIDC efetivas, implementar o CD/reversão e executar a API isolada. As permissões simuladas da identidade local não substituem essas verificações.
