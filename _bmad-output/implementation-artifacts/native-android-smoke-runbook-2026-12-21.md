# Runbook: smoke autenticado Native Federation no Android WebView

Atualizado em 2026-12-21. Este fluxo cria um APK diagnóstico descartável, instala-o em emulador Android do GitHub Actions e valida as cinco rotas Native Federation com sessão autenticada. As chamadas esperadas são somente leitura (GET/OPTIONS); este smoke não habilita feature flags nem testa escrita financeira.

## 1. Preparar a conta de teste

Use contas separadas para Dev e HML, cada uma com:

- empresa e membership ativas no ambiente correspondente;
- perfil que possa consultar a lista de funcionários (a validação executa `GET /api/auth/employees/manage?limit=1`);
- credenciais de teste que não sejam usadas em produção.

## 2. Cadastrar Environment secrets

Abra [Settings → Environments](https://github.com/vyracare/vyracare-app-mobile/settings/environments) no repositório `vyracare-app-mobile`.

Não coloque esses valores em Repository secrets, variáveis públicas, issue, pull request, log ou chat. O workflow usa o environment correspondente ao alvo e o preflight mascara o JWT recém-emitido antes de o disponibilizar ao passo do emulator.

### Opção recomendada: login automático a cada execução

No environment `native-dev-webview`, crie os Environment secrets:

- `NATIVE_DEV_TEST_EMAIL`
- `NATIVE_DEV_TEST_PASSWORD`

No environment `native-hml-webview`, crie:

- `NATIVE_HML_TEST_EMAIL`
- `NATIVE_HML_TEST_PASSWORD`

O preflight faz login na API do ambiente, obtém um JWT novo e valida membership e acesso. Configure os dois secrets do par; um par incompleto falha o preflight.

### Alternativa: JWT já emitido

É possível configurar somente:

- `NATIVE_DEV_TEST_JWT` em `native-dev-webview`; e
- `NATIVE_HML_TEST_JWT` em `native-hml-webview`.

O JWT tem de ser compacto, assinado pela API do ambiente correto, conter `tenant_id`, `membership_id` e `tenant_role`, estar ativo e expirar mais de 30 segundos depois do início do preflight. O endpoint de funcionários precisa retornar HTTP 200. Como o JWT expira, esta alternativa serve apenas para execução imediata; para execuções repetidas, use o par de login automático.

Quando email e senha estão configurados, o preflight faz novo login e usa o token novo, mesmo se houver também um secret JWT. Evite configurar ambos sem necessidade.

## 3. Executar o workflow

No GitHub, abra **Actions → Native Federation Android WebView diagnostic → Run workflow** e escolha a branch `main`. Selecione `dev` ou `hml`. Informe o artefato imutável correspondente ao ambiente; os valores observados em 2026-12-21 são:

| Alvo | Build run | Artifact ID | Artifact name | SHA-256 do ZIP |
|---|---:|---:|---|---|
| Dev | `50858181115` | `17462296960` | `native-dev-versioned-web-18f0edd57cf5c25cf4ce873e7ccead78666c504e` | `2362ec10818addd1df249e27c53e19d1f5941195776795b6b89586db773dccd2` |
| HML | `50858180770` | `17461568170` | `native-hml-versioned-web-18f0edd57cf5c25cf4ce873e7ccead78666c504e` | `9f352c52582167062dbb43365d6019895ebcf1dced22c817e5bee76d3ce05c34` |

Os artefatos têm retenção limitada. Antes de executar depois da data desta auditoria, confira se o run concluiu com sucesso, se o artefato não expirou e se o nome, o ID e o digest do ZIP continuam correspondendo ao mesmo SHA de origem. Não reutilize um artefato de ambiente diferente.

## 4. Avaliar a evidência

O workflow deve concluir o preflight e demonstrar, para Dashboard, Pacientes, Funcionários, Procedimentos e Financeiro:

- carregamento do manifest Native do CDN esperado;
- GET autenticado à API esperada com HTTP 200;
- página e título correspondentes à rota;
- ausência de erro relevante do runtime Angular/WebView.

O resultado autentica a navegação e leituras do ambiente testado. Ele não comprova criação/edição de dados, recuperação de escrita ambígua, rollback financeiro, isolamento com dados reais de outros tenants, nem a publicação oficial na Play Store.
