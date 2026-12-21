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
## Atualização do fechamento — 21/12/2026, 02:10 BRT

### Financeiro

- [x] PR da API Finance [#69](https://github.com/vyracare/vyracare-api-finance/pull/69) integrado em `develop` (`fdd9167`); o [run pós-merge #50731299342](https://github.com/vyracare/vyracare-api-finance/actions/runs/50731299342) publicou Dev.
- [x] Smoke público sem autenticação: `/health` HTTP 200; rotas financeiras protegidas HTTP 401; CORS OPTIONS HTTP 204 com origem Dev e `idempotency-key` permitido.
- [x] Branch `develop` do MFE Finance restaurada do baseline de produção (`6fa1dc6`) e publicada em Dev pelo [run #50731479185](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/50731479185). Essa publicação ainda não contém a nova integração idempotente.
- [x] Implementação idempotente do cliente commitada e enviada no branch `feature/finance-entry-idempotency-20261221`, commit `f3f05ba`.
- [ ] CI atual do MFE e PR para `develop`. O [run #50733048895](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/50733048895) compilou, executou 71 testes e falhou no coverage de branches (77,15%; limite 80%). Foram adicionados testes; o novo [run #50733510235](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/50733510235) está em fila.
- [ ] Executar smoke autenticado integrado em Dev. A flag `entrySafeCreation` está `false` em todos os ambientes até a validação de criação, replay, conflito, isolamento e recuperação após resposta perdida.
- [ ] Promover API e MFE para HML e produção somente após Dev passar. PR de promoção API [#70](https://github.com/vyracare/vyracare-api-finance/pull/70) ainda aberto; não houve promoção HML/Prod deste fluxo.
- [ ] Definir retenção dos recibos e validar compatibilidade, recuperação de dados corrompidos, rollback e observabilidade sem conteúdo financeiro ou token.

### Native Federation, Android e governança

- [ ] Smoke Android autenticado: configurar `NATIVE_DEV_TEST_JWT` em `native-dev-webview` e `NATIVE_HML_TEST_JWT` em `native-hml-webview`, dentro de `vyracare-app-mobile`. Os valores devem permanecer como secrets e não ser enviados pelo chat.
- [ ] Concluir integração/promoção dos cinco remotes com o shell e validar HML/Prod, cache, rollback, contratos, autenticação e Android.
- [ ] Piloto .NET 11 real das seis APIs; o deploy Finance Dev acima permaneceu em .NET 10 e pulou os passos candidatos a .NET 11.
- [ ] Restaurar revisão obrigatória nas oito regras do GitHub com plano/recurso compatível e identidade revisora independente elegível.
- [x] Apple/TestFlight permanece adiado conforme decisão anterior.

Esta atualização supersede o status anterior dos itens financeiros; os demais itens de fechamento seguem abertos até haver evidência operacional nos ambientes.