# Revalidação de secrets Android e proteções de branch — 22/12/2026

## Secrets dos smokes Android

A API de GitHub confirmou somente os nomes dos secrets, sem ler seus valores:

| Environment | Secrets encontrados | Situação |
|---|---|---|
| `native-dev-webview` | `NATIVE_DEV_TEST_EMAIL`, `NATIVE_DEV_TEST_PASSWORD`, `NATIVE_DEV_TEST_JWT` | configurados por nome |
| `native-hml-webview` | `NATIVE_HML_TEST_EMAIL`, `NATIVE_HML_TEST_PASSWORD`, `NATIVE_HML_TEST_JWT` | configurados por nome |
| `native-production-webview` | `NATIVE_PRODUCTION_TEST_EMAIL`, `NATIVE_PRODUCTION_TEST_PASSWORD`, `NATIVE_PRODUCTION_TEST_JWT` | configurados por nome |

O preflight do workflow `.github/workflows/android-native-hml.yml` faz login na API Auth do environment com o par e-mail/senha, extrai uma sessão nova, valida a expiração e membership ativa e consulta `employees/manage?limit=1`. Quando e-mail e senha estão presentes, o JWT salvo é ignorado. O JWT é fallback apenas quando as credenciais de login não estão configuradas. Os valores não foram lidos nem alterados; os nomes presentes não comprovam que as credenciais ainda autenticam.

O run Android mais recente não conseguiu validar esses secrets: o runner GitHub Actions foi bloqueado antes dos steps por cobrança/billing (`#51067035852` e `#51067780391`). Após corrigir o billing, executar o diagnóstico para `dev`, depois `hml`, depois `production`, respeitando a sequência de promoção.

## Proteção de `main`

Read-back da Branch Protection API confirmou em 22/12/2026, para `main`:

- Um review aprovado obrigatório, com dismiss de reviews obsoletas, em `vyracare-app-shell`, `vyracare-app-dashboard-mfe`, `vyracare-app-user-mfe`, `vyracare-app-profile-mfe`, `vyracare-app-proceedings-mfe`, `vyracare-infra-pipes-angular` e `vyracare-infra-pipes-dot-net`.
- `enforce_admins=false`: admins podem fazer bypass. Isso não transforma autoria própria em review aprovado; GitHub não permite aprovar o próprio PR.
- `vyracare-app-finance-mfe` continua sem branch protection. A API retornou 403: o plano atual exige upgrade para GitHub Pro ou tornar o repositório público. Torná-lo público não é recomendado para o código privado do produto.
- A organização tem apenas `lenin123` como membro; assim, não existe segundo membro da organização para review independente. Para enforcement real, adicionar um revisor confiável à organização ou ajustar o plano do repositório privado. Até lá, o bypass de administrador permanece uma exceção operacional.

## Próximos passos

1. Resolver o bloqueio de billing de Actions na conta e organização.
2. Rodar smoke Android autenticado em Dev, HML e produção e corrigir eventual falha de credencial, membership ou app.
3. Adicionar reviewer independente à organização ou decidir mudança de plano para habilitar proteção no MFE privado; não presumir aprovação própria.
4. Atualizar o checklist principal somente com novos resultados executados e comprovados.