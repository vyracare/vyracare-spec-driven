# Estado atual de .NET 11 e AWS Lambda

Data do inventário: 21/12/2026.

## Código por API

| Repositório | main | SHA main | develop | SHA develop |
| --- | --- | --- | --- | --- |
| api-appointments | net10.0 | 29ac2458617474ee98f35fe34097d5684817713f | net10.0 | 05a5be346e9dba7a00725c431278a56de0a25c23 |
| api-authentication | net10.0 | f020c798eb614990413c730a66d0348d3a396416 | net10.0 | d2a8770379dc03e1ab5b1e7d880ce02bf2b9a0af |
| api-client | net10.0 | c6c16d6ccf0e0c8e7a2fc494dcc04b6d7e186be3 | net10.0 | 65687d415c41cd704ab2a1a9374d337a48735bf2 |
| api-finance | net10.0 | 304bb3ee205527b775a2c18f337d4d7863eefdd4 | net10.0 | 9b1c46972986c27e14030e4fb29964e84ad8672b |
| api-proceedings | net10.0 | 70c2988fa4ff3675499ec9a61ef2272f4843fb8c | net10.0 | 6546a8e8589ab52798e0ee03e9dbf214386678e1 |
| api-tenancy | net10.0 | 966eccbb293d500b811ecd0b5abd074f0dcdf1b9 | net10.0 | 1e603dbe3d77f5a8449ae28bd4d0b76df7083f54 |

## Versões e Lambda

A Microsoft lista .NET 11 como STS e .NET 10 como LTS, ambos com suporte até novembro de 2028. O .NET 11 é a versão mais recente da linha .NET na data deste inventário, mas o suporte STS não equivale a runtime gerenciado disponível na AWS Lambda. A AWS informa que adiciona runtimes gerenciados quando a linguagem alcança a fase LTS; portanto, o piloto .NET 11 deste projeto precisa usar runtime customizado, como o scaffold provided.al2023 do PR #19 de infraestrutura.

Fontes oficiais:

- [Microsoft: versões, patches e suporte do .NET](https://learn.microsoft.com/en-us/dotnet/core/releases-and-support)
- [AWS Lambda: runtimes e lançamentos futuros](https://docs.aws.amazon.com/lambda/latest/dg/lambda-runtimes.html)

O runtime observado nas funções existentes continua dotnet10. O PR #19 integrou um scaffold de piloto com enable_pilot=false; não houve apply, criação de Lambda, mudança de alias ou deploy .NET 11.

## Bloqueios e próximos passos

A identidade local local_aws_user recebe AccessDenied em consultas mínimas de SSM, CloudTrail e IAM Access Analyzer. Ainda não foi confirmado bucket privado/versionado para o artefato, backend Terraform com locking, parâmetros SecureString/KMS exclusivos nem a role OIDC de piloto. O endpoint HTTP e os testes de observabilidade, rollback, autorização e isolamento também precisam existir antes de qualquer promoção.

Manter as seis APIs em .NET 10 até que o administrador AWS habilite o acesso mínimo revisado e o piloto isolado passe em Dev. Depois disso, seguir Dev → HML → produção; não promover o runtime por inferência a partir de build/CI.