# Native Dev: fluxos guardados de rollback

Data da inspeção: 2026-12-23. Escopo: os cinco microfrontends Native em Dev. Nenhum fluxo de rollback foi executado; nenhum ponteiro remoto foi alterado.

## Implementação proposta

Cada repositório tem um workflow manual `rollback-native-dev.yml`. Ele só pode ser iniciado a partir de `main`, compartilha a chave de concorrência do publisher correspondente e chama o workflow OIDC reutilizável `pilot-release-promote.yml` pinado no commit `5e19c0bd18aa11962b035a6d1c3fedd9dd89d8b0`, com `expected: current`.

Antes da promoção, um preflight com permissão somente de leitura valida pela API do GitHub:

- confirmação exata `ROLLBACK DEV` e run ID anterior ao run de rollback;
- repositório, workflow `.github/workflows/publish-native-dev.yml`, branch `main`, evento de publicação, conclusão `success` e SHA informado;
- lista completa de artefatos do run, contendo exatamente um `angular-dist` não expirado, não vazio e associado ao mesmo run.

A etapa de promoção reutiliza a validação de artefato e o compare-and-swap por ETag do workflow OIDC. A interface é apenas para Dev; estes PRs não liberam HML nem produção.

## PRs

| MFE | PR | Commit do fluxo |
| --- | --- | --- |
| Dashboard | [#102](https://github.com/vyracare/vyracare-app-dashboard-mfe/pull/102) | `47bc179` |
| User | [#82](https://github.com/vyracare/vyracare-app-user-mfe/pull/82) | `9991911` |
| Profile | [#75](https://github.com/vyracare/vyracare-app-profile-mfe/pull/75) | `4e0cb08` |
| Procedimentos | [#65](https://github.com/vyracare/vyracare-app-proceedings-mfe/pull/65) | `12e5b64` |
| Financeiro | [#135](https://github.com/vyracare/vyracare-app-finance-mfe/pull/135) | `4b2c226` |

Na consulta, os cinco PRs estavam abertos. Os PRs 102, 82, 75 e 65 informavam `REVIEW_REQUIRED`; o PR 135 estava `CLEAN`, mas ainda sem checks reportados. Os workflows de rollback não rodam em PR, pois são `workflow_dispatch`; a integração não foi validada em Actions. Outros workflows da organização seguem sujeitos ao bloqueio de billing descrito em [rechecagem de billing](./github-actions-billing-recheck-2026-12-23.md).

Às 09:04 UTC foi executado o smoke autenticado somente leitura de Dev [#51293513406](https://github.com/vyracare/vyracare-app-mobile/actions/runs/51293513406). O GitHub não alocou runner (`runner_id: 0`, zero steps) e anotou: pagamentos recentes da conta falharam ou o spending limit precisa aumentar. O orçamento de Actions de US$ 10 exibido na organização não removeu esse bloqueio. Nenhuma credencial foi avaliada e nenhuma chamada da aplicação ocorreu.

## Artefatos Dev observados

Os runs abaixo eram execuções bem-sucedidas do publisher Native em `main`; cada um tinha um artefato `angular-dist` íntegro e não expirado na leitura. O prazo de retenção indicado é o devolvido pela API em 2026-12-23 e pode expirar. O workflow aceita runs válidos mais recentes, então não depende destes candidatos.

| MFE | Run | Commit publicado | Tamanho (bytes) | Expiração do artefato |
| --- | ---: | --- | ---: | --- |
| Dashboard | `51005964232` | `9a5d7e675f2de134c16012885a649c18cf96d8dd` | 1,491,577 | 2026-12-29 08:01:59 UTC |
| User | `51119797204` | `8340536d4c6a1ca73a0327b18eebb3594749bc21` | 1,458,750 | 2026-12-29 17:14:05 UTC |
| Profile | `51005975086` | `c38829998eaad3f28dc448c192f8a239cf6b3b77` | 1,433,586 | 2026-12-29 08:02:11 UTC |
| Procedimentos | `51005980596` | `e0f1267dcfe6c61a77d55e7daa8de24845e39d41` | 1,427,813 | 2026-12-29 08:02:16 UTC |
| Financeiro | `51005986125` | `4bedcf22df3d4aad88e1ede74ee6e65f4a618ad7` | 1,459,498 | 2026-12-29 08:02:40 UTC |

## Validação e pendências

- `node --test scripts/native-rollback-target.test.mjs`: 7/7 em cada um dos cinco MFEs.
- `git diff --check`: passou nos cinco worktrees.
- YAML dos cinco workflows foi analisado localmente; o contrato também foi verificado contra os grupos de concorrência, buckets Dev, roles, distribuições e pin do reusable workflow.
- Metadados de run e artefatos consultados somente por leitura na API GitHub.
- O teste acima confirmou que Actions ainda falha antes do runner mesmo após a alteração de orçamento vista na interface; validar a seção de billing/pagamento da conta pagadora continua pendente.
- Nenhum PR foi aprovado ou integrado nesta etapa, e nenhum rollback foi disparado. A execução real exige CI disponível, revisão independente quando requerida e uma janela controlada em Dev.
- Ainda faltam retenção lifecycle dos objetos, validação de recuperação/rollback da política, smoke autenticado após o rollback e configuração de rollback equivalente para HML e produção.
