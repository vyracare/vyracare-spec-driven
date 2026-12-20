# Exclusão de funcionário com escopo por empresa — atualização 20/12/2026

## Estado

A correção de autorização e remoção por empresa foi integrada e publicada em desenvolvimento:

- Auth: [PR #119](https://github.com/vyracare/vyracare-api-authentication/pull/119), merge `0a78d74450287ccc65aaf850f8754afe8cc48142`.
- Tenancy: [PR #43](https://github.com/vyracare/vyracare-api-tenancy/pull/43), merge `441e70aed779cab4c07cda5b848df3455eb8bbab`.
- O workflow Auth [#50557974056](https://github.com/vyracare/vyracare-api-authentication/actions/runs/50557974056) concluiu build, Terraform Apply, atualização do alias e export da URL. Após a correção de infraestrutura, a versão publicada de Auth é `29`, em `https://axswteu0u1.execute-api.us-east-1.amazonaws.com`.
- O workflow Tenancy [#50557668955](https://github.com/vyracare/vyracare-api-tenancy/actions/runs/50557668955) concluiu o deploy de Dev; o alias `live` passou para a versão `10`, em `https://4zy9cew6lf.execute-api.us-east-1.amazonaws.com`.

## Comportamento implementado

1. O DELETE de funcionários exige a política `TenantAdministration` e o tenant presente no token.
2. Auth localiza o usuário por `id` e tenant, impede autoexclusão e protege o papel `Owner`.
3. Antes de excluir, Auth consulta Tenancy e confere tenant, `membershipId` e papel ativo. Uma conta ainda vinculada a outra empresa recebe conflito e permanece intacta.
4. Tenancy oferece uma rota interna protegida pela chave de serviço. A remoção condicional compara `tenantId`, `userId`, `membershipId`, papel e estado ativo no próprio comando Mongo; o papel Owner não pode ser removido por essa rota.
5. Auth confirma o estado após perda de resposta. A remoção só continua quando o vínculo realmente desapareceu e não surgiu outro vínculo ativo. Se a exclusão do usuário falhar, tenta restaurar o vínculo e a projeção de tenant com comparação condicional; falha de compensação retorna indisponibilidade para reconciliação.
6. A exclusão global de Auth também compara tenant, membership e papel, protegendo contra alteração concorrente do cadastro.

## Validação atual

- Os jobs de build e teste dos PRs Auth #119 e Tenancy #43 passaram em CI. O `dotnet build` de ambos passou localmente; 28 testes Tenancy passaram localmente. A tentativa local de teste Auth foi bloqueada pelo Windows App Control (`0x800711C7`), então a evidência de teste Auth é o CI.
- No Auth Dev, `/health` e `/swagger/v1/swagger.json` responderam HTTP 200. O documento OpenAPI contém `DELETE /api/auth/employees/{id}`.
- A rota `GET /api/auth/employees/{id}` sem token respondeu HTTP 401.
- A leitura inicial das rotas do API Gateway Dev encontrou GET e PUT nesse recurso, mas não DELETE. A lacuna foi corrigida no [PR de infraestrutura #36](https://github.com/vyracare/vyracare-infra-pipes-dot-net/pull/36), integrado pelo merge `3197212055f30a7c7b663e320759d3478ade8f89`. O PR declara a rota DELETE para os três ambientes e inclui importação condicional. `terraform validate` e `git diff --check` passaram localmente; o workflow Auth reexecutado aplicou o Terraform em Dev.
- Após o deploy, o API Gateway Dev lista `DELETE /api/auth/employees/{id}`. `/health` e `/swagger/v1/swagger.json` respondem 200 e DELETE sem token responde 401.
- Smoke funcional sintético em Dev: cadastro de Owner/empresa 201; autoexclusão do Owner recusada com 400; cadastro do funcionário 201; exclusão 204; leitura posterior 404. Fixture conhecida: Owner `vyracare-qa-delete-d4808c7d1dee42558b464eac0f5d7bec@example.com`, tenant `6b27245d3012de3e5eefa799`, funcionário removido `6b27245e0d6b1877a3783a3f`. Senhas e tokens não foram registrados.
- Uma tentativa anterior de smoke criou outra empresa sintética `6b2723de3012de3e5eefa796`. O script confirmou o cadastro do Owner e a resposta de sucesso ao criar funcionário, mas encerrou ao interpretar a resposta `Location` antes de confirmar a exclusão. O ID/e-mail não foram capturados; é necessário localizar e reconciliar essa fixture no inventário de Dev.
- Atualização posterior em 20/12: Auth PRs [#120](https://github.com/vyracare/vyracare-api-authentication/pull/120) e [#121](https://github.com/vyracare/vyracare-api-authentication/pull/121), e Tenancy PRs [#45](https://github.com/vyracare/vyracare-api-tenancy/pull/45) e [#46](https://github.com/vyracare/vyracare-api-tenancy/pull/46), foram integrados e implantados em HML e produção. Auth `live` ficou em HML `20` e produção `21`; Tenancy em HML `14` e produção `6`. Smokes autenticados HML e limites da validação estão em [funcionarios-exclusao-hml-2026-12-20.md](funcionarios-exclusao-hml-2026-12-20.md). Em produção, foram conferidos health, Swagger, rota DELETE e 401 sem token; não foi executada escrita autenticada.

## Limites e próximos passos

- A operação básica autenticada e a proteção de autoexclusão estão confirmadas em Dev. Ainda falta testar conta compartilhada com outro tenant, referências históricas relacionadas e recuperação após resposta perdida.
- A fixture de Dev `6b2723de3012de3e5eefa796` precisa ser localizada e reconciliada; a tentativa foi encerrada antes de confirmar a exclusão do funcionário sintético.
- A exclusão de uma conta que ainda tem membership ativo em outra empresa retorna conflito e preserva a conta. O fluxo administrativo para remover somente um membership sem apagar a conta global ainda não existe.
- A auditoria de referências históricas entre Auth, atendimentos e financeiro, incluindo comportamento de rollback, ainda está pendente.
- Só depois de passar a operação autenticada em Dev devem ser promovidas e repetidas as validações em homologação e produção.
