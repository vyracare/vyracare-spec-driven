# Bloqueio de revisão independente do template Angular — 21/12/2026

O PR [#26](https://github.com/vyracare/templates-angular/pull/26) altera somente `package.json` e `package-lock.json`. Os checks `ci-angular` e `open-pr-develop` passaram no run [50720702815](https://github.com/vyracare/templates-angular/actions/runs/50720702815), mas o GitHub mantém `reviewDecision=REVIEW_REQUIRED` e `mergeStateStatus=BLOCKED`.

A proteção de `develop` em `vyracare/templates-angular` exige uma aprovação (`required_approving_review_count=1`). O autor do PR é `lenin123`; essa conta não pode aprovar o próprio PR. A consulta read-only à organização retornou apenas `lenin123` como membro. A API de rulesets da organização respondeu HTTP 403 com a indicação de que esse recurso requer GitHub Team; nenhuma regra foi modificada.

## Ação necessária

1. Adicionar outro colaborador de confiança com permissão **Write** ao repositório `templates-angular` (ou como membro da organização com acesso equivalente).
2. Essa pessoa revisa e aprova o PR #26; depois, fazer merge conforme os checks.
3. Para restaurar as oito regras temporárias após o fechamento, identificar primeiro os oito alvos originais nos repositórios/branches. As consultas disponíveis nesta rodada não recuperaram essa lista; não presumir nomes nem alterar proteções no escuro.

Não há mudança de ambiente, branch protection ou ruleset nesta evidência.

## Rechecagem de colaboradores com escrita — 21/12/2026

A listagem atual da organização retornou 21 repositórios e somente `lenin123` como membro. Para cada um dos 21 repositórios, consultei `GET /repos/vyracare/{repo}/collaborators` e filtrei colaboradores com `permissions.push=true`; todos os resultados continham apenas `lenin123`. Portanto, a conta revisora independente ainda não existe entre os acessos de escrita observados. Nenhum convite ou permissão foi alterado.

O PR #26 continua dependendo de uma segunda identidade com Write. A consulta de rulesets organizacionais continua inacessível no plano atual; os oito alvos temporários ainda não foram identificados. Não se deve inferir esses alvos a partir das proteções legadas visíveis.
