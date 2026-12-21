# Bloqueio OIDC da promoção HML do shell — 21/12/2026

## Escopo

Registrar o estado exato da integração Native opcional no shell e da tentativa de promoção para homologação. As consultas foram somente leitura; nenhuma política AWS, secret, bucket, distribuição ou alias foi alterado.

## Integração do shell

Os PRs #176, #179, #181, #183 e #189 integraram o target Native opcional à branch `develop`. O head consultado é `028f1438`. A branch mantém o target Webpack padrão, e os workflows experimentais de build Native não fazem deploy. O PR #190 integrou `develop` à branch `release/v2026.12.21.30` no merge `4741abc81f0a6b332df8a9146ccbe29f1a51ee85`.

## Resultado da promoção

A execução [#50776208967](https://github.com/vyracare/vyracare-app-shell/actions/runs/50776208967) rodou em `release/v2026.12.21.30`. O job `Run CI for release / build` falhou no passo `Configure AWS credentials (OIDC Role)`, com `Not authorized to perform sts:AssumeRoleWithWebIdentity`. O job de CI/teste e `Publish release to HML` foram pulados. Portanto, essa execução não publicou código nem alterou HML; o merge da branch de release não é evidência de deploy.

## Claims esperadas

Metadados consultados na API GitHub para `vyracare-app-shell` retornaram `use_default=true`, `use_immutable_subject=false` e prefixo padrão `repo:vyracare/vyracare-app-shell`. O endpoint da organização informou que não há template customizado. O job `deploy` em `vyracare-infra-pipes-angular/.github/workflows/cd-angular.yml` pede `id-token: write` e não declara GitHub Environment. Assim, para a execução observada, o subject esperado é:

```text
repo:vyracare/vyracare-app-shell:ref:refs/heads/release/v2026.12.21.30
```

A audiência configurada pela action AWS é `sts.amazonaws.com`. Esse formato é calculado a partir das configurações e do contexto da execução; o JWT não foi exposto nem armazenado. A mensagem de erro não identifica qual condição da trust policy divergiu. A role e a sua trust policy efetiva não puderam ser lidas pela identidade disponível, portanto não é possível afirmar qual alteração específica está faltando.

## Próximas ações seguras

1. Um administrador AWS deve localizar a role referenciada pelo secret `AWS_ROLE_ARN` no repositório `vyracare-app-shell`, conferir issuer `token.actions.githubusercontent.com`, audiência STS e comparar a condição `sub` com o valor acima. Deve manter a confiança limitada a branches de release autorizadas e ao repositório shell; não usar um subject genérico para a organização ou `repo:*`.
2. Se a política aprovada precisar mudar, registrar e revisar a diferença no processo de infraestrutura vigente. Não substituir OIDC por access keys nem ampliar privilégios para fazer a execução passar.
3. Reexecutar a promoção em HML e só marcar sucesso após a action completar CI, deploy e smoke pós-publicação. Depois validar o shell servido e Native Federation com autenticação e tenant antes de promover a mesma revisão a produção.
4. Para smoke Android autenticado, cadastrar credenciais sintéticas atuais diretamente em GitHub Environments do repositório `vyracare-app-mobile`: `NATIVE_DEV_TEST_JWT` em `native-dev-webview`; depois de Dev passar, `NATIVE_HML_TEST_JWT` em `native-hml-webview`. Os workflows também aceitam email/senha sintéticos por environment (`NATIVE_DEV_TEST_EMAIL` / `NATIVE_DEV_TEST_PASSWORD` e `NATIVE_HML_TEST_EMAIL` / `NATIVE_HML_TEST_PASSWORD`). Segredos não devem ir para o chat, issues ou arquivos versionados.

## Limites da evidência

- O erro OIDC bloqueou o job antes de dependências, build e publicação.
- A inclusão do carregador Native em `develop` não muda o builder padrão nem o runtime em HML/produção.
- O artifact Native #50773427902 foi construído e validado localmente em Chromium pelo workflow, mas não foi implantado.
- Não foi executado smoke Android autenticado porque não houve confirmação de atualização de credenciais sintéticas válidas.
