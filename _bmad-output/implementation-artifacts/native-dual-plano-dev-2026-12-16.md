# Ensaio de entrega Webpack e Native Federation em Dev

Na execução [#49825644621](https://github.com/vyracare/vyracare-app-shell/actions/runs/49825644621), o [workflow experimental do PR #155](https://github.com/vyracare/vyracare-app-shell/pull/155) fixou as cinco revisões de `develop` e compilou cada remoto nos dois formatos. O plano usou as ferramentas compartilhadas da infraestrutura Angular no commit `36ca435c5902534a0da6aa5128bb3f0a67be5d54`. Em cada pacote, a validação confirmou os endpoints de Dev nos dois formatos e as referências internas do manifesto Native.

| Remoto | Objetos no plano de publicação |
| --- | ---: |
| Dashboard | 65 |
| Pacientes | 65 |
| Perfil | 64 |
| Procedimentos | 65 |
| Financeiro | 63 |

O plano de cada remoto inclui o manifesto de proveniência. O smoke Chromium carregou os cinco remotes Native a partir desses mesmos pacotes, incluindo acesso direto, recarga e cenários de permissão financeira com identidades e APIs simuladas. A execução valida o conteúdo Webpack estruturalmente. O [smoke posterior #49832179815](https://github.com/vyracare/vyracare-app-shell/actions/runs/49832179815) validou os cinco remotes em Webpack e Native no Chromium. [Evidência](financeiro-dev-webpack-native-validacao-2026-12-16.md).

O [artefato #17014480585](https://github.com/vyracare/vyracare-app-shell/actions/runs/49825644621/artifacts/17014480585) está retido até 15/01/2027 e inclui os pacotes, planos e manifesto das fontes. SHA-256 do ZIP `aa2bf3b9222cf5cd8c4674797412cd695075322f14a6268ee756c2debc581cd1`. A conferência após o download validou o digest do ZIP, os hashes de 317 arquivos e a correspondência dos 322 objetos dos planos, incluindo os cinco manifestos de proveniência.

Os planos apontam para `native-dev.example.invalid` e usam `releases/dev/<commit>/<digest>/`. A disponibilidade dos objetos no S3 e no CloudFront, a política de cache e retenção operacional, a reversão do ponteiro e a sessão real ainda exigem um piloto isolado. Esta execução ocorreu no GitHub Actions.
