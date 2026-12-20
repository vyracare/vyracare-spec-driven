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

## Pré-checagem e bloqueios da publicação Dev

O [PR #40 da esteira de infraestrutura](https://github.com/vyracare/vyracare-infra-pipes-angular/pull/40) foi integrado em 20/12/2026 no commit `e2c0f37336f3be4a42a87c7eadd183cf2b79c24f`. A pré-checagem agora aceita somente a cache policy aprovada para objetos imutáveis em `/releases/dev/*`, junto da função `vyracare-native-versioned-cache-v1` em `viewer-response`; pointers e demais caminhos continuam sem cache. Os 31 testes focados passaram.

A mesma verificação somente de leitura passou contra as cinco distribuições AWS do piloto Dev: Dashboard `d2pa8v44197z59`, User `d2710smrq75ddz`, Profile `d1lpmzrhig7ps0`, Proceedings `ditp5s2gar1bq` e Finance `d1kcvdw68tlji9`. A configuração de lifecycle dos cinco buckets também foi lida e aprovada. Nenhum pointer S3, objeto de release ou configuração CloudFront foi alterado.

A publicação segue bloqueada. Os quatro workflows existentes ainda referenciam o reusable workflow `3cd27dc...`, pins de artefato anteriores e `expected: create`, embora os cinco pointers `dev/current.json` já existam. O workflow de publicação do Dashboard ainda não existe na branch piloto. Além disso, o bundle do run `50687505976` contém apenas os arquivos Native, enquanto o verificador de publicação corrente exige o pacote duplo legado+Native. Antes de publicar, as esteiras precisam selecionar um pacote duplo com proveniência dos SHAs atuais, usar precondição ETag de update e atualizar a trust OIDC com o SHA exato do reusable workflow.

Foi observado drift Terraform no CloudFront: a regra `/releases/dev/*` e a função de cache estão ativas nas cinco distribuições, mas não constam no `main.tf` que produz o plano completo. O plano completo removeria essa configuração; ele não foi aplicado. Registrar/importar a regra e a função no código Terraform é necessário antes de qualquer aplicação ampla.

## Preparar o secret JWT do smoke Android HML

O valor deve ser obtido pelo usuário em uma sessão autenticada e colado diretamente no GitHub; nunca o envie por chat. Abra `https://github.com/vyracare/vyracare-app-mobile/settings/environments`, entre no environment `native-hml-webview`, selecione **Add environment secret**, use o nome exato `NATIVE_HML_TEST_JWT` e cole o token JWT válido da sessão HML. Para obter um token novo, faça login em `https://d2ukbrzje889m2.cloudfront.net`, abra DevTools → Console e execute `copy(localStorage.getItem('jwtToken'))`; o conteúdo é copiado para a área de transferência, sem ser impresso no console. Se o resultado for `null`, autentique novamente antes de salvar. Depois de clicar **Add secret**, basta informar que o secret foi adicionado para executar o smoke. O token pode expirar, então gere-o próximo da execução.
