# Verificação OIDC do shell e dos remotes — 21/12/2026

Esta atualização complementa o checklist integrado no PR #252. Não houve publicação nem alteração em IAM nesta validação.

## Workflow de shell e IAM

- A `main` de `vyracare-infra-pipes-angular` contém `native-shell-dispatch.yml` e o reusable `native-shell-release.yml`. O dispatcher executa a partir da `main`, usa os GitHub Environments `native-shell-dev`, `native-shell-hml` e `native-shell-production` e chama roles dedicadas.
- A leitura somente de trusts AWS mostrou que as três roles dedicadas confiam no workflow reusable pinado do repositório de infraestrutura e no environment correspondente. Isso é diferente do fluxo legado `PR TO MAIN` do shell, que chamou `ci-angular.yml@main`/`cd-angular.yml@main` sem esse environment e falhou em `AssumeRoleWithWebIdentity` no [run #50776208967](https://github.com/vyracare/vyracare-app-shell/actions/runs/50776208967). Nenhuma trust policy foi ampliada.
- `native-shell-dispatch` executou operações `verify` (somente leitura) com sucesso em Dev ([#50784946841](https://github.com/vyracare/vyracare-infra-pipes-angular/actions/runs/50784946841)), HML ([#50784952219](https://github.com/vyracare/vyracare-infra-pipes-angular/actions/runs/50784952219)) e produção ([#50784957676](https://github.com/vyracare/vyracare-infra-pipes-angular/actions/runs/50784957676)). As hashes dos índices verificadas foram, respectivamente, `66bb6cb4213b53c40e229f74f250c49b38b21d69f8582adf6cff7f13c07f8459`, `08259e199beddf68d5498cd96d3c54860e0d563e096e87a13b5c5d44618c0c3e` e `4860c6eaf32e2edc934226f6650514b857f7c0a32e3aaafcf96a5d0e7e8a8f55`.
- O primeiro verify Dev [#50784469395](https://github.com/vyracare/vyracare-infra-pipes-angular/actions/runs/50784469395) usou um índice histórico e terminou com diferença de hash; a etapa de credenciais AWS passou. O verify subsequente com o hash lido do objeto S3 passou. Portanto esse resultado anterior não demonstra falha OIDC.
- Os verifies confirmam o conteúdo do índice ativo e a role do dispatcher. Não publicam conteúdo, não validam a aplicação completa e não corrigem a esteira legado.

## Estado público dos cinco remotes

- O [audit #50785916616](https://github.com/vyracare/vyracare-infra-pipes-angular/actions/runs/50785916616) passou os testes do auditor e reportou `15/15 remotes passed`: cinco pointers/entries por ambiente em Dev, HML e produção, todos HTTP 200 e com cache/CORS válidos.
- Esse audit valida disponibilidade, path e headers; não prova que os quinze pointers correspondem aos heads atuais das cinco aplicações.
- O build agregado [#50779018676](https://github.com/vyracare/vyracare-app-shell/actions/runs/50779018676) capturou os heads e fez checkout dos commits exatos antes de construir os cinco bundles, validar hashes/proveniência e passar smoke Chromium. Seu artifact [#17428671863](https://github.com/vyracare/vyracare-app-shell/actions/runs/50779018676/artifacts/17428671863) permanece um artifact de CI, sem upload AWS.
- Os artifacts versionados de shell do [run #507225](https://github.com/vyracare/vyracare-app-shell/actions/runs/50722514477) foram gerados no SHA `1cb6dadc2d852f847b8d997e4b7c3a6e6292ef30`; o build agregado mais recente é do shell SHA `a5bedf768ad206038c392475356648f9215b5512`. Nenhum desses builds mais recentes foi promovido pelo dispatcher neste passe.

## Próximos gates

- [ ] Gerar artifacts versionados atuais de shell e dos cinco remotes em formato aceito pelos workflows de publicação, e publicar em Dev com checksums/proveniência.
- [ ] Fazer smoke integrado autenticado na URL Dev, incluindo funcionários, isolamento de tenant e Android; validar cache e rollback.
- [ ] Promover a mesma revisão a HML e depois produção e repetir os smokes.
- [ ] Trazer os workflows piloto de publicação dos remotes para um caminho revisado em branch padrão; hoje os arquivos de publisher encontrados estão em branches experimentais e usam inputs/artifacts pinados antigos.
- [ ] Decidir se o fluxo legado `PR TO MAIN` será reconciliado; não abrir a trust para curingas. O dispatcher nativo acima já tem uma rota OIDC verificável para o shell.

## Correção de horário documental

O título/horário “11:50 BRT” no registro anterior foi colocado incorretamente; o PR #252 foi integrado em 21/12 às 10:42 UTC (07:42 BRT). Esta atualização não usa horários locais inventados.
