# Auditoria complementar: Native web, convites e reconciliação Android — 21/12/2026

## Resultado que altera o checklist

A Native Federation está ativa no caminho de build/diagnóstico Android. Os smokes autenticados Dev e HML passaram nas cinco rotas. O caminho de publicação web padrão, porém, ainda usa o build Webpack legado:

- O reusable CD Angular executa `npm run build -- --configuration "$BUILD_CONFIGURATION"`.
- O target padrão Angular dos MFEs usa `@angular-builders/custom-webpack:browser`, `webpack.config.js`, `src/main.ts` e o loader `@angular-architects/module-federation`.
- O shell tem um target separado `build-native`, que compila `src/main.native.ts` e `src/bootstrap.native.ts`; esse é o caminho que inicializa `@angular-architects/native-federation`.
- O workflow de publicação web do shell chama o CD Angular padrão; portanto, os testes de APK e a auditoria de pointers não provam que o CloudFront web esteja carregando os cinco remotes por Native Federation.

**Conclusão:** integração Native Android comprovada para os cinco remotes; migração do carregamento web padrão para Native Federation permanece pendente. Antes de substituir o publish web, é necessário construir/validar a saída Native com os pointers atuais e testar em Dev, depois HML e produção, preservando rollback e cache.

## Convites e empresas

- [x] A aceitação transacional e o vínculo tenant/membership foram integrados no Tenancy (.NET 10), com retry idempotente e transação Mongo.
- [x] Os testes autenticados com empresas e contas sintéticas passaram em Dev e HML, incluindo HTTP 403 para outra empresa/e-mail e repetição idempotente do aceite. Evidências detalhadas: [validação transacional](./convites-transacionais-dotnet10-validacao-dev-hml-2026-12-17.md).
- [x] O aceite sintético foi também validado em produção depois do deploy, e o procedimento operacional de rollback foi exercitado em Dev. A evidência está no mesmo documento e em [ensaio de rollback](./convites-rollback-operacional-dev-2026-12-18.md).
- [x] A equalização autorizada HML → produção da empresa T&Y foi documentada; empresas de teste não foram copiadas.
- [ ] A confirmação do primeiro login interativo da Yasmin, criada como administradora conforme autorização, continua pendente.

## Reconciliação financeira no Android

- [x] O teste de recuperação Android em Dev passou em [#50122027975](https://github.com/vyracare/vyracare-app-mobile/actions/runs/50122027975).
- [x] O teste de recuperação Android em HML passou em [#50129368263](https://github.com/vyracare/vyracare-app-mobile/actions/runs/50129368263).
- [ ] Esses workflows usam artefatos Native/shell fixados em versões anteriores e não validam o novo IndexedDB cifrado. Também não cobrem recuperação autenticada em produção.
- [ ] Para validar a implementação cifrada atual, atualizar os workflows de recovery para consumir artefatos imutáveis atuais, testar com conta sintética autorizada em Dev, provocar resposta perdida e reinício do WebView e conferir a mesma chave/mesmos IDs sem duplicar lançamentos. Depois repetir em HML e só então produção.

## Gates ainda abertos

- [ ] Finance MFE: o IndexedDB cifrado e sua migração-on-read estão integrados e os checks unitários/browser/sintéticos passaram; porém `financePendingEncryptedStorage`, `invoiceSafeCreation` e `entrySafeCreation` estão false nos três ambientes. O piloto de escrita deve começar em Dev e confirmar barreira contra clientes antigos e rollback antes da promoção.
- [ ] Native shell CI: a publicação por OIDC no shell ainda não foi comprovada. O publish de main usou AWS Access Keys; a role AWS de CodeArtifact continua confiando apenas na branch de piloto, apesar do PR #49 integrado no Terraform.
- [ ] .NET: as 18 Lambdas das seis APIs seguem ZIP em managed runtime .NET 10. O piloto custom runtime .NET 11 não foi implantado em Lambda. A identidade AWS atual recebeu AccessDenied em `ssm:DescribeParameters`; a configuração do piloto também exige bucket versionado de artefato, backend Terraform aprovado com locking e parâmetros SecureString/KMS dedicados.
- [ ] Revisão: a organização está no plano Free, retorna somente `lenin123` como membro e o endpoint de rulesets para repositórios privados exige GitHub Team. A branch `main` do shell atualmente informa zero aprovações exigidas. Restabelecer as oito regras depende de plano compatível e segundo revisor elegível; não usar autoaprovação.
- [x] Os secrets Dev/HML para smoke Android estão configurados. Os valores não foram lidos ou incluídos.
- [x] Apple/TestFlight segue adiado.

## Sequência necessária para encerrar

1. Integrar a publicação web Native em Dev com artefato/pointers atuais, testar os cinco remotes no browser e preservar o deploy Webpack anterior para rollback.
2. Promover os mesmos SHAs para HML e produção somente após passar os gates de Dev.
3. Executar reconciliação Android com o IndexedDB cifrado atual e feature gates ativados gradualmente Dev → HML → produção.
4. Aplicar IAM/state/artefato/SSM/KMS do piloto .NET 11 por processo administrativo aprovado; provar uma Lambda isolada e rollback antes de planejar as seis APIs.
5. Confirmar login da Yasmin, configurar plano GitHub compatível e incluir segundo revisor; então restaurar aprovação única nas oito regras.
