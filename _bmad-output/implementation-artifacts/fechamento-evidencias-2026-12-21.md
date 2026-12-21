# Evidências atuais do fechamento — 21/12/2026, 06:33 BRT

Registro somente de verificações read-only deste passe. Nenhum secret foi lido, nenhum dado de negócio foi escrito e não houve publicação em AWS.

## Financeiro

- O PR [#111](https://github.com/vyracare/vyracare-app-finance-mfe/pull/111) continua aberto e mergeable no commit `b5a82f1836af3b54a19ab9d81ae6522b0ce0c480`.
- Os checks do head atual passaram no [run #50766646633](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/50766646633): `operation-store` e `browser-store`. O teste de navegador cobre migração de IndexedDB v1 para v2 e regravação criptografada; isso não cobre downgrade de cliente, recuperação/rollback depois da abertura em v2 nem o fluxo autenticado com a API.
- O PR não foi integrado nem publicado neste passe. A barreira `financePendingEncryptedStorage` permanece desligada. Continuam pendentes validação de versões antigas, corrupção e rollback, falhas parciais/confirmação perdida no cliente e API, CORS/isolamento autenticados, Android e promoção sequencial.

## Native Federation

- O PR [#191](https://github.com/vyracare/vyracare-app-shell/pull/191) continua aberto e mergeable no commit `97b891f41481c7636da3d9d49ecf05d855be3df7`.
- O [run #50759361017](https://github.com/vyracare/vyracare-app-shell/actions/runs/50759361017) passou `package-tests`; `capture-current-source-heads` e `build-current-bundles` foram **skipped** no branch desse PR. Portanto esse run não valida a captura nem os cinco bundles atuais.
- A auditoria read-only encontrou source locks anteriores aos heads atuais: Dashboard `a5c842…` vs. `develop` `8c1564…`; User `a1a095…` vs. `develop` `abb0fc…`; Profile `257194…` vs. `develop` `e789e3…`; Proceedings `f1cd54…` vs. `develop` `33cc00…`; Finance `ca78de…` vs. `main` `87bacf…`.
- Não há prova atual de integração do shell com os cinco heads, publicação coordenada desses bundles, upload/promote real revisado com OIDC/IAM, rollout HML/produção ou rollback operacional. A execução anterior em branch experimental com upload desativado não substitui essas evidências.

## Android autenticado

- No repositório [vyracare-app-mobile](https://github.com/vyracare/vyracare-app-mobile), os environments `native-dev-webview` e `native-hml-webview` listam os nomes `NATIVE_DEV_TEST_JWT` e `NATIVE_HML_TEST_JWT`. Isso não permite verificar os valores e não demonstra que os tokens continuam válidos.
- O workflow [android-native-hml.yml](https://github.com/vyracare/vyracare-app-mobile/blob/main/.github/workflows/android-native-hml.yml) aceita JWT ou, alternativamente, `NATIVE_DEV_TEST_EMAIL` + `NATIVE_DEV_TEST_PASSWORD` em Dev e `NATIVE_HML_TEST_EMAIL` + `NATIVE_HML_TEST_PASSWORD` em HML; o preflight faz login e valida a sessão. O smoke autenticado ainda depende de credenciais de teste válidas configuradas no GitHub.
- Nenhum valor de token ou senha foi consultado ou registrado. Executar Dev primeiro; iniciar HML apenas depois de Dev passar.

## Angular e .NET

- A auditoria registrada no PR [#244 de documentação](https://github.com/vyracare/vyracare-spec-driven/pull/244) confirma que os seis lockfiles atuais resolvem Angular Core `22.3.4` e CLI/build `22.3.2`, iguais às versões atuais consultadas em 21/12. Os workflows PUBLISH citados nesse PR passaram em seus SHAs de main; esses builds não equivalem à execução da suite Jest/Karma completa.
- As seis APIs continuam na linha `.NET 10` em main. A execução local documentada com SDK 11.0.101 foi offline e self-contained para Linux; ela não é piloto Lambda nem prova de runtime compartilhado .NET 11. A publicação AWS gerenciada usa `dotnet10`; um piloto .NET 11 requer runtime próprio e esteira/infraestrutura comprovada. Não houve promoção .NET 11 neste passe.

## Convites e isolamento multi-tenant

- A main atual do Tenancy foi consultada no SHA `966eccbb293d500b811ecd0b5abd074f0dcdf1b9`. Ela contém a aceitação transacional de convites e o arquivo de teste de revogação concorrente também presente na branch experimental do PR [#31](https://github.com/vyracare/vyracare-api-tenancy/pull/31), mergeado nessa branch experimental.
- O [run transacional #50557165757](https://github.com/vyracare/vyracare-api-tenancy/actions/runs/50557165757) passou usando MongoDB descartável em commit ancestral da main. O PUBLISH main #50711938238 também passou, mas não é prova de fluxo de negócio autenticado.
- Ainda não foi demonstrado em Dev, HML e produção o ciclo completo de criação/entrega/aceite, usuário ou empresa incorretos, replay/revogação, persistência e isolamento. Não criar contas nem modificar registros reais para esta validação.

## Revisão obrigatória do GitHub

- A consulta read-only `GET /orgs/vyracare/rulesets` continua respondendo HTTP 403 com a mensagem de que a organização precisa do GitHub Team. A consulta de membros retornou uma pessoa.
- Para exigir uma aprovação independente nas oito regras privadas, a organização precisa habilitar um plano que permita as regras nos repositórios privados e adicionar uma segunda pessoa revisora elegível. O autor do PR não pode aprovar o próprio PR; com somente `lenin123` na organização, não existe revisor independente disponível. Nenhuma regra foi alterada neste passe.

## Resultado

Foram revalidados checks de PR, workflow Android, locks e estado read-only da API de regras. Esses itens de auditoria estão concluídos; o fechamento funcional permanece bloqueado pelos itens explicitamente pendentes acima. Apple/TestFlight continua adiado conforme decisão anterior.
