# Shell Native versionado e Android em desenvolvimento

## WebView Android

A [execução Android](https://github.com/vyracare/vyracare-app-mobile/actions/runs/50176879533) compôs um APK debug com o artefato do shell Dev do commit `725d1f0`. O job verificou os metadados da execução e o SHA-256 do ZIP original antes de compor. O emulador Android API 35 abriu o aplicativo em `https://localhost`. O teste usou uma sessão Owner sintética de Dev e confirmou Dashboard, Pacientes, Funcionários, Procedimentos e Financeiro. Para cada tela, exigiu o manifesto no CloudFront real, a resposta autenticada da API e o conteúdo renderizado na WebView.

A sessão temporária foi removida do environment `native-dev-webview` depois do teste. O APK era de diagnóstico e o URL de Live Updates apontava para um domínio de teste sem distribuição. Instalação pela Play Store e OTA exigem validações separadas. [Workflow e teste](https://github.com/vyracare/vyracare-app-mobile/commit/e3384025f409546d0fb832a8628c18ae1d998fe3).

## Entrega versionada do shell web

O CD legado rejeita tanto o builder Native Federation quanto a entrada `main-*.js` do Angular atual. O fluxo existente troca a origem e expira diretórios antigos. O pacote web experimental mantém o índice da SPA separado dos arquivos. Scripts, CSS, favicon e o manifesto local usam `/shell-releases/dev/<commit>/<digest>/`. O manifesto local é resolvido ao lado do módulo JavaScript de entrada. [Commit](https://github.com/vyracare/vyracare-app-shell/commit/5b0b9ec426cf3982f03d6d9ba682751a246a37a4), [build](https://github.com/vyracare/vyracare-app-shell/actions/runs/50177260079).

O artefato web `17172134575` tem SHA-256 `462632c79c98f65fde51ee0a54183195c8a5f10d9d57deef696e94d6f2ef748b`. Em Chromium, um servidor de teste entregou exatamente o índice e os arquivos do pacote. O shell usou o mesmo prefixo do build para todos os seus arquivos e buscou os cinco manifestos e as APIs reais em desenvolvimento. O ensaio de Android usou a compilação anterior feita em `725d1f0`.

Os 39 objetos do pacote compilado em `5b0b9ec` foram gravados condicionalmente no bucket `vyracare-app-shell-dev`, com SHA-256 e cache imutável para seus endereços versionados. Uma regra exclusiva para `/shell-releases/dev/*` na distribuição Dev `E1LO39H4YR2SCZ` aponta para a raiz do mesmo bucket privado e reaproveita a identidade de acesso existente. A origem padrão do shell continuou no caminho `/20261215110605`. A alteração de configuração usou o ETag da distribuição.

## Pendências operacionais

Ainda é necessário promover o índice do shell público por uma esteira que preserve e teste a reversão, validar compatibilidade com clientes antigos e OTA, e repetir a integração nos ambientes seguintes. HML e produção não receberam este build. [Checklist](checklist-fechamento-migracao.md).
