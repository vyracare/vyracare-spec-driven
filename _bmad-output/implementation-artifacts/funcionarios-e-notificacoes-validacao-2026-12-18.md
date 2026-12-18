# Validação de funcionários e notificações nos ambientes

## Cadastro e edição de funcionários

No portal publicado de Dev e HML, a conta Owner sintética cadastrou um funcionário inativo com perfil Suporte / Leitura. O formulário recebeu HTTP 201. A edição pelo modal de confirmação recebeu HTTP 200. A leitura posterior confirmou o nome atualizado, a mesma identidade e o status inativo. Em produção, a listagem autenticada respondeu HTTP 200 durante o [teste Native](native-edge-csp-2026-12-18.md).

Em Dev, um segundo usuário sintético com perfil Suporte / Leitura autenticou com HTTP 200 e recebeu HTTP 403 ao consultar o gerenciamento de funcionários e o Financeiro. O teste confirmou a associação à mesma empresa sintética. O usuário foi inativado pela edição administrativa e uma consulta posterior confirmou o status.

A tentativa de inativação rápida devolveu HTTP 404. A consulta aos três API Gateways encontrou as rotas de listagem, cadastro, leitura e edição. As rotas específicas de alteração rápida de status e exclusão ainda estão ausentes. A análise do código encontrou que o handler de status usava a busca e a alteração globais.

A correção prepara a troca rápida para a política TenantAdministration, usa a empresa do JWT e condiciona a gravação ao cargo observado no vínculo. O proprietário conserva seu acesso. A fixação do escopo e a recusa durante mudanças concorrentes foram verificadas por testes. Os 45 testes de Auth passaram localmente com SDK 10.0.301. O pipeline testou e compilou a revisão de backend. O módulo Terraform da rota passou em `validate`. [PR de Auth integrado a develop](https://github.com/vyracare/vyracare-api-authentication/pull/116), [CI de Auth](https://github.com/vyracare/vyracare-api-authentication/actions/runs/50352089675), [PR de infraestrutura](https://github.com/vyracare/vyracare-infra-pipes-dot-net/pull/35).

A sequência de publicação exige confirmar o backend com escopo da empresa no alias ativo de cada ambiente antes de expor sua rota de status. A exclusão definitiva exige uma validação própria de escopo e de vínculos entre empresas.

## Notificações

As consultas de notificações pendentes de Atendimentos e Financeiro responderam HTTP 200 em Dev, HML e produção. Para as contas sintéticas sem notificações, o sino apareceu sem contador e a lista exibiu “Tudo em dia”.

Em Dev, um recebimento sintético com vencimento no dia seguinte gerou uma notificação. O sino e a lista exibiram um item. Ao abrir a notificação, a API respondeu HTTP 204, o contador desapareceu e a consulta seguinte confirmou a leitura. O recebimento foi cancelado após a verificação.

## Dados sintéticos preservados

| Ambiente | Marcador | Estado |
| --- | --- | --- |
| Dev | `smoke-employee-dev-2a39b2109b08` | Cadastro editado e inativo |
| Dev | `smoke-permission-dev-c740fa3dc565` | Perfil restrito, inativo após o ensaio |
| Dev | `smoke-finance-notification-4dc5a7537a4f` | Recebimento cancelado |
| HML | `smoke-employee-hml-b1597994918f` | Cadastro editado e inativo |

