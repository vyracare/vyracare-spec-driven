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
