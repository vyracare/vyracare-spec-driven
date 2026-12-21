# Evidências de fechamento — 21/12/2026, 11:50 BRT

Este registro separa validação de código, publicação e teste autenticado. Nenhuma credencial, trust policy AWS ou dado de produção foi alterado neste passe.

## Financeiro

- O PR [#111](https://github.com/vyracare/vyracare-app-finance-mfe/pull/111) continua aberto e mergeable no head `b5a82f1836af3b54a19ab9d81ae6522b0ce0c480`; `operation-store` e `browser-store` passaram no [run #50766646633](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/50766646633).
- O teste de migração cria dados reais no schema IndexedDB v1, confirma o estado legado, abre v2 e verifica keystore e reescrita criptografada. Isso cobre a migração isolada, mas não a recuperação de ciphertext corrompido nem o cliente Angular contra API autenticada.
- A abertura do schema v2 faz clientes v1 receberem `VersionError`; conexões v1 abertas podem bloquear a migração. Não ativar os gates atuais (permanecem falsos) até definir barreira de versão/tráfego, recuperação e rollback compatíveis.
- O workflow de PR não executa Angular build/Jest neste branch `codex/*`; o workflow completo usa CodeArtifact/OIDC e não há subject autorizado para esta branch. Não se alterou IAM nem se tentou contornar a trust.

## Native Federation e Android

- O [run #50779018676](https://github.com/vyracare/vyracare-app-shell/actions/runs/50779018676) construiu os cinco remotes a partir das refs capturadas, conferiu hashes/proveniência e passou o smoke isolado Chromium. O artifact privado [#17428671863](https://github.com/vyracare/vyracare-app-shell/actions/runs/50779018676/artifacts/17428671863) tem SHA-256 `f92f3bd35b358270d3228d1c829796f1b518616804f0ea6fb54eb5882128a820`. É um artifact de CI; não alterou S3, CloudFront, pointers ou URL do app.
- O [run de promoção #50776208967](https://github.com/vyracare/vyracare-app-shell/actions/runs/50776208967) falhou antes de instalar/construir em `Configure AWS credentials (OIDC Role)`, com `Not authorized to perform sts:AssumeRoleWithWebIdentity`. O motivo exato da trust ainda depende de leitura IAM/CloudTrail por administrador AWS. HML e produção não foram publicados por esse run.
- O smoke separado [#50779017807](https://github.com/vyracare/vyracare-app-shell/actions/runs/50779017807) falhou na rota `/cadastro/funcionarios` usando artefatos pinados, com `Avatar undefined.trim` e NG0203. O smoke fresco do run #50779018676 passou; as evidências não devem ser combinadas como se validassem a mesma versão.
- A branch `main` da infraestrutura não contém os workflows versionados Native para upload e promoção. As definições encontradas estão somente em branch experimental, sem caller e sem promoção HML. Portanto, ainda não há fluxo padrão seguro para entregar o artifact atual ao Android.
- Os environments `native-dev-webview` e `native-hml-webview` existem. Os nomes `NATIVE_DEV_TEST_JWT` e `NATIVE_HML_TEST_JWT` estão cadastrados, com atualização em 20/12 21:41 UTC e 21/12 02:51 UTC; os valores não foram lidos e os timestamps não atestam validade. O workflow aceita JWT compacto ou email/senha específicos do ambiente e valida expiração, membership e `employees/manage?limit=1` antes do emulador.
- Para revisar ou atualizar sem revelar valores: no repositório `vyracare-app-mobile`, abrir **Settings → Environments → native-dev-webview → Environment secrets**, atualizar `NATIVE_DEV_TEST_JWT` e salvar; repetir em **native-hml-webview** com `NATIVE_HML_TEST_JWT`. Usar JWT recém-emitido no ambiente correspondente, sem aspas e sem prefixo `Bearer `. Alternativamente, configurar os secrets separados `NATIVE_DEV_TEST_EMAIL`/`NATIVE_DEV_TEST_PASSWORD` ou `NATIVE_HML_TEST_EMAIL`/`NATIVE_HML_TEST_PASSWORD`; o workflow obtém token novo. Não colocar valores em chat, PR ou documentação.
- Mesmo com secrets válidos, o diagnóstico Android requer artifact versionado que corresponda aos heads atuais, entrada aceita pelo workflow e URL hospedada de cada ambiente. O artifact agregado #17428671863 não satisfaz sozinho esses requisitos.

## .NET 11

- O [CI de infraestrutura #50753774794](https://github.com/vyracare/vyracare-infra-pipes-dot-net/actions/runs/50753774794) passou Terraform/testes com provider AWS simulado, incluindo checks estáticos de isolamento e rollback. Não houve chamada a Lambda nem implantação real.
- As seis branches piloto continuam divergentes da `main`. Na autenticação, `experiment/dotnet11-authentication` ainda referencia `secrets.PAT_TOKEN`. O ajuste #112, que troca para `secrets.TENANCY_READ_TOKEN`, foi integrado em `experiment/dotnet11-rie-auth-tenancy`, uma branch diferente da piloto efetiva; portanto não comprova a correção no fluxo de release. Reconciliar a alteração na branch efetiva com revisão e credencial restrita. Não reutilizar PAT organizacional amplo como atalho.
- Permanecem pendentes piloto real das seis APIs no Lambda, trust/role de deploy, credencial de leitura restrita, autorização, observabilidade, rollback e promoção Dev → HML → produção.

## Itens de fechamento

- [ ] Corrigir a trust OIDC com revisão administrativa mínima e reexecutar publicação/smoke em Dev.
- [ ] Disponibilizar entrega Native versionada em branch padrão, publicar cinco remotes atuais em Dev e confirmar URL, cache, tenant, Android e rollback.
- [ ] Promover a mesma revisão para HML e depois produção, com smoke autenticado web e Android por ambiente.
- [ ] Corrigir o smoke de `/cadastro/funcionarios` com os artefatos pinados e documentar qual versão de Design System/Angular foi aprovada.
- [ ] Resolver compatibilidade v1/v2 e recuperação de dados do Financeiro; validar cliente/API autenticados, CORS, isolamento, falhas parciais e rollback antes de ativar gates.
- [ ] Executar os testes completos do Angular para shell e cinco MFEs em heads atuais compatíveis com Node `26.15.1` e registry/credencial autorizados.
- [ ] Reconciliar a credencial restrita da branch piloto .NET 11, validar as seis APIs em Lambda e completar esteiras/observabilidade/rollback nos três ambientes.
- [ ] Demonstrar convites autenticados e isolamento por ambiente; confirmar retenção de uma aprovação obrigatória nas oito regras do GitHub com plano elegível e revisor independente.
- [x] Apple/TestFlight continua adiado.
