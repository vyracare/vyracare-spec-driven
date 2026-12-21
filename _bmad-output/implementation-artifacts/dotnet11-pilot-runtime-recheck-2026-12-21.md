# Rechecagem do piloto de runtime .NET 11 — 21/12/2026

## Código atual das seis APIs

As refs remotas atuais foram consultadas diretamente no GitHub. Os seis projetos efetivos em `main` são `net10.0` e usam SDK `10.0.405`. Nas branches `develop` existentes o resultado também é `net10.0`; Finance não tem uma ref `develop` no momento. Este estado corrige o snapshot anterior de 20/12, que registrava `develop` como .NET 11.

| API | `main` SHA | `develop` SHA | Estado atual |
| --- | --- | --- | --- |
| Appointments | `29ac2458617474ee98f35fe34097d5684817713f` | `05a5be346e9dba7a00725c431278a56de0a25c23` | `net10.0`, SDK `10.0.405` em ambas |
| Authentication | `f020c798eb614990413c730a66d0348d3a396416` | `d2a8770379dc03e1ab5b1e7d880ce02bf2b9a0af` | `net10.0`, SDK `10.0.405` em ambas |
| Client | `c6c16d6ccf0e0c8e7a2fc494dcc04b6d7e186be3` | `65687d415c41cd704ab2a1a9374d337a48735bf2` | `net10.0`, SDK `10.0.405` em ambas |
| Finance | `583f8af515a769514a1f485f54307057059270c5` | — (branch ausente) | `net10.0`, SDK `10.0.405` em `main` |
| Proceedings | `70c2988fa4ff3675499ec9a61ef2272f4843fb8c` | `6546a8e8589ab52798e0ee03e9dbf214386678e1` | `net10.0`, SDK `10.0.405` em ambas |
| Tenancy | `966eccbb293d500b811ecd0b5abd074f0dcdf1b9` | `1e603dbe3d77f5a8449ae28bd4d0b76df7083f54` | `net10.0`, SDK `10.0.405` em ambas |

As seis branches `codex/dotnet11-dev-pilot-20261220` ainda contêm projetos `net11.0`, mas são refs candidatas separadas. Elas não correspondem às refs efetivas acima. Os workflows remotos presentes em `main`/`develop` foram examinados; nenhum passa `dotnet11-custom-al2023` ao CD. Nenhum piloto de API está ativo.

## Runtime implantado e isolamento

Uma consulta read-only a `aws lambda list-functions` em `us-east-1` encontrou as 18 Lambdas das seis APIs, todas `dotnet10` com pacote `Zip`. A consulta da função fixa `vyracare-dotnet11-pilot-dev` retornou `ResourceNotFound`. Não houve alteração de função, alias, configuração ou ambiente.

Os PRs de infraestrutura #37, #19 e #39 foram integrados. O root `infra-dotnet11-pilot` está no repositório, mas usa `enable_pilot=false` por padrão; o workflow associado só roda validações Terraform e testes estáticos, sem chamadas AWS.

O modo `dotnet11-custom-al2023` do CD genérico não usa o root isolado. O Terraform genérico atua em `aws_lambda_function.backend_api` do caller e o alias candidato `dotnet11-pilot` fica na mesma função que mantém o alias `live`. A role do root isolado espera o GitHub Environment `dotnet11-dev-pilot`, que não é declarado pelo job genérico. Assim, o fluxo genérico não comprova um piloto isolado.

O [PR #40 da infraestrutura](https://github.com/vyracare/vyracare-infra-pipes-dot-net/pull/40) adiciona uma trava que recusa esse modo no começo do CD genérico, antes de checkout, credenciais ou Terraform; o modo managed .NET 10 continua inalterado. Essa trava é preventiva e não substitui o workflow dedicado que precisa chamar o root isolado. No head `f7345a04fb2cd280ad7f40c3f096af32904164a1` do PR #40, os checks `validate-dotnet11-release-path`, `guard` e `validate` passaram (runs #50753135622, #50753135655 e #50753135643). O PR #40 foi integrado em 21/12/2026 no merge commit `fe3531d73797bce42761c806a522c772ea1bc670`, após os três checks passarem. Não houve deploy.

## Inventário IAM e bloqueios

Consultas somente de leitura não encontraram role com o prefixo `vyracare-dotnet11-pilot-dev` nem bucket com prefixo `vyracare-dotnet11`. Há um provider GitHub OIDC na conta, mas isso não prova que exista role de deploy/trust do piloto. A consulta `ssm:DescribeParameters` foi negada por IAM; portanto, os parâmetros dedicados não puderam ser verificados, e nenhum valor foi lido.

Ainda faltam um workflow dedicado que use o GitHub Environment/trust correto, bucket privado versionado e artefato imutável, parâmetros SecureString e KMS dedicados, backend Terraform remoto com locking e um plano de invocação/endpoint. Depois disso, o piloto precisa comprovar startup, acesso SSM/KMS, autorização/isolamento, logs e rollback antes de qualquer promoção.

## Decisão

As seis APIs e as 18 Lambdas existentes permanecem em .NET 10. A migração .NET 11 não pode ser considerada concluída por causa de branches experimentais, builds anteriores ou testes sintéticos. Nenhum `terraform apply`, upload de artefato, invoke Lambda, mudança IAM, deploy ou promoção foi executado nesta rechecagem.
