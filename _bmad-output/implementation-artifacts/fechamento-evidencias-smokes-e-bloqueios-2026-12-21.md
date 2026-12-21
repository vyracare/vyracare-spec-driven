# Evidências atualizadas do fechamento — 21/12/2026

Este adendo substitui estados anteriores deste documento quando houver conflito. Nenhum valor de secret foi lido, alterado ou incluído.

## Concluído nesta revalidação

- [x] Smoke autenticado Android WebView em Dev: [run #50890077903](https://github.com/vyracare/vyracare-app-mobile/actions/runs/50890077903). Smoke autenticado em HML: [run #50891256284](https://github.com/vyracare/vyracare-app-mobile/actions/runs/50891256284). Os dois passaram pelas cinco rotas Native (dashboard, pacientes, funcionários, procedimentos e financeiro). Os nomes dos secrets de e-mail, senha e JWT por ambiente já existem em native-dev-webview e native-hml-webview; o preflight autenticado passou.
- [x] Promoção/republicação do shell Native concluída em Dev [#50871452335](https://github.com/vyracare/vyracare-infra-pipes-angular/actions/runs/50871452335), HML [#50872116332](https://github.com/vyracare/vyracare-infra-pipes-angular/actions/runs/50872116332) e produção [#50872745059](https://github.com/vyracare/vyracare-infra-pipes-angular/actions/runs/50872745059). A auditoria pública de 15 pointers/manifests passou em [#50884662015](https://github.com/vyracare/vyracare-infra-pipes-angular/actions/runs/50884662015).
- [x] Rollback e restauração sequenciais verificados em HML e produção nos runs previamente listados. Em Dev, o primeiro rollback teve um SHA inválido; foi repetido com SHA integral em [#50894368945](https://github.com/vyracare/vyracare-infra-pipes-angular/actions/runs/50894368945), e o shell foi republicado/restaurado em [#50894655242](https://github.com/vyracare/vyracare-infra-pipes-angular/actions/runs/50894655242).
- [x] PR Finance MFE [#111](https://github.com/vyracare/vyracare-app-finance-mfe/pull/111) está integrado (1e9acf6e4db2120fd79c7ac960b34625e988aaed); os checks operation-store, browser-store e angular-and-synthetic-integration passaram. O adaptador de IndexedDB criptografado com AES-GCM e migração-on-read de registros v1 está integrado.
- [x] Ajuste CORS [#45](https://github.com/vyracare/vyracare-infra-pipes-dot-net/pull/45) está integrado. Finance Dev e HML foram implantados pelos workflows controlados [Dev #50877042910](https://github.com/vyracare/vyracare-infra-pipes-dot-net/actions/runs/50877042910) e [HML #50878092463](https://github.com/vyracare/vyracare-infra-pipes-dot-net/actions/runs/50878092463). Ambos atualizaram Terraform/Lambda na trilha managed .NET 10; a etapa de .NET 11 foi ignorada.
- [x] O health check básico das seis APIs em cada ambiente retornou HTTP 200 em 18/18 endpoints na rodada anterior; isso não substitui teste autenticado funcional.

## Pendências verificadas

### Financeiro

- [ ] A ativação ainda está desligada: financePendingEncryptedStorage=false, invoiceSafeCreation=false e entrySafeCreation=false em Dev, HML e produção. Não ativar em HML/produção antes do piloto Dev.
- [ ] Validar com cliente/browser e Android os registros legados, chave IndexedDB ausente ou corrompida, ciphertext adulterado, duas abas concorrentes, recuperação após falha parcial e rollback de versão. Os testes CI do PR #111 usam dados sintéticos, não cobrem esses cenários em ambiente publicado.
- [ ] Após o gate de Dev, testar API e cliente juntos com resposta perdida/consulta idempotente, depois promover em ordem Dev → HML → produção e confirmar rollback em cada estágio.

### Native Federation

- [ ] O publish de infraestrutura/ponteiros usa OIDC e passou nos três ambientes, mas o publish do shell [#50873184849](https://github.com/vyracare/vyracare-app-shell/actions/runs/50873184849) usou AWS Access Keys e ignorou OIDC. Falta provar o caminho real do shell por OIDC.
- [ ] O trust efetivo da role AWS vyracare-app-shell-ci-codeartifact-read ainda contém somente repo:vyracare/vyracare-app-shell:ref:refs/heads/native-five-route-loader-20261220; a integração do PR infra #49 no repositório não aplicou essa política à role AWS. A role precisa aceitar a identidade mínima de release sem ampliar acesso além de leitura.
- [x] O smoke Dev/HML pós-build passou. Um smoke autenticado de produção continua pendente porque não existe credencial de conta de teste/secret de produção confirmado.
- [ ] Depois de habilitar a trust OIDC, executar CI/release do shell sem Access Keys e revalidar os remotes Android.

### .NET 11 / IAM

- [ ] O piloto real .NET 11 não ocorreu. Deploys Finance desta revalidação são managed .NET 10; os jobs de package/runtime candidato .NET 11 foram ignorados.
- [ ] A identidade AWS local consegue listar buckets, mas recebeu AccessDeniedException em ssm:DescribeParameters para os parâmetros do piloto. Sem leitura de metadados do SSM, os SecureStrings/KMS e secrets necessários não puderam ser conferidos. Não foram lidos valores de parâmetros.
- [ ] A listagem atual de buckets não mostrou um bucket dedicado do artefato .NET 11; verificar/criar bucket versionado de piloto, state remoto com lock, OIDC e parâmetros SSM/KMS sob aprovação do administrador.
- [ ] Depois de liberar somente as permissões IAM necessárias, implantar o piloto isolado em Dev, validar logs/métricas, smoke e rollback; em seguida, avaliar a migração das seis APIs e promoção Dev → HML → produção. Não declarar as seis APIs migradas antes dessa validação.
- [ ] PR infra .NET #42 permanece em Draft. Seus checks estáticos passaram, mas ele não é um deploy de piloto nem evidência de runtime real.

### Dados e governança

- [ ] A migração real autorizada HML → produção já está concluída conforme 05-operations/equalizacao-ambientes-2026-12-03.md. A confirmação de login interativo pela Yasmin permanece pendente.
- [ ] Reativar revisão obrigatória independente quando houver um segundo revisor elegível e uma regra compatível com o plano/repositórios privados. Não usar autoaprovação.
- [x] Apple/TestFlight segue adiado conforme decisão anterior.

## Passo a passo de secrets Android (somente se um preflight futuro indicar ausência)

1. Abra o repositório vyracare-app-mobile no GitHub e entre em Settings → Environments.
2. Selecione native-dev-webview. Em Environment secrets, adicione ou atualize NATIVE_DEV_TEST_EMAIL, NATIVE_DEV_TEST_PASSWORD e NATIVE_DEV_TEST_JWT.
3. Selecione native-hml-webview e adicione ou atualize NATIVE_HML_TEST_EMAIL, NATIVE_HML_TEST_PASSWORD e NATIVE_HML_TEST_JWT.
4. Use a conta de teste do ambiente correspondente. Cole os valores diretamente no campo do GitHub; não os envie por chat, issue ou log. O JWT é opcional como fallback quando o workflow consegue autenticar por e-mail/senha, mas não substitua o par de credenciais.
5. Salve cada secret e reexecute o workflow Native Federation Android WebView diagnostic com o ambiente e os IDs de artefato daquele ambiente.
6. Confira somente se o preflight foi aprovado. Nunca copie o valor do secret para logs ou documentação.

Estado atual: Dev e HML já têm esses secrets e os smokes autenticados passaram, portanto os passos acima não são necessários agora.
