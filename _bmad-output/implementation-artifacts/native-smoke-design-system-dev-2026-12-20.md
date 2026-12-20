# Design System Dev e smoke atual dos bundles Native e Webpack

**Data:** 20/12/2026

## Correção do Design System

O PR [#8](https://github.com/vyracare/vyracare-design-system/pull/8) tornou as entradas do `VcAvatarComponent` opcionais e nulas seguras. A validação do Design System e a publicação de estágio passaram no [workflow 50602272729](https://github.com/vyracare/vyracare-design-system/actions/runs/50602272729): Jest, build da biblioteca, Storybook e Playground; publicação imutável de `@vyracare/design-system@2.2.0-dev.7.1`; distribuição Dev e invalidação/verificação HTTP 200.

- [Storybook Dev](https://d2pws2zjq41jau.cloudfront.net/dev/index.html)
- [Playground Dev](https://dvgk2zjit84dn.cloudfront.net/dev/index.html)

## Alinhamento e smoke integrado

O primeiro Native smoke apresentou `NG0203` porque a branch experimental do shell usava Angular `22.3.0`, enquanto os cinco remotos atuais anunciavam `22.3.4`. O [PR #168](https://github.com/vyracare/vyracare-app-shell/pull/168) alinhou o shell experimental com as dependências atuais de `develop`.

Depois do alinhamento, os três workflows abaixo passaram pelo teste Chromium Native dos cinco bundles. Cada execução também compilou os formatos Native e Webpack e verificou proveniência/hashes. O workflow [50606199005](https://github.com/vyracare/vyracare-app-shell/actions/runs/50606199005) e os workflows [50607417855](https://github.com/vyracare/vyracare-app-shell/actions/runs/50607417855) e [50608283204](https://github.com/vyracare/vyracare-app-shell/actions/runs/50608283204) falharam somente no fallback Webpack.

A causa foi no harness isolado: os primeiros URLs `localhost` não correspondiam ao bind `127.0.0.1`; mudar para `127.0.0.1` ainda fez o Chromium tentar conexão direta, pois o harness usa as origens CloudFront de `environments.dev.ts` para interceptar e redirecionar os remotos aos bundles locais. O [PR #170](https://github.com/vyracare/vyracare-app-shell/pull/170) integrou um environment de smoke sem Native pointers; o [PR #172](https://github.com/vyracare/vyracare-app-shell/pull/172) alinhou as URLs de loopback, mas isso não resolveu a interceptação. O [PR #174](https://github.com/vyracare/vyracare-app-shell/pull/174) configura o teste para pedir as origens remotas Dev que o Playwright intercepta e serve a partir dos bundles locais. O PR passou os checks e foi integrado. O workflow [#50609280832](https://github.com/vyracare/vyracare-app-shell/actions/runs/50609280832) passou ambos os smokes Chromium, Native e Webpack, compilou os pacotes e verificou proveniência/hashes; o artefato `dual-five-current-develop-50609280832` (ID `17359009481`, 18.260.934 bytes) foi armazenado.

## Estado e limites

- Design System Dev `2.2.0-dev.7.1`: publicado e verificado em HTTP 200.
- Native Federation: os cinco remotos carregaram no Chromium em três execuções após alinhar Angular `22.3.4`.
- Native Federation e Webpack: os cinco remotos passaram no smoke sintético de navegador no workflow #50609280832.
- Os workflows de smoke não fazem publicação de ambiente. HML e produção não foram promovidos por estas execuções; promoção depende da validação completa em Dev e das gates autenticadas descritas no checklist.
## Android WebView nos ambientes publicados

Os workflows de Android [Dev #50176879533](https://github.com/vyracare/vyracare-app-mobile/actions/runs/50176879533), [HML #50202383904](https://github.com/vyracare/vyracare-app-mobile/actions/runs/50202383904) e [produção #50283155253](https://github.com/vyracare/vyracare-app-mobile/actions/runs/50283155253) abriram os cinco MFEs reais com APK de diagnóstico no emulador Android API 35. Cada script exigiu uma sessão JWT efêmera, observou o manifesto CloudFront e respostas HTTP 200 de chamadas autenticadas de leitura nas APIs. O ensaio aceitou apenas `GET`/`OPTIONS`; não exercitou escrita nem isolamento cruzado entre empresas. Esta evidência cobre leitura autenticada por ambiente, não libera o feature flag financeiro de escrita nem substitui testes atuais de tenant, versões e rollback.
## Promoção do Design System para HML

Depois de Dev validar Native e Webpack, a branch `release/v2.2.0-hml.2` foi publicada no canal HML. O workflow [#50610751651](https://github.com/vyracare/vyracare-design-system/actions/runs/50610751651) concluiu validação, publicação imutável `@vyracare/design-system@2.2.0-hml.8.1`, deploy dos prefixos HML e HTTP 200 em [Storybook](https://d2pws2zjq41jau.cloudfront.net/hml/index.html) e [Playground](https://dvgk2zjit84dn.cloudfront.net/hml/index.html).

Esta promoção atualiza o pacote e as páginas do Design System em HML. Os cinco MFEs e o shell do ambiente ainda precisam ser reconstruídos/publicados contra a versão HML para a equalização ponta a ponta; produção não foi tocada.
