# Build dos cinco bundles Native correntes — 20/12/2026

## Correção de fonte

O workflow anterior buscava a branch `develop` para os cinco microfrontends. O MFE Financeiro não possui essa branch; sua fonte de desenvolvimento é `main`. O PR [#185](https://github.com/vyracare/vyracare-app-shell/pull/185) alterou a captura para usar `develop` nos MFEs Dashboard, User, Profile e Proceedings, e `main` no Financeiro. O workflow consulta cada ref duas vezes e falha se alguma mudar entre as leituras. Os jobs compilam a partir do SHA capturado, não de um nome de branch móvel.

O PR foi integrado na branch piloto `experiment/native-five-remote-ci` com merge commit `c6e8c406d8f555025db9d3d1de069d571bb9787e`. Testes locais: 23 testes Node passaram; verificações de sintaxe e `git diff --check` passaram.

## Run de build

O [run #50687505976](https://github.com/vyracare/vyracare-app-shell/actions/runs/50687505976) terminou com sucesso. O workflow:

- capturou os cinco source refs com sucesso;
- fez checkout dos cinco SHAs imutáveis;
- instalou e construiu os cinco bundles Native;
- confirmou proveniência e hashes SHA-256 de todos os arquivos;
- abriu a composição dos cinco remotes em Chromium isolado e passou;
- reteve o artefato sem fazer deploy.

O artefato imutável é `native-five-current-sources-50687505976`, ID `17391176121`, digest `sha256:176030488f02ebed6f7b1bc74203a0542cf6fcd23d1e6718b160d325b604a638`. Tem 8.330.613 bytes e validade de 30 dias na data da consulta.

## SHAs de fonte capturados

| MFE | Ref | SHA capturado |
| --- | --- | --- |
| Dashboard | `develop` | `8c156422d77f9db83ebf00aff1b8854f767b592a` |
| User | `develop` | `abb0fce539021a736d2a624925d53727e7752f51` |
| Profile | `develop` | `e789e3286b3af198ee5ee82ec07c1065ca31ef4f` |
| Proceedings | `develop` | `33cc00684ea43b035d7a00bfd59b5f550a708d7b` |
| Finance | `main` | `6fa1dc6a3a5556d7465bc2916c0931221eed394f` |

Os cinco `native/remoteEntry.json` no artefato declaram `@angular/core` `22.3.4`, compatível com o singleton estrito do shell. Nenhuma escrita no S3, atualização de pointer, invalidação CloudFront ou promoção de ambiente aconteceu nesse run.

## Próximas ações pendentes

- Atualizar quatro esteiras existentes (User, Profile, Proceedings e Finance) que ainda apontam ao artefato antigo #50129855648, incluindo ID, run, digest e source SHA.
- Criar a esteira de publicação Native Dev do Dashboard, que não existe no branch `experiment/native-federation-dashboard`; o alvo isolado de Dev tem configuração documentada em [native-alvo-isolado-dev-2026-12-16.md](native-alvo-isolado-dev-2026-12-16.md).
- Publicar os cinco remotes e validar pointers/entries em Dev antes de executar novo smoke Android autenticado.
- O environment `native-hml-webview` existe em `vyracare-app-mobile`, mas não lista `NATIVE_HML_TEST_JWT`. Esse secret precisa ser cadastrado manualmente para o smoke autenticado HML.
