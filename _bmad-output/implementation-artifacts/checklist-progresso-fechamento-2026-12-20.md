# Atualização do checklist de fechamento — 20/12/2026

Esta atualização registra somente resultados verificáveis deste passe. Testes isolados não são tratados como implantação ou validação autenticada em ambiente.

## Financeiro

- O [run #50616574392](https://github.com/vyracare/vyracare-api-finance/actions/runs/50616574392) passou no `main` em `304bb3e`, com MongoDB descartável: persistência atômica, gate V2, transações indisponíveis sem escrita parcial, retry de commit ambíguo e resposta perdida após commit.
- Não houve deploy, nem validação do cliente Angular contra a API real neste run.
- Continuam pendentes os cenários integrados autenticados, a matriz de versões/dispositivos e conexão, reversão e observabilidade em cada ambiente, além da ativação gradual Dev → HML → produção.

## Design System e Native Federation

- O [PR #9](https://github.com/vyracare/vyracare-design-system/pull/9) foi integrado em `e52ec10`. O [workflow de produção #50617243059](https://github.com/vyracare/vyracare-design-system/actions/runs/50617243059) terminou com sucesso: publicou `@vyracare/design-system@2.2.1`, fez deploy de Storybook e Playground, invalidou os caches e integrou o bump automatizado `d21e391`.
- O PR antigo [#5](https://github.com/vyracare/vyracare-design-system/pull/5) foi encerrado como superado pelo #9. A publicação do pacote está comprovada e os domínios públicos responderam HTTP 200 depois da invalidação: [Storybook](https://d2pws2zjq41jau.cloudfront.net), [Playground](https://dvgk2zjit84dn.cloudfront.net). A adoção pelos seis consumidores ainda precisa ser verificada.
- O shell `develop` permanece em Webpack (`95af0f2`). A comparação remota atual confirmou que `experiment/native-five-remote-ci` está 67 commits à frente, 2 atrás e diverge em 60 arquivos. O manifesto da experiência está alinhado com Node `>=26.15.1 <27` e Angular `22.3.4`, portanto a versão não é mais a divergência; o volume e a diferença em relação a `develop` continuam tornando insegura uma integração integral. [Auditoria complementar](continuidade-seguranca-native-e-consumidores-2026-12-20.md).
- O [run sintético #50609280832](https://github.com/vyracare/vyracare-app-shell/actions/runs/50609280832) validou em Chromium cinco bundles Native e cinco Webpack atuais, com proveniência e hashes; não publicou artefatos nem alterou runtime.
- Os cinco pointers Native de Dev respondem HTTP 200, mas apontam para SHAs antigos. Há mecanismo de artefato imutável e promoção condicional por ETag, porém falta um workflow revisado nos branches padrão que publique os cinco bundles atuais coordenadamente. Não foi executado deploy.
- Próximo corte seguro: integrar Native ao shell atual sem regressão, preparar/publicar os cinco artefatos de Dev, testar autenticação e rollback em Dev; só então promover HML e produção.

## .NET 11

- O teste sintético de compatibilidade .NET 10 → 11 passou na [tentativa 2 do run #49594044960](https://github.com/vyracare/vyracare-api-proceedings/actions/runs/49594044960/attempts/2).
- A validação sintética de pacote passou na [tentativa 2 do run #49352048537](https://github.com/vyracare/vyracare-api-proceedings/actions/runs/49352048537/attempts/2).
- O inventário somente leitura encontrou as 18 funções das seis APIs nos três ambientes ainda em `dotnet10`. O piloto real do runtime próprio, CI/CD, observabilidade, rollback e promoção seguem pendentes.

## Bloqueios de acesso observados

- A identidade AWS local `local_aws_user` continua sem leitura do IAM Access Analyzer (`access-analyzer:ListAnalyzers`) conforme documentado em [iam-access-analyzer-bloqueio-2026-12-20.md](iam-access-analyzer-bloqueio-2026-12-20.md). Nenhum IAM foi alterado.
- Esta atualização não muda credenciais nem as regras temporárias de aprovação do GitHub. A restauração de uma aprovação nas oito regras permanece pendente até confirmar uma identidade revisora elegível. A autenticação npm temporária de CodeArtifact ainda existe localmente e não havia expirado na última verificação; escritas remotas permanecem pausadas até neutralização e remoção. [Registro de segurança](continuidade-seguranca-native-e-consumidores-2026-12-20.md).

## Reteste Native Android e IAM — 20/12/2026, 22:01 UTC

- [x] Executar o diagnóstico Dev em APK Android no GitHub Actions. O [run #50683973350](https://github.com/vyracare/vyracare-app-mobile/actions/runs/50683973350) validou o artefato do shell, compilou o APK e iniciou o emulador. O secret Dev passou pela validação de formato. O teste falhou antes da injeção do JWT, ao aguardar o formulário de login; não houve chamada autenticada à API, escrita de dados ou ativação OTA.
- [x] Corrigir a captura de source refs e gerar novamente os cinco bundles Native. O PR [#185](https://github.com/vyracare/vyracare-app-shell/pull/185) foi integrado na branch isolada `experiment/native-five-remote-ci`; a captura usa `develop` nos quatro MFEs com essa branch e `main` no Financeiro. O [run #50687505976](https://github.com/vyracare/vyracare-app-shell/actions/runs/50687505976) passou o build, a validação de proveniência/hashes e o smoke Native em Chromium. Os cinco `remoteEntry.json` do artefato declaram `@angular/core` `22.3.4`, compatível com o shell. Isso não publica nem ativa o artefato em AWS. Evidência: [bundles Native correntes](native-five-current-bundles-build-2026-12-20.md).
- [ ] Atualizar as esteiras de publicação Dev para consumir o artefato validado #50687505976. As quatro esteiras atuais de User, Profile, Proceedings e Finance ainda apontam ao artefato histórico #50129855648; o branch piloto de Dashboard não tem a esteira `publish-native-dev-pilot.yml`. Nenhum pointer AWS foi alterado pelo build.
- [ ] Publicar os cinco remotes em Dev e confirmar pointers, entries versionadas, smoke autenticado Android e rollback. O secret `NATIVE_DEV_TEST_JWT` está cadastrado; o valor não foi lido. O ambiente `native-hml-webview` existe, mas não lista `NATIVE_HML_TEST_JWT`, necessário antes do smoke autenticado HML.
- [ ] Executar o smoke HML, depois de alinhar os artefatos e cadastrar `NATIVE_HML_TEST_JWT`; somente após Dev e HML passarem, avaliar a promoção Native do app e a mesma sequência em produção.
- [x] Reconsultar a barreira IAM sem alterar políticas. CloudFront e listagem dos objetos versionados S3 foram permitidos; `access-analyzer:ListAnalyzers` continua negado. A trust policy da role de upload do piloto User consultada permanece limitada à branch `experiment/native-federation-user` e ao environment `nf-oidc-pilot`; ela não autoriza por si só execução a partir de `main` ou `develop`.
## Continuação do fechamento — 20/12/2026, 15:10 UTC

- [x] Alinhar o MFE financeiro ao Design System `2.2.1` e validar build Native Federation. O PR [#100](https://github.com/vyracare/vyracare-app-finance-mfe/pull/100) foi integrado em `develop` (`503a52f`). O run Native [#50641373224](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/50641373224) passou em OIDC, CodeArtifact, instalação e build; o CI Angular [#50641373430](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/50641373430) passou build e testes.
- [x] Substituir o PR #99 cuja branch `codex/*` não correspondia à trust policy. O novo PR usou `feature/*`, padrão já permitido pela role de leitura do CodeArtifact; #99 foi encerrado como superado.
- [ ] Shell Native: integrar o carregador de cinco remotos e obter CI validado. PRs [#176](https://github.com/vyracare/vyracare-app-shell/pull/176) e [#177](https://github.com/vyracare/vyracare-app-shell/pull/177) continuam abertos. A última tentativa do #176 não recebeu `AWS_ROLE_ARN`; a alteração da trust policy foi bloqueada pela política automática. Não houve publicação.
- [ ] Financeiro: concluir cenários autenticados cliente/API e Android entre versões e conexões, reconciliação de resposta ambígua e promoção gradual. O CI acima só valida código/pacote; não fez deploy nem alterou dados.
- [ ] .NET 11: executar piloto real das seis APIs; inventário atual indica 18 funções ainda em `dotnet10`. Faltam runtime próprio, esteiras, observabilidade, rollback e promoção.
- [ ] GitHub: adicionar uma identidade revisora humana elegível antes de restaurar uma aprovação nas oito regras. A organização atualmente só lista `lenin123`, que não pode aprovar o próprio PR.
- Evidência detalhada desta continuação: [finance-oidc-feature-branch-validation-2026-12-20.md](finance-oidc-feature-branch-validation-2026-12-20.md).

## Continuação Native Federation — 20/12/2026, 22:25 UTC

- [x] Corrigir o workflow de captura das branches fonte. O workflow antigo solicitava `develop` para todos os MFEs, mas o Financeiro só possui `main`. A captura agora faz duas leituras estáveis das refs configuradas e os jobs fazem checkout pelos SHAs capturados.
- [x] Integrar a correção na branch piloto pelo PR [#185](https://github.com/vyracare/vyracare-app-shell/pull/185), merge commit `c6e8c406d8f555025db9d3d1de069d571bb9787e`.
- [x] Construir e validar os cinco bundles correntes pelo [run #50687505976](https://github.com/vyracare/vyracare-app-shell/actions/runs/50687505976). O Chromium smoke passou e cada `remoteEntry.json` anuncia `@angular/core` `22.3.4`, igual ao shell.
- [ ] Atualizar e executar publicação versionada nos cinco alvos Dev. O build foi apenas CI e artefato; não houve escrita AWS. User, Profile, Proceedings e Finance ainda possuem workflows presos a artefato anterior; Dashboard não tem workflow de publicação Native Dev nesse branch.
- [ ] Reexecutar Android autenticado Dev com a versão publicada. O teste anterior #50683973350 ainda é a única validação no aparelho e parou antes da autenticação.
- [ ] Cadastrar `NATIVE_HML_TEST_JWT` no environment `native-hml-webview` de `vyracare-app-mobile`, executar smoke HML e, só depois de Dev/HML verdes, continuar a promoção para produção. O valor do secret não deve ser enviado pelo chat.
- A evidência técnica e a lista dos source SHAs estão em [native-five-current-bundles-build-2026-12-20.md](native-five-current-bundles-build-2026-12-20.md).

## Idempotência de lançamentos e estado atual — 21/12/2026

- [ ] Integrar e revisar o PR [#69 da API Finance](https://github.com/vyracare/vyracare-api-finance/pull/69), branch `feat/finance-entry-idempotency-20261221`, commit atual `bcc8bcc`. O PR está direcionado a `develop`; a política de proteção de branch não está configurada e uma aprovação independente segue pendente.
- [x] Implementar `Idempotency-Key`, fingerprint canônico, recibo por tenant, gravação atômica e consulta `GET /api/finance/entries/operations/{operationId}` com `no-store`. Clientes sem chave continuam compatíveis pelo caminho legado.
- [x] CI do commit atual: testes `tests` e `transaction-proof` passaram no [run #50731017718](https://github.com/vyracare/vyracare-api-finance/actions/runs/50731017718). `ci-dot-net` passou no [run #50731012720](https://github.com/vyracare/vyracare-api-finance/actions/runs/50731012720); build do pacote gerenciado e workflow que abre PR de `develop` ainda estavam em execução na última consulta.
- [x] Cobrir em CI replay, conflito de payload, isolamento por tenant, rollback e reconciliação/retry após resposta HTTP perdida. A integração usa MongoDB replica set descartável. A injeção de perda de resposta do commit Mongo para lançamentos ainda depende do proxy local dedicado e está ignorada no CI.
- [ ] Implementar no MFE Finance o envio e a retenção da chave de operação e a consulta de reconciliação após resposta ambígua. `origin/main` ainda chama `createEntry` sem chave; o repositório não tem branch `develop` remota no momento.
- [ ] Validar cliente e API juntos, autenticados, com falha parcial, confirmação perdida, ausência de duplicidade e isolamento por tenant; promover `dev → hml → prod` com rollback em cada etapa.
- [ ] Cadastrar `NATIVE_DEV_TEST_JWT` em `native-dev-webview` e `NATIVE_HML_TEST_JWT` em `native-hml-webview`, no repositório mobile, para os smokes Android autenticados. Inserir os valores diretamente no GitHub; nunca enviar tokens pelo chat.

Evidência detalhada: [financeiro-idempotencia-lancamentos-api-2026-12-21.md](financeiro-idempotencia-lancamentos-api-2026-12-21.md).
## Atualização do fechamento — 21/12/2026, 02:35 BRT

### Financeiro

- [x] API idempotente integrada e publicada em Dev, HML e Prod: PRs [#69](https://github.com/vyracare/vyracare-api-finance/pull/69), [#70](https://github.com/vyracare/vyracare-api-finance/pull/70) e [#71](https://github.com/vyracare/vyracare-api-finance/pull/71); runs #50731299342, #50734415930 e #50735534142 passaram.
- [x] Cliente idempotente publicado em Dev, HML e Prod: PRs [#108](https://github.com/vyracare/vyracare-app-finance-mfe/pull/108), [#109](https://github.com/vyracare/vyracare-app-finance-mfe/pull/109) e [#110](https://github.com/vyracare/vyracare-app-finance-mfe/pull/110); runs #50733510235, #50733908051, #50734967637 e #50736132343 passaram.
- [x] Nos três ambientes: remote entry Finance 200, health API 200, endpoint protegido sem JWT 401 e CORS OPTIONS 204 liberando `idempotency-key` para a origem do shell.
- [ ] A flag `entrySafeCreation` continua desligada nos três ambientes. Falta JWT de teste para validar criação, repetição, 409, isolamento de tenant, resposta perdida e reconciliação autenticados antes de ativar gradualmente.
- [ ] Definir retenção de recibos e observabilidade sem payload financeiro/tokens; validar dados corrompidos, compatibilidade de clientes antigos e rollback.
- [ ] Runtime de todas as promoções financeiras permanece .NET 10; candidato .NET 11 pulado por falta de role de piloto.
- Evidência de código, armazenamento, flags, testes e limites operacionais revisada em 21/12/2026: [auditoria atual do fluxo financeiro seguro](finance-safe-flow-audit-2026-12-21.md).

### Native Federation, .NET 11 e governança

- [ ] Completar integração e promoção dos cinco remotes Native com o shell em HML/Prod, fluxos autenticados, cache, rollback e Android.
- [ ] Configurar `NATIVE_DEV_TEST_JWT` em `native-dev-webview` e `NATIVE_HML_TEST_JWT` em `native-hml-webview` no repo `vyracare-app-mobile`; adicionar só como secrets do GitHub, sem enviar os valores pelo chat.
- [ ] Validar piloto .NET 11 real das seis APIs; o deploy Finance acima não é evidência de piloto e as etapas candidatas ficaram puladas.
- [ ] Restaurar revisão obrigatória nas oito regras do GitHub com plano elegível e uma identidade revisora independente.
- [x] Apple/TestFlight permanece adiado conforme decisão anterior.

Esta atualização substitui o estado financeiro anterior. Os itens marcados como pendentes dependem de autenticação e evidência operacional; os checks sem JWT não cobrem gravação ou isolamento.

## Revalidação sequencial — 21/12/2026, 06:33 BRT

- [x] Reconsultar o PR Finance #111 e os checks do head atual: `operation-store` e `browser-store` passaram no run #50766646633. A integração autenticada e a ativação continuam pendentes.
- [x] Reconsultar o PR Native #191: `package-tests` passou; captura de source heads e build dos bundles foram pulados no head. Isso não fecha a integração ou publicação dos cinco remotes.
- [x] Verificar os secrets Android somente por nome e confirmar no workflow que aceita JWT ou email/senha como secrets separados. Nenhum valor foi lido.
- [x] Revalidar a evidência do Tenancy na main: aceitação transacional e teste de revogação estão presentes; CI transacional citado é de commit ancestral.
- [ ] Renovar/configurar credencial sintética válida e executar smoke autenticado Android em Dev; só depois executar HML.
- [ ] Integrar e validar os cinco bundles Native correntes, upload/promoção OIDC, autenticação e rollback em Dev → HML → produção.
- [ ] Fechar matriz financeira: clientes antigos, dados corrompidos, rollback e falhas integradas cliente/API autenticadas, CORS, tenant, navegador e Android; ativar gradualmente.
- [ ] Demonstrar convites reais sintéticos por ambiente: entrega/aceite, usuário e tenant errados, replay/revogação, persistência e isolamento.
- [ ] Executar piloto real do runtime .NET 11 nas seis APIs, com esteiras, observabilidade, autorização, rollback e promoção; a validação local offline não substitui o piloto.
- [ ] Executar as suites Jest/Karma completas das seis aplicações, além dos builds PUBLISH já evidenciados.
- [ ] Restaurar aprovação obrigatória nas oito regras: habilitar plano GitHub elegível para regras em repositórios privados e adicionar pelo menos uma pessoa revisora além do autor.
- [x] Apple/TestFlight permanece adiado.

Evidência detalhada: [fechamento-evidencias-2026-12-21.md](fechamento-evidencias-2026-12-21.md).

## Promoções do piloto Native — 21/12/2026

- [x] Confirmar que os quinze workflows de pacote isolado (cinco MFEs em Dev, HML e produção) terminaram com verificação, upload e promoção bem-sucedidos.
- [x] Comparar os SHAs dos pacotes aos heads consultados: Dev tem quatro MFEs alinhados; Finance Dev está em SHA antigo. Os pacotes HML e produção também estão em SHAs antigos em relação aos heads atuais.
- [ ] Rebuild e republicar os cinco remotes dos heads atuais, mantendo a sequência Dev → HML → produção e gateando cada etapa pelos smokes.
- [ ] Integrar o shell Native com os cinco remotes atuais nos branches padrão e confirmar o app realmente servido em cada ambiente.
- [ ] Rodar smokes autenticados (web e Android) e validar recuperação e rollback operacional em cada ambiente. Credenciais Android válidas continuam pendentes.
- [ ] Não tratar sucesso dos pilotos isolados como fechamento de integração Native. Evidência: [promoções Native isoladas](native-pilot-promotion-evidence-2026-12-21.md).

## Build atual dos cinco bundles Native — 21/12/2026, 06:47 BRT

- [x] Capturar novamente as refs fonte e compilar os cinco bundles Native atuais. O run [#50773427902](https://github.com/vyracare/vyracare-app-shell/actions/runs/50773427902) passou o teste do carregador, compilação, hashes/proveniência e Chromium smoke; artifact privado registrado com validade até 20/01/2027.
- [x] Confirmar que esse workflow não fez deploy; o artifact foi apenas retido no GitHub.
- [ ] Integrar o shell Native nos branches padrão e publicar esse pacote atual em Dev. Os workflows de promoção existentes ainda pinam artefatos antigos.
- [ ] Validar em Dev com conta de teste, browser e Android, incluindo resolução dos cinco remotes; executar HML e produção só depois dos gates anteriores.
- [ ] Confirmar rollback operacional. O rollback sintético não comprova recuperação em AWS.
- Evidência: [build Native atual e artifact imutável](native-current-bundle-build-evidence-2026-12-21.md).

## .NET 10 efetivo e piloto isolado .NET 11 — 21/12/2026

- [x] Corrigir o estado do inventário: main e develop das seis APIs estão em net10.0 / SDK 10.0.405; as branches .NET 11 existentes são candidatas isoladas.
- [x] Confirmar PUBLISH main para as seis APIs: Restore, Build, Publish e atualização de alias Lambda passaram nos runs registrados em [revalidação .NET](dotnet-mainline-release-evidence-2026-12-21.md).
- [x] Confirmar que infra PRs #19, #37, #39 e #40 estão integrados; o root piloto permanece desligado e o CD genérico recusa .NET 11 custom não isolado.
- [x] Revalidar inventário AWS: 18 Lambdas usam dotnet10; a função dedicada candidata não existe. Nenhum piloto .NET 11 foi implantado.
- [ ] Disponibilizar dependências do piloto isolado (.NET 11, bucket/versionamento/artefato, SecureString/KMS, trust OIDC, backend remoto e workflow dedicado) com permissões aprovadas.
- [ ] Executar piloto por invocação/endpoint separado e validar startup, integrações, autorização, isolamento, logs e rollback.
- [ ] Depois dos gates, migrar e promover as seis APIs sequencialmente Dev → HML → produção; não remover a trava do CD genérico.

## Integração Native no shell e bloqueio OIDC da promoção HML — 21/12/2026

- [x] Integrar a implementação Native opcional no `develop` do shell por meio dos PRs #176, #179, #181, #183 e #189. O head consultado é `028f1438`; o target padrão `build` ainda usa Webpack, e Native Federation não está ativo no shell publicado.
- [x] Integrar o `develop` à branch `release/v2026.12.21.30` pelo PR #190. O merge commit é `4741abc81f0a6b332df8a9146ccbe29f1a51ee85`.
- [x] Registrar a falha da execução [#50776208967](https://github.com/vyracare/vyracare-app-shell/actions/runs/50776208967): `Configure AWS credentials (OIDC Role)` falhou com `Not authorized to perform sts:AssumeRoleWithWebIdentity`. CI, publicação de HML e PR para `main` foram pulados; não houve publicação em HML.
- [x] Consultar somente metadados OIDC do GitHub: o shell usa o subject padrão por nomes (`use_default=true`, `use_immutable_subject=false`) e não possui template customizado. O job `deploy` reutilizável não declara GitHub Environment. Para esta execução, o subject esperado é `repo:vyracare/vyracare-app-shell:ref:refs/heads/release/v2026.12.21.30`, com audiência `sts.amazonaws.com`.
- [ ] Um administrador AWS precisa consultar a trust policy da role já configurada no secret `AWS_ROLE_ARN` e confirmar por que ela não autoriza esse subject. A identidade atual não consegue ler a política efetiva; não foi alterado IAM, secret ou mecanismo de credenciais. Não ampliar a trust para curingas genéricos.
- [ ] Após revisão e eventual ajuste restrito da trust policy, repetir a promoção e confirmar CI, deploy e smoke de HML. A promoção a produção segue os gates e a revisão independente já configurados.
- [ ] O smoke Android autenticado continua dependendo de credenciais sintéticas atuais. Em `vyracare-app-mobile` → **Settings** → **Environments**, substituir/adicionar `NATIVE_DEV_TEST_JWT` no environment `native-dev-webview`; depois `NATIVE_HML_TEST_JWT` em `native-hml-webview`. Como alternativa, cada environment pode usar os secrets próprios `NATIVE_{DEV,HML}_TEST_EMAIL` e `NATIVE_{DEV,HML}_TEST_PASSWORD`, se o workflow de login da conta sintética for preferido. Não colocar valores em issues, documentação ou chat. Executar Dev antes de HML.
- [ ] Somente após esses gates, publicar o shell e os remotes Native atuais em Dev → HML → produção, validar autenticação/tenant no navegador e Android e comprovar rollback. A integração opcional em `develop`, os bundles isolados e o artifact #50773427902 não comprovam isso.

Evidência detalhada: [falha OIDC da promoção HML](native-shell-hml-oidc-block-2026-12-21.md).

## Correção de proveniência e novo build Native — 21/12/2026, 10:22 UTC

- [x] Integrar a captura da integridade do Design System nos bundles. O primeiro retry [#50777977436](https://github.com/vyracare/vyracare-app-shell/actions/runs/50777977436) revelou que `npm view --json` pode retornar `dist.integrity` como chave achatada; sem checksum, o workflow falhou antes de construir/guardar artifact e não fez deploy.
- [x] Corrigir e testar o parser de metadados via PR [#192](https://github.com/vyracare/vyracare-app-shell/pull/192), integrado no ramo piloto `experiment/native-five-remote-ci` em `a5bedf768ad206038c392475356648f9215b5512`. Os 14 testes de empacotamento/proveniência passaram localmente; o CI do shell passou build e testes no run #50778559744.
- [x] Reexecutar build no [run #50779018676](https://github.com/vyracare/vyracare-app-shell/actions/runs/50779018676). Captura de heads, autenticação temporária ao CodeArtifact, instalação exata, builds do shell e dos cinco remotes, proveniência/hashes e Chromium smoke Native passaram.
- [x] Reter o artifact privado `native-five-current-sources-50779018676` (`17428671863`, SHA-256 `f92f3bd35b358270d3228d1c829796f1b518616804f0ea6fb54eb5882128a820`), válido até 20/01/2027. O run foi manual, a etapa `package-tests` ficou pulada nessa execução, e o artefato não foi enviado à AWS.
- [ ] Integrar a esteira/pacote Native atual aos branches padrão e publicar em Dev. O `develop` continua com Webpack como target padrão; nenhuma mudança foi promovida pelo run #50779018676.
- [ ] Executar smokes autenticados em web/Android, alinhar credenciais, validar tenant e rollback e só então promover HML e produção. Os bloqueios OIDC e de credenciais Android continuam conforme a seção anterior.

Evidência: [build atual de bundles Native com checksum do Design System](native-current-bundle-build-evidence-2026-12-21.md) e [bloqueio OIDC de HML](native-shell-hml-oidc-block-2026-12-21.md).

## Preflight e credenciais do smoke Android — 21/12/2026

- [x] Conferir apenas metadados dos secrets do mobile: `NATIVE_DEV_TEST_JWT` existe no environment `native-dev-webview` e foi atualizado em 20/12 às 21:41 UTC; `NATIVE_HML_TEST_JWT` existe em `native-hml-webview` e foi atualizado em 21/12 às 02:51 UTC. Os valores não foram lidos. A data não comprova validade do JWT.
- [x] Conferir o workflow `Native Federation Android WebView diagnostic`: ele aceita JWT ou email/senha por environment. Quando email e senha são informados, gera um token novo no endpoint daquele ambiente; o preflight valida expiração, tenant/membership e `employees/manage?limit=1` HTTP 200 antes do emulador.
- [x] Confirmar que os inputs default do workflow apontam para o artifact versionado Dev do run #50679872948, no SHA `17b4e736deff3d99ef2d9b1218a3c637c6eaea82`. O build corrente #50779018676 é um pacote agregado de validação sem publicação e não satisfaz os inputs versionados do diagnóstico Android.
- [ ] No repo `vyracare-app-mobile`, abrir **Settings → Environments → native-dev-webview** e adicionar/atualizar `NATIVE_DEV_TEST_EMAIL` e `NATIVE_DEV_TEST_PASSWORD` de uma conta sintética Dev; alternativamente, atualizar `NATIVE_DEV_TEST_JWT` com token recém emitido em Dev. Fazer o mesmo em **native-hml-webview** com secrets `NATIVE_HML_TEST_EMAIL` / `NATIVE_HML_TEST_PASSWORD` ou JWT emitido em HML. Não usar senha pessoal nem compartilhar valores em chat/issues.
- [ ] Após publicar um artifact Native versionado compatível com os heads atuais, abrir **Actions → Native Federation Android WebView diagnostic**, selecionar `main` e executar primeiro `target-environment=dev` com run ID, artifact ID, nome e SHA-256 do pacote Dev. O workflow verifica a procedência; não trocar esses inputs pelo artifact agregado #50779018676.
- [ ] Se Dev passar, repetir com `target-environment=hml` e o artifact versionado HML da mesma revisão promovida. A promoção de aplicação segue Dev → HML → produção; credenciais de um ambiente não devem ser reutilizadas no outro.

## Revalidação de bloqueios e próximos gates — 21/12/2026

- [x] Reconfirmar metadata dos secrets Android: `NATIVE_DEV_TEST_JWT` e `NATIVE_HML_TEST_JWT` já estão cadastrados nos environments esperados. Valores não foram lidos; autenticidade/expiração e acesso continuam pendentes. Passo a passo: [registro do passe anterior](fechamento-evidencias-2026-12-21-11h50.md).
- [x] Revalidar PR Finance #111, as limitações da migração v1→v2 e as restrições de execução do workflow nesta branch. PR segue aberto, gates falsos; não fazer merge/ativação sem barreira de versões, recuperação e smoke cliente/API.
- [x] Confirmar build Native #50779018676 e verificar que permanece artifact de CI sem publicação AWS. O caminho shell `PR TO MAIN` falhou em OIDC; a `main` da infraestrutura também oferece `native-shell-dispatch` para verify/publish/rollback do shell. O caminho versionado de publicação dos cinco remotes atuais ainda não está integrado na branch padrão.
- [x] Confirmar que o smoke pinado #50779017807 continua falhando em `/cadastro/funcionarios`; não tratar o smoke Chromium do pacote fresco como validação dessa versão.
- [x] Corrigir o estado documental do piloto .NET 11: CI simulado de infra passou, mas a branch efetiva de autenticação ainda usa `PAT_TOKEN`; o ajuste de token restrito está noutra branch experimental. Runtime .NET 11 real não comprovado.
- [ ] Reconciliar o fluxo legado `PR TO MAIN` sem ampliar a trust para curingas; gerar e publicar artifacts atuais de shell e cinco remotes em Dev, com URL, checksums e rollback.
- [ ] Validar contas sintéticas/secrets e executar Android Dev antes de HML; promover a mesma revisão para produção somente após os gates de HML.
- [ ] Concluir compatibilidade e recuperação do Financeiro, suites Angular em heads atuais, piloto .NET 11 das seis APIs, convites multi-tenant e aprovação obrigatória nas oito regras.
- [x] Apple/TestFlight permanece adiado.

Evidência detalhada do passe anterior: [fechamento-evidencias-2026-12-21-11h50.md](fechamento-evidencias-2026-12-21-11h50.md).

## Verificação OIDC do shell e dos remotes — 21/12/2026

- [x] Confirmar o dispatcher de shell suportado em `vyracare-infra-pipes-angular` e executar verify somente leitura em Dev ([#50784946841](https://github.com/vyracare/vyracare-infra-pipes-angular/actions/runs/50784946841)), HML ([#50784952219](https://github.com/vyracare/vyracare-infra-pipes-angular/actions/runs/50784952219)) e produção ([#50784957676](https://github.com/vyracare/vyracare-infra-pipes-angular/actions/runs/50784957676)). Os três verificaram os índices atuais e assumiram as roles dedicadas. Nenhum pointer foi escrito.
- [x] Executar audit público dos quinze remotes: [#50785916616](https://github.com/vyracare/vyracare-infra-pipes-angular/actions/runs/50785916616) passou `15/15`, com entries HTTP 200 e cache/CORS válidos. O audit não prova que os artefatos apontados são os heads atuais.
- [x] Esclarecer a falha OIDC do fluxo legado: o `PR TO MAIN` do shell usa `ci-angular.yml@main`/`cd-angular.yml@main`; as roles dedicadas do dispatcher confiam no reusable `native-shell-release.yml` e environments do repositório de infraestrutura. O verify com hash antigo [#50784469395](https://github.com/vyracare/vyracare-infra-pipes-angular/actions/runs/50784469395) passou pela configuração de credenciais e falhou somente porque o índice ativo já tinha mudado.
- [ ] Produzir artifacts versionados atuais dos cinco remotes e do shell; smoke autenticado integrado em Dev; promover a mesma revisão a HML e depois produção.
- [ ] Validar os quinze pointers contra SHAs correntes das aplicações, além de HTTP/CORS/cache, tenant, Android e rollback.
- [x] Corrigir o horário registrado no passe anterior: a integração do PR #252 ocorreu em 21/12 às 10:42 UTC (07:42 BRT), não às 11:50 BRT.

Evidência: [verificação OIDC do shell e dos remotes](native-verificacao-oidc-shell-remotes-2026-12-21.md).


## Smoke HML sem JWT e OTA Android Dev — 21/12/2026

- [x] Revalidar o smoke Android autenticado de leitura Financeiro em HML no [run #50922166090](https://github.com/vyracare/vyracare-app-mobile/actions/runs/50922166090): registro sintético 201, login 200 e GET de lançamentos Financeiro 200. O workflow Experimental HML Android emulator smoke cria a conta sintética e usa o secret existente PAT_TOKEN para obter o shell; não lê NATIVE_HML_TEST_JWT nem NATIVE_DEV_TEST_JWT.
- [x] Instalar o APK legado original Android 1.0.1 build 2 e verificar OTA Dev no [run #50924847291](https://github.com/vyracare/vyracare-app-mobile/actions/runs/50924847291): SHA-256 do APK conferido, tela de login aberta, bundle b91e1741352e-50913675404 aplicado e mantido após reinício no emulador Android API 35. O teste físico ainda não foi executado.
- [ ] Confirmar limpeza/retenção dos registros sintéticos criados pelos smokes HML e pelo teste de idempotência.
- [ ] Fazer OTA no aparelho Android físico; manter separados os secrets que o workflow Native Federation Android WebView diagnostic consome. Não criar JWT para o smoke HML descrito acima.

Evidência: [smoke HML sem JWT e OTA Android Dev](android-dev-legacy-ota-hml-smoke-2026-12-21.md). O passo a passo para repetir o smoke HML está no próprio registro; usar source_run_id=50920543275 e nunca colar secrets no chat.
