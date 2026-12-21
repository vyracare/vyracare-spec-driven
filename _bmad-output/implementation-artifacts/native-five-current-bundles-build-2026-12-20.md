# Native Federation — publicação piloto dos cinco remotes (20/12/2026)

## Bundle validado

O [run #50692536632](https://github.com/vyracare/vyracare-app-shell/actions/runs/50692536632) concluiu o build dos cinco bundles a partir dos SHAs capturados. Artefato `dual-five-current-sources-50692536632`, ID `17392059690`, digest `sha256:62744213cba5e65e3ea9042aec79b4720374664e6a38702a01c68c6078e457d4`, 18.260.941 bytes. O artefato foi baixado e validado com o preparador de release atual; os cinco pacotes passaram, com 63–65 arquivos por remoto.

| MFE | Ref | SHA fonte | Pacote validado |
| --- | --- | --- | ---: |
| Dashboard | `develop` | `8c156422d77f9db83ebf00aff1b8854f767b592a` | 65 arquivos |
| User | `develop` | `abb0fce539021a736d2a624925d53727e7752f51` | 65 arquivos |
| Profile | `develop` | `e789e3286b3af198ee5ee82ec07c1065ca31ef4f` | 64 arquivos |
| Proceedings | `develop` | `33cc00684ea43b035d7a00bfd59b5f550a708d7b` | 65 arquivos |
| Finance | `main` | `6fa1dc6a3a5556d7465bc2916c0931221eed394f` | 63 arquivos |

A fonte do Finance é `main`; os outros quatro remotes usam `develop`. Nenhuma credencial ou token é gravado no artefato.

## Infraestrutura e cabeçalhos

- [PR #40](https://github.com/vyracare/vyracare-infra-pipes-angular/pull/40) restringiu o cache CloudFront ao caminho versionado `/releases/dev/*` e à função `vyracare-native-versioned-cache-v1`.
- [PR #41](https://github.com/vyracare/vyracare-infra-pipes-angular/pull/41) passou a ler o ETag atual do ponteiro e usar gravação condicional.
- [PR #42](https://github.com/vyracare/vyracare-infra-pipes-angular/pull/42) corrigiu a verificação: o S3 guarda o pacote com `no-cache`, mas o CloudFront serve caminhos content-addressed como `public, max-age=86400, immutable`. Exigir `no-cache` na resposta de borda rejeitava a política correta. Os testes de infraestrutura passaram (54 testes).
- [PR #43](https://github.com/vyracare/vyracare-infra-pipes-angular/pull/43) alinhou as trust policies ao SHA imutável `5e19c0bd18aa11962b035a6d1c3fedd9dd89d8b0` usado pelos workflows. [PR #44](https://github.com/vyracare/vyracare-infra-pipes-angular/pull/44) corrigiu o `sub` OIDC imutável do Finance (owner ID `232079025`, repo ID `1455344612`), preservando branch, environment, audience e SHA exatos.

Os dez papéis OIDC do piloto (uploader e promoter dos cinco remotes) foram atualizados e verificados. Os claims exatos de repositório, branch, environment e audience permanecem restritos.

## Publicação Native em Dev

Os PRs dos workflows dos cinco remotes foram integrados apenas nas branches isoladas do piloto: [Dashboard #76](https://github.com/vyracare/vyracare-app-dashboard-mfe/pull/76), [User #67](https://github.com/vyracare/vyracare-app-user-mfe/pull/67), [Profile #60](https://github.com/vyracare/vyracare-app-profile-mfe/pull/60), [Proceedings #55](https://github.com/vyracare/vyracare-app-proceedings-mfe/pull/55) e [Finance #107](https://github.com/vyracare/vyracare-app-finance-mfe/pull/107). Os workflows fixam o reusable workflow no SHA acima.

| Remoto | Run | Estado |
| --- | --- | --- |
| Dashboard | [#50695760627, tentativa 2](https://github.com/vyracare/vyracare-app-dashboard-mfe/actions/runs/50695760627) | Publicado; upload e promoção passaram |
| User | [#50695769170, tentativa 2](https://github.com/vyracare/vyracare-app-user-mfe/actions/runs/50695769170) | Publicado; upload e promoção passaram |
| Profile | [#50695770090, tentativa 2](https://github.com/vyracare/vyracare-app-profile-mfe/actions/runs/50695770090) | Publicado; upload e promoção passaram |
| Proceedings | [#50695861860, tentativa 2](https://github.com/vyracare/vyracare-app-proceedings-mfe/actions/runs/50695861860) | Publicado; upload e promoção passaram |
| Finance | [#50695869019, tentativa 5](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/50695869019) | Publicado; upload e promoção passaram após alinhar o `sub` OIDC imutável |

Os cinco ponteiros promovidos em Dev apontam para os SHAs de fonte acima. Em 20/12, os cinco ponteiros responderam HTTP 200 e os cinco `native/remoteEntry.json` responderam HTTP 200 com `Cache-Control: public, max-age=86400, immutable`. O pointer do Finance aponta para SHA `6fa1dc6a3a5556d7465bc2916c0931221eed394f` e release `22dedfcb213da8030b3b14a5471cc1231ca7fd930413777fcb88ede0e9bb4980`.

## Próximas etapas e bloqueios

1. Finance em Dev concluído; pointer e remote entry foram lidos e validados.
2. Smoke autenticado Android Dev continua pendente. A run `#50698416138` compilou o APK e validou o formato do secret, mas o emulador não encontrou `input[type=password]` na tela inicial e falhou aguardando `the authenticated app entry point`; a anterior `#50683973350` falhou no mesmo seletor. Investigar o estado da WebView/rota inicial antes de repetir.
3. Cadastrar `NATIVE_HML_TEST_JWT` no environment `native-hml-webview` de `vyracare-app-mobile` e executar o smoke Android HML. Gere o token perto da execução; ele expira.
4. Depois dos smokes, promover os cinco remotes em ordem `dev → homologação → produção` e validar cada ponteiro e shell.
5. Reconciliar o drift Terraform das cache policies/função CloudFront antes de qualquer plano completo. Não aplicar um plano que remova a configuração ativa.

## Passo a passo para secrets do smoke Android

O workflow gera um JWT temporário por execução quando recebe credenciais de uma conta de teste. Use contas não produtivas, ativas e com empresa/perfil configurados no ambiente correspondente. Não use credenciais de produção nem envie valores pelo chat.

1. Abra [Settings → Environments do app mobile](https://github.com/vyracare/vyracare-app-mobile/settings/environments).
2. Abra `native-dev-webview`; em **Environment secrets**, clique **Add environment secret**.
3. Adicione `NATIVE_DEV_TEST_EMAIL` com o e-mail da conta de teste de Dev e depois `NATIVE_DEV_TEST_PASSWORD` com a senha dessa conta. Salve cada secret.
4. Volte à lista de environments, abra `native-hml-webview` e adicione `NATIVE_HML_TEST_EMAIL` e `NATIVE_HML_TEST_PASSWORD` com a conta de teste de HML.
5. Não remova os JWT secrets existentes; eles ficam como fallback. O workflow prioriza o login com e-mail/senha e valida a sessão sem imprimir o token.
6. Abra **Actions** → **Native Federation Android WebView diagnostic** → **Run workflow**. Selecione `dev` primeiro e mantenha os inputs de artefato padrão para o artefato Dev atual. Aguarde a run terminar.
7. Se Dev passar incluindo o emulador Android, rode novamente escolhendo `hml` e os inputs do artefato HML correspondente. Não promova a próxima etapa se Dev falhar.
8. Avise apenas que os secrets foram cadastrados; não compartilhe os valores.
## Compatibilidade .NET com AWS Lambda

A documentação atual da AWS lista `dotnet10` como runtime .NET gerenciado suportado e condiciona a introdução de novos runtimes gerenciados à fase LTS. O runtime gerenciado seguinte listado é `.NET 12`, com janela alvo dezembro de 2027; .NET 11 não aparece como runtime gerenciado. A conta foi consultada em `us-east-1`: 18 funções .NET, todas `dotnet10`. Portanto, para Lambda o piloto deve validar .NET 10, e não configurar `dotnet11` como runtime gerenciado. Fontes: [runtime list](https://docs.aws.amazon.com/lambda/latest/dg/lambda-runtimes.html) e [anúncio de suporte .NET 10](https://aws.amazon.com/about-aws/whats-new/2026/01/aws-lambda-dot-net-10/).
