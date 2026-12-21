# Login seguro para smoke Android Native — 2026-12-21

## Implementacao integrada

O app-mobile PR [#21](https://github.com/vyracare/vyracare-app-mobile/pull/21), merge `8ac8b25031f7f56c564075e683008ae06d41d008`, atualizou o workflow `Native Federation Android WebView diagnostic`. Quando email e senha de teste estao configurados, o preflight chama `POST /api/auth/login` no ambiente alvo, encontra o JWT na resposta e verifica expiracao e claims de tenant/membership. O token e mascarado e passado ao emulador somente pelo `GITHUB_ENV` do runner; email, senha e JWT nao sao impressos. Os secrets JWT antigos permanecem fallback.

O preflight inicial usava `GET /api/auth/me`, que responde 403 quando o usuario ainda nao tem foto de perfil. A [PR #22](https://github.com/vyracare/vyracare-app-mobile/pull/22), integrada pelo merge `5c385f469328988a544e8c6233d823256df9b0d6`, troca a verificacao para `GET /api/auth/employees/manage?limit=1`, que comprova o acesso administrativo exercitado pelo smoke sem depender da foto. Os checks Android, iOS e contract passaram. O usuario da conta de teste precisa ter membership ativa e perfil `Administrador` no ambiente alvo.

## Configuracao unica necessaria

Em `vyracare-app-mobile` → **Settings** → **Secrets and variables** → **Actions** → **Environments**, abrir cada environment e selecionar **Add environment secret**:

| Environment | Secret | Conteudo |
| --- | --- | --- |
| `native-dev-webview` | `NATIVE_DEV_TEST_EMAIL` | Email de uma conta de teste Dev |
| `native-dev-webview` | `NATIVE_DEV_TEST_PASSWORD` | Senha da conta de teste Dev |
| `native-hml-webview` | `NATIVE_HML_TEST_EMAIL` | Email de uma conta de teste HML |
| `native-hml-webview` | `NATIVE_HML_TEST_PASSWORD` | Senha da conta de teste HML |

Use contas nao produtivas, com empresa/membership ativa e perfil `Administrador`, para as rotas exercitadas no smoke. Nao envie credenciais ou JWT no chat, em PR ou em logs. Os valores nao foram acessados nesta implementacao. Na verificacao de metadados em 21/12/2026, cada environment tinha apenas o secret JWT antigo; os dois secrets de login ainda faltavam em ambos.

## Execucao e limite atual

Depois de a PR #22 ser integrada e os secrets estarem configurados, abrir **Actions** → **Native Federation Android WebView diagnostic** → **Run workflow** na branch `main`, selecionar `dev` e executar. Apos sucesso em Dev, executar novamente escolhendo `hml`. A promocao federada para HML e producao continua bloqueada ate o smoke autenticado Dev passar.

Nos PRs #21 e #22, os checks Android, iOS e contract passaram. Localmente, Node 24.15.0 passou 18/18 testes, validacao de configuracao e preparacao do bundle. A configuracao dos secrets e o smoke autenticado real ainda estao pendentes.

O lockfile recebeu atualizacoes nao-forcadas de auditoria. Restam `glob` e `minimatch` com severidade moderada e `tar` com severidade alta em dependencias de desenvolvimento; `npm audit --omit=dev` reporta zero vulnerabilidades. Nenhuma atualizacao major forcada foi feita.
