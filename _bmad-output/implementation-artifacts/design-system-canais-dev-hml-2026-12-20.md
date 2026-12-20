# Publicação controlada do Design System em Dev e HML

**Data:** 20/12/2026

**Escopo:** disponibilizar publicações imutáveis do pacote e dos sites do Design System para Dev e HML, sem acionar produção.

## Implementação

- O [PR #6](https://github.com/vyracare/vyracare-design-system/pull/6) adicionou validação e publicação por canal. A branch `develop` publica com a tag CodeArtifact `dev` e sincroniza apenas os prefixos `/dev/`. Branches `release/**` publicam com a tag `hml` e sincronizam apenas `/hml/`.
- Cada execução gera uma versão de pré-lançamento imutável com número da execução e tentativa. O resolvedor do workflow de produção considera somente versões estáveis `x.y.z`.
- O workflow de estágio verifica credenciais e destinos já existentes; não executa Terraform. Após copiar os artefatos, aguarda a invalidação CloudFront e exige HTTP 200 para as páginas Storybook e Playground.
- O [PR #7](https://github.com/vyracare/vyracare-design-system/pull/7) acrescentou a verificação HTTP após a invalidação.

## Evidências

- Validação de PR: actionlint, scripts de versão, Jest, build da biblioteca, Storybook e Playground passaram nos [checks do PR #6](https://github.com/vyracare/vyracare-design-system/pull/6) e do [PR #7](https://github.com/vyracare/vyracare-design-system/pull/7).
- Dev: o [workflow 50600115795](https://github.com/vyracare/vyracare-design-system/actions/runs/50600115795) publicou `2.2.0-dev.4.1` com tag `dev`; as duas páginas retornaram HTTP 200 após a invalidação.
  - [Storybook Dev](https://d2pws2zjq41jau.cloudfront.net/dev/index.html)
  - [Playground Dev](https://dvgk2zjit84dn.cloudfront.net/dev/index.html)
- HML: o [workflow 50600498831](https://github.com/vyracare/vyracare-design-system/actions/runs/50600498831), disparado pela branch `release/v2.2.0-hml.1`, publicou `2.2.0-hml.5.1` com tag `hml`; as duas páginas retornaram HTTP 200 após a invalidação.
  - [Storybook HML](https://d2pws2zjq41jau.cloudfront.net/hml/index.html)
  - [Playground HML](https://dvgk2zjit84dn.cloudfront.net/hml/index.html)

## Limites e próximas etapas

Essas execuções comprovam o pipeline e a disponibilidade dos sites e pacotes de estágio. Não comprovam que todos os microfrontends consumam as versões pré-lançamento do Design System nem o funcionamento autenticado da composição Native Federation. O PR #5, que atualiza a toolchain Angular/Node, continua aberto para `main`. Não houve publicação de produção nem rollback do Design System; a promoção deve esperar a integração e validação funcional de HML das aplicações.
