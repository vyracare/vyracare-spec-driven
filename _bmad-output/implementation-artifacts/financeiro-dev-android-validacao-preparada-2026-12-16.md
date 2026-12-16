# Evidência — preparação de validação financeira em Dev e Android — 16/12/2026

## Estado verificado

- Esta estação não tem `adb` nem `emulator` disponível, e os caminhos usuais do Android SDK não existem. O APK HML retido não pode ser instalado ou aberto aqui.
- O APK HML indicado pelo responsável do projeto foi confirmado no runtime local: versão 1.0.3, 5.360.089 bytes, SHA-256 `9b7d8a7112a2db79878f4183b53090e94b6374f3f411238d7d7620fc7f25c6d9`.
- Separadamente, o artefato do GitHub Actions `15678215626`, da [execução 47017281042](https://github.com/vyracare/vyracare-app-mobile/actions/runs/47017281042), branch `fix/validacao-play-sem-publicacao`, SHA `2c04965a77ca8c800ae730f479081cb6dff21167`, foi baixado em modo somente leitura e contém `app-debug.apk` (6.448.423 bytes). É um build de depuração e não comprova o pacote HML.
- A esteira manual [Build Android Internal Release](https://github.com/vyracare/vyracare-app-mobile/actions/workflows/android-internal-build.yml) aceita os canais `dev`, `hml` e `production`. Nenhum build, upload, publicação ou promoção foi acionado nesta validação.
- Os contratos foram conferidos no código: login Dev em `POST /api/auth/login`; API financeira Dev em `GET /api/finance/entries`, `GET /api/finance/invoices` e `GET /api/finance/dashboard/summary`. A policy `Finance.Read` considera `tenant_role`, `access_level` ou `job_role`; a API também exige `tenant_id`, `membership_id` e `tenant_role`.

## Ferramenta preparada

Foi adicionado `05-operations/scripts/smoke-financeiro-dev-readonly.ps1`. O script:

- fixa as URLs de Dev e não aceita substituição de ambiente;
- solicita de uma a três identidades de teste autorizadas em Dev, com senha digitada como `SecureString`;
- mantém tokens, claims e corpos de resposta somente em memória, sem imprimi-los ou gravá-los;
- faz apenas login e requisições `GET`; não inicializa dados nem cria, edita ou exclui registros;
- desativa redirecionamentos e usa timeout de 30 segundos, para que credenciais e token não sejam enviados a outro destino;
- verifica os status esperados pela policy e o formato das respostas JSON;
- se forem fornecidas duas identidades de empresas diferentes e ambas retornarem registros, compara os IDs em memória sem mostrá-los;
- indica resultado inconclusivo quando não há duas empresas distintas ou quando alguma resposta não contém registros.

Execute na raiz do repositório `vyracare-spec-driven` com Windows PowerShell 5.1 ou PowerShell 7+:

    & .\05-operations\scripts\smoke-financeiro-dev-readonly.ps1

Use somente identidades autorizadas para teste em Dev. Não habilite transcript ou gravação de sessão durante a execução.

## Limites pendentes

- O script foi preparado, mas não executado porque nenhuma credencial de teste foi informada interativamente. Nenhuma chamada autenticada à AWS foi feita nesta sessão.
- Comparar IDs é uma evidência limitada às respostas consultadas; não substitui testes com registros marcadores conhecidos nem auditoria de escopo por tenant no banco.
- As chamadas PowerShell não testam CORS no navegador, a origem real Web ou Android, live updates, renderização no Android WebView, falhas parciais, confirmação perdida ou fluxos de escrita.
- Nenhuma permissão CORS/IAM foi alterada e nenhum deploy ou promoção foi feito.
- Para concluir a validação no dispositivo, instalar o APK HML verificado em Android autorizado e validar login, carregamento do remote Finance e chamadas autenticadas a partir da origem real do app.
