# Shell Native versionado e Android em desenvolvimento

## WebView Android

A [execução Android](https://github.com/vyracare/vyracare-app-mobile/actions/runs/50176879533) compôs um APK debug com o artefato do shell Dev do commit `725d1f0`. O job verificou os metadados da execução e o SHA-256 do ZIP original antes de compor. O emulador Android API 35 abriu o aplicativo em `https://localhost`. O teste usou uma sessão Owner sintética de Dev e confirmou Dashboard, Pacientes, Funcionários, Procedimentos e Financeiro. Para cada tela, exigiu o manifesto no CloudFront real, a resposta autenticada da API e o conteúdo renderizado na WebView.

A sessão temporária foi removida do environment `native-dev-webview` depois do teste. O APK era de diagnóstico e o URL de Live Updates apontava para um domínio de teste sem distribuição. Instalação pela Play Store e OTA exigem validações separadas. [Workflow e teste](https://github.com/vyracare/vyracare-app-mobile/commit/e3384025f409546d0fb832a8628c18ae1d998fe3).

## Entrega versionada do shell web

O CD legado rejeita tanto o builder Native Federation quanto a entrada `main-*.js` do Angular atual. O fluxo existente troca a origem e expira diretórios antigos. O pacote web experimental mantém o índice da SPA separado dos arquivos. Scripts, CSS, favicon e o manifesto local usam `/shell-releases/dev/<commit>/<digest>/`. O manifesto local é resolvido ao lado do módulo JavaScript de entrada. [Commit](https://github.com/vyracare/vyracare-app-shell/commit/5b0b9ec426cf3982f03d6d9ba682751a246a37a4), [build](https://github.com/vyracare/vyracare-app-shell/actions/runs/50177260079).

O artefato web `17172134575` tem SHA-256 `462632c79c98f65fde51ee0a54183195c8a5f10d9d57deef696e94d6f2ef748b`. Em Chromium, um servidor de teste entregou exatamente o índice e os arquivos do pacote. O shell usou o mesmo prefixo do build para todos os seus arquivos e buscou os cinco manifestos e as APIs reais em desenvolvimento. O ensaio de Android usou a compilação anterior feita em `725d1f0`.

Os 39 objetos do pacote compilado em `5b0b9ec` foram gravados condicionalmente no bucket `vyracare-app-shell-dev`, com SHA-256 e cache imutável para seus endereços versionados. Uma regra exclusiva para `/shell-releases/dev/*` na distribuição Dev `E1LO39H4YR2SCZ` aponta para a raiz do mesmo bucket privado e reaproveita a identidade de acesso existente. O caminho da origem padrão do shell permaneceu em `/20261215110605`. A alteração de configuração usou o ETag da distribuição.

## Promoção e reversão em Dev

O Chromium conferiu o SHA-256 dos 39 objetos pela URL pública do CloudFront e abriu os cinco módulos da prévia com APIs reais. O teste selecionou a rota na inicialização e recebeu o índice, os arquivos e os manifestos pela rede. Depois foi promovido o índice público de Dev, com SHA-256 `846105cfd01b67884389e92eb1e22189b6087afe5b17663e488297e42ba3cd82`. A promoção atualizou somente o objeto do índice vigente com `If-Match`. O shell público carregou as cinco rotas diretamente em `dnhcnj7sdnfel.cloudfront.net`, com autenticação sintética e APIs reais. O JavaScript e o CSS do shell Webpack anterior ainda responderam HTTP 200 com os tipos corretos.

Foi restaurado o índice anterior pela cópia privada de rollback, conferida pelo SHA-256 `3daf174fc801c84233314dc5b54194699eb70c87e53e60c20361d9a84500168d`. O CloudFront voltou a servir o índice Webpack, e o manifesto do shell Native continuou acessível. O índice Native foi promovido novamente. As invalidações foram `I37RIJDJ5JQT78WJORXGJQZOWR` (promoção), `I5HO9RDAZ3QN9GUGVYSAXXTC0Q` (reversão) e `ICXO3JTKGVSOUX8VRWANL44EVF` (restauração do Native). Na reativação, passaram novamente as cinco rotas autenticadas e a conferência dos 39 objetos Native. Em outra sessão do Chromium, o índice Webpack salvo carregou as cinco entradas antigas diretamente dos CloudFronts de Dev e obteve respostas autenticadas das APIs enquanto o índice público já estava em Native. Nesse ensaio só o HTML antigo foi servido localmente.

## Pendências operacionais

O corte do índice foi operado diretamente com ETag e registro das invalidações. Ainda é necessário integrar essa operação à esteira do shell, confirmar retenção e comportamento de sessões antigas por toda a janela de compatibilidade, e testar o APK distribuído e a OTA. Em seguida, repetir a entrega e a validação em HML e produção. Os outros dois ambientes e o app da loja não receberam este build. [Checklist](checklist-fechamento-migracao.md).
