# Revalidação do fechamento — 21/12/2026

Este registro complementa os checklists anteriores. Em caso de divergência, os dados de execução citados aqui são mais recentes. Nenhum secret foi lido, nenhuma função Lambda ou regra IAM foi alterada, e nenhum dado de produção foi migrado nesta revalidação.

## Concluído e comprovado

- [x] Os PRs de documentação [#257](https://github.com/vyracare/vyracare-spec-driven/pull/257) e infra .NET [#44](https://github.com/vyracare/vyracare-infra-pipes-dot-net/pull/44) foram integrados. O merge de #257 está registrado no commit `65e4328f0410d0a17ba9e46d13225660d6a8a684`.
- [x] Os environments `native-dev-webview` e `native-hml-webview` têm os nomes de secrets `NATIVE_*_TEST_EMAIL`, `NATIVE_*_TEST_PASSWORD` e `NATIVE_*_TEST_JWT`. Só os nomes foram listados; valores não foram acessados. O smoke faz login para obter JWT fresco e usa o JWT guardado como fallback.
- [x] Os builds Native da revisão shell `18f0edd57cf5c25cf4ce873e7ccead78666c504e` passaram para Dev [#50858181115](https://github.com/vyracare/vyracare-app-shell/actions/runs/50858181115), HML [#50858180770](https://github.com/vyracare/vyracare-app-shell/actions/runs/50858180770) e produção [#50858180723](https://github.com/vyracare/vyracare-app-shell/actions/runs/50858180723). Esses runs provam build do artefato, não promoção nos três ambientes.
- [x] O publisher Dev validou o artefato e seu digest, usou a role OIDC e concluiu a operação [#50859714210](https://github.com/vyracare/vyracare-infra-pipes-angular/actions/runs/50859714210). O índice Dev ativo foi atualizado ao SHA-256 `04b71e3bcf0750e0847daaac496aa732a16d836a0881bd78aaa3e05e070fcffe`; a etapa do publisher confirmou as rotas públicas `/`, `/login` e `/dashboard`. A cópia anterior ficou preservada para rollback.
- [x] PR Financeiro [#111](https://github.com/vyracare/vyracare-app-finance-mfe/pull/111) e PR de diagnóstico Android [#23](https://github.com/vyracare/vyracare-app-mobile/pull/23) estão integrados. Os testes do financeiro já registrados são sintéticos e não ativaram o armazenamento seguro no servidor.

## Ainda pendente

### Native Federation e Android

- [ ] A primeira tentativa de smoke Android autenticado Dev [#50860369340](https://github.com/vyracare/vyracare-app-mobile/actions/runs/50860369340), com o novo artefato, falhou no emulador: o dispositivo ficou offline e, depois, não resolveu DNS para a API de Appointments Dev nem para CloudFront. O hostname existe na API Gateway e resolve no runner Windows local, portanto essa execução não comprova falha funcional da API nem do microfrontend. Foi reexecutado somente o job de emulador com o mesmo APK; a tentativa está em andamento. HML permanece sem promoção.
- [ ] A shell atual ainda não foi promovida em HML ou produção. Os índices anteriores lidos são HML `08259e199beddf68d5498cd96d3c54860e0d563e096e87a13b5c5d44618c0c3e` e produção `4860c6eaf32e2edc934226f6650514b857f7c0a32e3aaafcf96a5d0e7e8a8f55`. Promover a mesma revisão somente após o smoke Dev passar; em seguida repetir em HML e validar antes de produção.
- [ ] Confirmar no Android os cinco microfrontends, autenticação e chamadas por ambiente. Depois da sequência Dev → HML → produção, validar cache e rollback por ambiente.

### CORS e APIs .NET

- [ ] O PR de CORS [#43](https://github.com/vyracare/vyracare-infra-pipes-dot-net/pull/43) está integrado, mas não foi aplicado na AWS. A leitura atual do API Gateway encontrou 18 APIs: 15 ainda permitem origem `*`. As três APIs Finance têm origens web explícitas, mas nenhuma inclui `capacitor://localhost`; Finance Dev também não inclui `http://localhost:4200`.
- [ ] Todas as 18 Lambdas estão em `dotnet10` e pacote ZIP; os seis projetos API encontrados localmente ainda têm `TargetFramework=net10.0`. A Microsoft lista .NET 11 como STS suportado, mas a AWS lista apenas o runtime Lambda gerenciado `dotnet10`. O piloto .NET 11 real exige runtime próprio ou container e ainda não foi executado. Não confundir CI/RIE sintético com execução em Lambda.
- [ ] PR infra .NET #41 está integrado, porém isso só adicionou gates e helpers de segurança; não executou piloto .NET 11 em AWS. PR Auth [#130](https://github.com/vyracare/vyracare-api-authentication/pull/130) segue aberto. Fazer piloto isolado em Dev, provar rollback e observabilidade, e só então avaliar HML/produção.
- [ ] Aplicar a allowlist CORS por API primeiro em Dev, testar OPTIONS e chamadas autenticadas, depois HML e produção. Confirmar que origem de outro ambiente e origem arbitrária não passam no CORS; preservar os headers de idempotência do Financeiro.

### Financeiro, dados e governança

- [ ] O PR #111 valida persistência e recuperação em cenários sintéticos; faltam testes integrados com API implantada para concorrência, confirmação perdida, chave ausente/corrompida e rollback. Manter os flags de migração/armazenamento desligados até os gates passarem; testar navegador e Android antes de promover.
- [ ] Revalidar vínculos de empresas, convites e os dados autorizados de HML para produção. Esta rodada não consultou nem alterou dados de produção.
- [ ] Restaurar uma revisão obrigatória independente nas regras GitHub. A organização ainda precisa de uma segunda pessoa revisora elegível e de um plano/regra que aplique proteção nas repos privadas. Não foi feita autoaprovação nem bypass nesta rodada.
- [x] Apple/TestFlight permanece adiado conforme pedido anterior.

## Fontes de versão

- [Política de suporte .NET da Microsoft](https://learn.microsoft.com/en-us/dotnet/core/releases-and-support)
- [Runtimes AWS Lambda](https://docs.aws.amazon.com/lambda/latest/dg/lambda-runtimes.html)
