# Reauditoria do piloto .NET 11 — 23/12/2026

## Estado observado

- A função `vyracare-dotnet11-pilot-dev` está ativa como Lambda ZIP com runtime customizado `provided.al2023`, handler `bootstrap`, versão 1 no alias `dotnet11-pilot`. `LastModified`: 23/12/2026 04:12 UTC.
- As roles de execução e deploy, três parâmetros SSM `SecureString` no prefixo esperado e o log group do piloto existem. Não foram lidos valores de parâmetros nem segredos.
- As métricas desde 22/12 mostram 3 invocações, 0 erros e 0 throttles. Isso comprova invocação da função, não teste HTTP autenticado, isolamento de tenant, logs úteis ou rollback real.
- A origem e o digest do ZIP não foram associados a um commit ou run de CI. A consulta somente leitura ao CloudTrail não encontrou os eventos pesquisados. Também não foi possível afirmar que inexiste bucket de artefatos: um bucket externo pode ter outro nome.
- As 18 Lambdas dos seis APIs continuam em runtime gerenciado `dotnet10`. O código `main` de Tenancy mudou para `net11.0` após o PR [#55](https://github.com/vyracare/vyracare-api-tenancy/pull/55), enquanto as funções implantadas continuam em `dotnet10`. Não fazer nova publicação de Tenancy até resolver e validar esse desalinhamento.

## CI e governança

- Os checks de Tenancy do PR #55 e os runs de publicação/validação [#51259438744](https://github.com/vyracare/vyracare-api-tenancy/actions/runs/51259438744) e [#51262910265](https://github.com/vyracare/vyracare-api-tenancy/actions/runs/51262910265) não iniciaram jobs. A anotação oficial do GitHub aponta pagamento recente recusado ou limite de gastos; isso não é falha observada de compilação.
- O PR [Infra .NET #53](https://github.com/vyracare/vyracare-infra-pipes-dot-net/pull/53) tem `validate-dotnet11-release-path` aprovado, mas permanece aguardando revisão independente.
- Não há PRs abertos nos seis repositórios de APIs. Nenhuma mudança ou invocação AWS foi iniciada nesta reauditoria.

## Decisão de runtime

- Em 23/12/2026, a política oficial da Microsoft lista .NET 11.0.1 como Active STS e .NET 10.0.16 como Active LTS. [Política oficial de suporte .NET](https://dotnet.microsoft.com/en-us/platform/support/policy)
- A lista oficial de runtimes AWS Lambda inclui `dotnet10`, mas não `dotnet11`; a AWS informa que runtimes gerenciados de novas versões são disponibilizados quando atingem LTS. O piloto usa `provided.al2023` e precisa manter/publicar o runtime customizado e seu bootstrap. [.NET Lambda runtimes](https://docs.aws.amazon.com/lambda/latest/dg/lambda-runtimes.html)

## Pendências para promover o piloto

- [ ] Restaurar a execução de CI e validar os checks de Tenancy e da infraestrutura.
- [ ] Rastrear o artefato atualmente implantado até commit, workflow e SHA-256.
- [ ] Executar teste HTTP autenticado com dados sintéticos, incluindo autorização e isolamento entre tenants.
- [ ] Verificar logs, métricas e alarmes úteis, além de invocação sem erros.
- [ ] Testar rollback real de versão/alias em Dev e registrar recuperação.
- [ ] Repetir o piloto isolado em HML e produção, com o mesmo artefato imutável e aprovação por ambiente.
- [ ] Decidir se os seis APIs devem usar o runtime customizado .NET 11 ou permanecer em .NET 10 LTS até haver caminho gerenciado suportado; alinhar Tenancy antes de publicar novamente.

Nenhuma credencial SSM foi exposta. A função não foi invocada nem alterada; os resultados são leitura de estado e métricas existentes.
## Rechecagem remota de Tenancy e runtimes — 23/12/2026

- [x] A execução de validação sem deploy de Tenancy [#51262910265](https://github.com/vyracare/vyracare-api-tenancy/actions/runs/51262910265) passou restore com auditoria, testes e publicação self-contained Linux. Ela não assumiu a role AWS nem atualizou Lambda.
- [x] O publish automático de Tenancy [#51259438744](https://github.com/vyracare/vyracare-api-tenancy/actions/runs/51259438744) falhou antes de executar qualquer step (`steps=[]`); portanto não publicou artefato nem alterou o runtime. Não é evidência de falha de compilação.
- [x] A inspeção das branches confirmou `main` com SDK `11.0.101`/`net11.0` e `develop` com SDK `10.0.405`/`net10.0`. Isso deixa uma diferença entre fonte de produção e fonte de desenvolvimento; nenhum deploy deve usar `main` até que a separação do piloto e o caminho de release estejam validados.
- [x] A consulta read-only atual à AWS encontrou 18 Lambdas de negócio das seis APIs em `dotnet10`; a Lambda isolada `vyracare-dotnet11-pilot-dev` permanece em `provided.al2023`. Nenhuma função foi alterada ou invocada nesta leitura.
- [x] O PR de infraestrutura [#53](https://github.com/vyracare/vyracare-infra-pipes-dot-net/pull/53) está `OPEN`, `MERGEABLE`, aguardando revisão independente (`REVIEW_REQUIRED`); seu check de validação passou no run [#51357296635](https://github.com/vyracare/vyracare-infra-pipes-dot-net/actions/runs/51357296635).
- [ ] Ainda é necessário obter revisão independente do PR #53, validar a assunção OIDC por um workflow de piloto restrito a `develop` e ao environment `dotnet11-dev-pilot`, rastrear o pacote até commit/SHA-256, testar autenticação/isolamento/logs e demonstrar rollback real antes de avançar o piloto.
- [ ] A migração das seis APIs e a promoção do runtime .NET 11 para HML/produção continuam pendentes. Manter as APIs de negócio em .NET 10 enquanto o piloto customizado não cumprir esses gates.
## Decisão de menor privilégio para preflight OIDC — 23/12/2026

- [x] A trust policy atual de `vyracare-dotnet11-pilot-dev-deploy` exige `repo:vyracare/vyracare-api-tenancy:environment:dotnet11-dev-pilot`, audiência `sts.amazonaws.com` e ref `refs/heads/develop`. O GitHub environment `dotnet11-dev-pilot` aceita apenas `develop`.
- [x] A role de deploy tem ações de escrita para a função isolada e role IAM de execução do piloto, incluindo criar/excluir/atualizar Lambda e `iam:PutRolePolicy`/`iam:UpdateAssumeRolePolicy`, além de leituras. Embora os resources sejam limitados ao piloto, essa role não deve ser usada por um workflow anunciado como somente leitura.
- [x] A árvore atual de Tenancy não contém workflow de preflight OIDC em `develop`; `main` contém apenas validação .NET 11 sem deploy. Nenhuma assunção OIDC foi solicitada nesta etapa.
- [ ] Para testar OIDC sem publicar ou dar permissão de mutação ao smoke, criar por Terraform uma role preflight distinta, com trust limitada ao mesmo repo/environment/branch e somente `lambda:GetFunctionConfiguration`/`lambda:GetAlias` no recurso piloto. Adicionar um `workflow_dispatch` protegido para `develop` que assuma essa role e consulte estado/alias. Submeter ambos a revisão independente; depois executar e conferir que não houve alteração de função ou alias.

## Preflight OIDC read-only integrado e revalidação da infraestrutura — 23/12/2026

- [x] O workflow .github/workflows/dotnet11-oidc-preflight.yml foi integrado em Tenancy develop pelo PR [#56](https://github.com/vyracare/vyracare-api-tenancy/pull/56), merge commit 0fc126e7760fe453e6db65b6c1d2be6e5f68fb3a. O check de validação passou em [run #51364359842](https://github.com/vyracare/vyracare-api-tenancy/actions/runs/51364359842).
- [x] O workflow usa somente a role read-only proposta em Infra .NET #53, exige develop e environment dotnet11-dev-pilot, e lê configuração da função e versão do alias. Não publica Lambda e não altera alias.
- [x] O PR [Infra .NET #53](https://github.com/vyracare/vyracare-infra-pipes-dot-net/pull/53) adiciona a role preflight separada e mínimo-permissiva. A correção do teste de entradas ausentes passou no check completo [run #51365448601](https://github.com/vyracare/vyracare-infra-pipes-dot-net/actions/runs/51365448601), commit 63bd407787d746d9aa3d56f31c010df37b4b6e20.
- [ ] PR #53 continua aberto, bloqueado por REVIEW_REQUIRED. CI verde não autoriza merge nem cria a role na AWS. É necessária revisão independente; depois, integrar e aplicar pela esteira Terraform autorizada.
- [ ] O preflight OIDC real ainda não foi executado, porque a role proposta ainda não foi aplicada. Após isso, disparar manualmente o workflow em develop e registrar ARN assumida, runtime provided.al2023, estado Active, alias/versão e ausência de alterações.
- [ ] Permanecem os gates do piloto: origem/digest do artefato ligado a commit/run, teste HTTP autenticado, autorização e isolamento entre tenants, observabilidade, rollback real em Dev e promoção do mesmo artefato em HML e produção.
- [ ] As 18 funções de negócio das seis APIs continuam em dotnet10; o piloto permanece isolado em provided.al2023. Manter .NET 10 nas APIs de negócio até que o piloto customizado seja aprovado e os caminhos de build/release de cada API sejam compatíveis e testados.

## Checagem AWS do preflight — 23/12/2026

- [x] A identidade AWS read-only local foi confirmada como local_aws_user. A consulta IAM get-role para vyracare-dotnet11-pilot-dev-preflight retornou NoSuchEntity; a role proposta ainda não existe na conta.
- [x] Nenhum workflow OIDC foi disparado e nenhuma configuração AWS foi alterada. A role de deploy existente não foi usada para uma sondagem read-only.
- [ ] Aplicar a role somente após revisão independente e integração do PR Infra .NET #53. Depois executar o workflow manual de Tenancy #56 e registrar a identidade e estado reais da função/alias.
