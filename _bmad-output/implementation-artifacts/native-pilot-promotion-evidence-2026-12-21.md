# Evidências de promoções Native Federation isoladas — 21/12/2026

Leitura dos workflows, source SHAs e resultados do GitHub Actions. Os quinze runs citados concluíram seus jobs de verificação, upload e promoção nos ambientes de piloto isolados. Não executei workflows nem chamadas AWS neste passe.

## Runs de promoção do piloto

| Ambiente | Dashboard | User | Profile | Proceedings | Finance |
| --- | --- | --- | --- | --- | --- |
| Dev | [#50695760627](https://github.com/vyracare/vyracare-app-dashboard-mfe/actions/runs/50695760627) | [#50695769170](https://github.com/vyracare/vyracare-app-user-mfe/actions/runs/50695769170) | [#50695770090](https://github.com/vyracare/vyracare-app-profile-mfe/actions/runs/50695770090) | [#50695861860](https://github.com/vyracare/vyracare-app-proceedings-mfe/actions/runs/50695861860) | [#50695869019](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/50695869019) |
| HML | [#50187715320](https://github.com/vyracare/vyracare-app-dashboard-mfe/actions/runs/50187715320) | [#50187715922](https://github.com/vyracare/vyracare-app-user-mfe/actions/runs/50187715922) | [#50187714063](https://github.com/vyracare/vyracare-app-profile-mfe/actions/runs/50187714063) | [#50187715931](https://github.com/vyracare/vyracare-app-proceedings-mfe/actions/runs/50187715931) | [#50187714176](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/50187714176) |
| Produção | [#50282962882](https://github.com/vyracare/vyracare-app-dashboard-mfe/actions/runs/50282962882) | [#50282964398](https://github.com/vyracare/vyracare-app-user-mfe/actions/runs/50282964398) | [#50282961545](https://github.com/vyracare/vyracare-app-profile-mfe/actions/runs/50282961545) | [#50282962997](https://github.com/vyracare/vyracare-app-proceedings-mfe/actions/runs/50282962997) | [#50282964414](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/50282964414) |

Cada run reportou sucesso. Os runs Dev apresentam os jobs de verificação do pacote, upload e promoção; os runs HML/produção apresentam verificação, upload e promoção. Isso comprova a esteira dos pacotes de piloto isolados, não o shell integrado nem o runtime usado pela aplicação servida aos usuários.

## Proveniência dos pacotes

### Dev

Quatro pacotes usaram o head atual do respectivo MFE na consulta de 21/12:

| MFE | SHA do pacote | Head atual consultado |
| --- | --- | --- |
| Dashboard | `8c156422d77f9db83ebf00aff1b8854f767b592a` | develop: `8c156422d77f9db83ebf00aff1b8854f767b592a` |
| User | `abb0fce539021a736d2a624925d53727e7752f51` | develop: `abb0fce539021a736d2a624925d53727e7752f51` |
| Profile | `e789e3286b3af198ee5ee82ec07c1065ca31ef4f` | develop: `e789e3286b3af198ee5ee82ec07c1065ca31ef4f` |
| Proceedings | `33cc00684ea43b035d7a00bfd59b5f550a708d7b` | develop: `33cc00684ea43b035d7a00bfd59b5f550a708d7b` |
| Finance | `6fa1dc6a3a5556d7465bc2916c0931221eed394f` | main: `87bacf390786a7fe4216bc59a7ca43a6cb84a495` |

O piloto Finance de Dev está em SHA anterior ao main atual. A execução mais nova do build coordenado de shell, [#50761178621](https://github.com/vyracare/vyracare-app-shell/actions/runs/50761178621), passou captura/build na branch experimental; upload de artefato e promoção dual estavam desabilitados. No PR #191, os mesmos jobs de captura/build foram pulados por condição de branch.

### HML e produção

As configurações dos workflows de piloto pinam estes SHAs de MFE:

| MFE | HML | Produção | Head atual consultado |
| --- | --- | --- | --- |
| Dashboard | `0be1cff5b93404a8f296fb64686ae421e8ce6113` | `0be1cff5b93404a8f296fb64686ae421e8ce6113` | develop: `8c156422d77f9db83ebf00aff1b8854f767b592a` |
| User | `99112c90a2d231d5a9b8a262c7df4485b0dca050` | `99112c90a2d231d5a9b8a262c7df4485b0dca050` | develop: `abb0fce539021a736d2a624925d53727e7752f51` |
| Profile | `29bcd7dd3d6c9d2e0104ae3d1818443f0d0090e0` | `29bcd7dd3d6c9d2e0104ae3d1818443f0d0090e0` | develop: `e789e3286b3af198ee5ee82ec07c1065ca31ef4f` |
| Proceedings | `a1b904ad33102ace4e6723bca7db29199830b583` | `6868867832d5c9f970fd9ca8880d94e212a4eee9` | develop: `33cc00684ea43b035d7a00bfd59b5f550a708d7b` |
| Finance | `f4e40cf06125332181aa2e6608e4cd2e93a89177` | `f4e40cf06125332181aa2e6608e4cd2e93a89177` | main: `87bacf390786a7fe4216bc59a7ca43a6cb84a495` |

Os pacotes HML e produção não estão alinhados aos heads consultados em 21/12. Isso não indica que o piloto tenha alterado a publicação padrão; são versões dos workflows e distribuições de piloto isolado.

## O que esta evidência fecha e o que falta

- **Concluído:** cinco workflows de pacote Native executaram verificação, upload e promoção do piloto em Dev, HML e produção.
- **Pendente:** rebuild a partir dos heads atuais e publicação ordenada dos novos pacotes.
- **Pendente:** integrar o shell Native com os cinco remotes correntes nos branches padrão; o main do shell ainda usa Webpack e os MFEs têm targets Native opcionais.
- **Pendente:** confirmar o shell/app efetivamente servido em cada ambiente, fazer smoke autenticado, validar origem web/mobile e rollback operacional.
- **Pendente:** executar Android autenticado em Dev e, depois de sucesso, HML. Os tokens existentes podem ter expirado; valores não foram lidos.

Os resultados de promoção de piloto não substituem testes autenticados, validação de runtime integrado nem evidência de rollback.
