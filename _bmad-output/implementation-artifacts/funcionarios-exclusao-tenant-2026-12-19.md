# Exclusão de funcionário com escopo por empresa — 19/12/2026

## Estado

A correção de segurança foi implementada em branches separadas e enviada para revisão:

- Auth: commit `613bf08`, [PR #119](https://github.com/vyracare/vyracare-api-authentication/pull/119).
- Tenancy: commit `4f1a783`, [PR #43](https://github.com/vyracare/vyracare-api-tenancy/pull/43).

Os builds e os jobs de testes dos dois PRs passaram em CI: [Auth](https://github.com/vyracare/vyracare-api-authentication/actions/runs/50557105724) e [Tenancy](https://github.com/vyracare/vyracare-api-tenancy/actions/runs/50557117263). A execução local dos testes Auth foi bloqueada pelo Windows App Control (`0x800711C7`); por isso, o resultado usado para validar os testes Auth é o job do GitHub Actions. Os 28 testes Tenancy também passaram localmente. As verificações agregadas dos PRs ainda precisam concluir e os PRs permanecem abertos.

## Comportamento implementado

1. O DELETE de funcionários exige a política `TenantAdministration` e o tenant presente no token.
2. Auth localiza o usuário por `id` e tenant, impede autoexclusão e protege o papel `Owner`.
3. Antes de excluir, Auth consulta Tenancy e confere tenant, `membershipId` e papel ativo. Uma conta ainda vinculada a outra empresa recebe conflito e permanece intacta.
4. Tenancy adiciona uma rota interna protegida pela chave de serviço. A remoção condicional compara `tenantId`, `userId`, `membershipId`, papel e estado ativo no próprio comando Mongo; o papel Owner nunca é removido por essa rota.
5. Auth confirma o estado após perda de resposta. A remoção só continua quando o vínculo realmente desapareceu e não surgiu outro vínculo ativo. Se a exclusão do usuário falhar, tenta restaurar o vínculo e a projeção de tenant com comparação condicional; falha de compensação retorna indisponibilidade para reconciliação.
6. A exclusão global de Auth também compara tenant, membership e papel, protegendo contra alteração concorrente do cadastro.

## Validação e limites restantes

- `dotnet build` de Auth e Tenancy: aprovado localmente, sem avisos ou erros.
- Auth: job de build e job de testes passaram no PR #119.
- Tenancy: job de build e job de testes passaram no PR #43; 28 testes passaram localmente.
- A verificação agregada `open-pr-develop` ainda estava pendente nesta atualização; o workflow extra de transações de convite do Tenancy também estava em andamento.
- Nenhum PR foi integrado e nenhuma versão foi promovida para dev, homologação ou produção nesta etapa.
- A operação recusa excluir uma conta com vínculo ativo em outra empresa. O fluxo para remover apenas um membership sem apagar a conta compartilhada ainda precisa de uma funcionalidade administrativa própria.
- A revisão de referências históricas entre Auth, atendimentos e financeiro e a validação funcional autenticada depois da promoção ainda estão pendentes.

