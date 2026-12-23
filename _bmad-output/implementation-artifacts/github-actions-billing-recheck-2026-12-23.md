# Rechecagem do bloqueio de GitHub Actions — 2026-12-23

## Resultado

Apesar do orçamento Actions da organização estar configurado em US$ 10 e mostrar US$ 0 usados na captura fornecida, três execuções foram bloqueadas antes do primeiro step com a anotação: “The job was not started because recent account payments have failed or your spending limit needs to be increased.”

- API Tenancy [run #51247409004, tentativa 3](https://github.com/vyracare/vyracare-api-tenancy/actions/runs/51247409004/attempts/3): job `validate`, sem steps executados.
- API Tenancy, validação manual sem deploy [run #51262910265](https://github.com/vyracare/vyracare-api-tenancy/actions/runs/51262910265): job `validate`, sem steps executados.
- Mobile [run #51238787538, tentativa 5](https://github.com/vyracare/vyracare-app-mobile/actions/runs/51238787538/attempts/5): jobs Android, iOS e contrato falharam antes de iniciar.
- Smoke autenticado Dev [run #51260768995](https://github.com/vyracare/vyracare-app-mobile/actions/runs/51260768995): job `smoke-dev` falhou antes de executar qualquer step; nenhum endpoint foi chamado e nenhum secret foi consumido pelo job.

O run manual do shell [#51259077369](https://github.com/vyracare/vyracare-app-shell/actions/runs/51259077369) foi executado com sucesso no mesmo período. Portanto, os dados observados não sustentam uma indisponibilidade geral de Actions; ainda há um bloqueio que afeta alguns repos/execuções e cuja causa de billing precisa ser verificada pela conta e pela organização.

O `PUBLISH` do Tenancy em `main` usa o reusable workflow genérico que fixa SDK `10.0.404`, enquanto o merge do PR #55 selecionou SDK `11.0.101` e `net11.0`. Além da falha de billing que impediu o job de iniciar, o pipeline genérico precisa ser substituído/adequado a um caminho .NET 11 antes de se tentar publicar Tenancy na AWS.

## Secrets de smoke

Foram confirmados apenas os nomes dos secrets nos environments `native-dev-webview`, `native-hml-webview` e `native-production-webview` do repositório `vyracare-app-mobile`. Cada environment tem `NATIVE_<AMBIENTE>_TEST_EMAIL`, `NATIVE_<AMBIENTE>_TEST_PASSWORD` e `NATIVE_<AMBIENTE>_TEST_JWT`. Os valores não foram consultados nem registrados. Nenhuma credencial de produção foi copiada para Dev ou HML.

## Passos de desbloqueio

1. Na conta GitHub pessoal, abrir **Settings → Billing & licensing → Payment information** e conferir se há aviso de ação necessária; em **Payment history**, localizar pagamentos ou autorizações recusadas. Acesse a [página de cobrança pessoal](https://github.com/settings/billing).
2. Em `vyracare`, abrir **Organization Settings → Billing & licensing → Payment information** e **Payment history**. A pessoa precisa ser owner ou billing manager para ver e alterar essas telas.
3. Resolver uma transação recusada ou atualizar o método de pagamento apenas nas telas oficiais do GitHub. Não enviar número de cartão ou comprovantes sensíveis por chat.
4. Em **Budgets and alerts**, conferir budgets de Actions no nível pessoal, organização, repositório ou usuário e verificar se algum budget com “Stop usage when budget limit is reached” está esgotado. A tela enviada mostrava US$ 0/10 no budget de Actions da organização, mas isso não descarta um bloqueio em outra conta ou budget aplicável.
5. Se pagamento estiver válido e budgets aplicáveis tiverem capacidade, abrir chamado no [GitHub Support](https://support.github.com/) com os IDs dos runs e as anotações acima. Os documentos do GitHub explicam a [billing de Actions](https://docs.github.com/en/billing/concepts/product-billing/github-actions), a [gestão de pagamentos e histórico](https://docs.github.com/en/billing/how-tos/set-up-payment/manage-payment-info) e a [recuperação de conta bloqueada](https://docs.github.com/en/billing/how-tos/troubleshooting/locked-account). Pagamentos podem levar até 24 horas para processar.
6. Depois de liberado, repetir primeiro o CI do PR Tenancy e Mobile, depois o smoke autenticado Dev. HML/Prod só depois das verificações anteriores; não reutilizar um JWT de produção em outros ambientes.

Até o desbloqueio, não há evidência de smoke autenticado Dev/HML/Prod nem conclusão do CI necessário para integrar o piloto Tenancy. O run do Finance em `main` não foi reexecutado nesta checagem para evitar disparar uma esteira que poderia publicar em produção fora da sequência.
