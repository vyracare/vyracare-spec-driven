# Validação local do piloto .NET 11 em Tenancy — 2026-12-23

## Merge e código

O PR [#55](https://github.com/vyracare/vyracare-api-tenancy/pull/55) foi integrado em `main` no commit `ebdd0164b41520faf4cb6c6afcb942a99683b315`. O merge atualiza `global.json` para SDK `11.0.101`, projeto e testes para `net11.0` e adiciona uma esteira de validação do release path sem deploy.

## Evidência local pós-merge

Como o SDK 11.0.101 não estava instalado na máquina, foi instalado em diretório temporário, sem alterar o SDK global do Windows. No commit `ebdd016`, foram executados os comandos da esteira:

- `dotnet restore` da API e projeto de testes, com NuGet audit e `NU1900`–`NU1905` elevados a erro: ambos passaram.
- `dotnet test Vyracare.Tenancy.Tests/Vyracare.Tenancy.Tests.csproj -c Release --no-restore`: 28 passaram, 0 falharam, 0 ignorados.
- `dotnet publish Vyracare.Tenancy.csproj -c Release -r linux-x64 --self-contained false`: passou localmente e gerou 38 arquivos.

O teste `InvitationMongoRecoveryTests.cs:51` emite o aviso não fatal xUnit2031 sobre `Where` antes de `Assert.Single`. O publish local não foi enviado à AWS.

## Gates externos pendentes

O CI do PR #55, tentativa 3 ([run #51247409004](https://github.com/vyracare/vyracare-api-tenancy/actions/runs/51247409004/attempts/3)), foi bloqueado antes do primeiro step pela anotação de billing do GitHub. O `PUBLISH` em `main` ([run #51259438744](https://github.com/vyracare/vyracare-api-tenancy/actions/runs/51259438744)) também não iniciou steps, portanto não implantou. Isso não substitui CI remoto nem comprova o runtime do Lambda.

O PR [#53 de infraestrutura](https://github.com/vyracare/vyracare-infra-pipes-dot-net/pull/53) continua aberto com `REVIEW_REQUIRED`. O plano Terraform anterior apenas propõe atualização in-place da role OIDC; nenhuma alteração foi aplicada. Sem revisão independente, role atualizada e `AssumeRoleWithWebIdentity` comprovado, o deploy .NET 11 em Lambda permanece pendente.
