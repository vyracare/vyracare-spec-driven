---
title: Financeiro — compatibilidade IndexedDB v1 e armazenamento cifrado
type: implementation-progress
status: pull-request-open-ci-passed-rollout-disabled
date: 2026-12-21
---

## Risco identificado

O adaptador cifrado integrado em `develop` abria o mesmo banco IndexedDB da versão anterior como schema v2. Clientes que ainda abrem esse banco como v1 podem receber `VersionError`. Separar os bancos evita o erro, mas uma separação sem migração deixaria pendências antigas no banco v1 invisíveis para o cliente cifrado.

Dev e HML consultam a política de criação por tenant e podem ler o armazenamento v1, embora a criação segura e o gate de criptografia permaneçam desligados. Por isso a cópia de dados antigos faz parte do contrato antes de qualquer ativação.

## Correção proposta

O PR [#115](https://github.com/vyracare/vyracare-app-finance-mfe/pull/115), commit `56f3dbd3d377382c9f5cc5a0805a48cd9d5b6ec4`, mantém o banco legado v1 e grava os novos registros cifrados no banco `vyracare-finance-pending-encrypted`, schema v1.

- Na primeira leitura, copia a pendência antiga para o banco cifrado e confere o valor antes de devolver sucesso.
- Mantém a cópia antiga enquanto a pendência não for resolvida.
- Ao concluir, remove e confirma a remoção da cópia antiga antes de apagar a cópia cifrada. Se houver interrupção, a cópia cifrada confirmada permanece e a operação pode ser reconciliada.
- Se o ciphertext estiver corrompido ou a chave não existir, falha fechada; não apaga o registro legado. A recuperação automática da chave e uma experiência operacional de recuperação ainda não foram validadas.
- Nenhum flag de rollout foi ativado e não houve publicação em ambiente.

## Evidência local

- Type-check estrito com TypeScript 6.0.3 passou para os arquivos da store e da migração.
- A suíte Chromium real passou 8/8 testes em execução serial, incluindo clientes antigos em schema v1, cópia de pendência, retenção do dado de origem em caso de corrupção e limpeza depois da resolução.
- O teste do adaptador passou 2/2 e `git diff --check` passou.
- No run inicial do PR [#115, #50931110554](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/50931110554), type-check e Chromium passaram; o build Angular passou, mas Jest detectou mocks que não separavam os bancos e comparavam `ArrayBuffer` de realms diferentes. Os mocks foram ajustados no commit `79702c9b6813cb251d40ef0c68c1917c69424665` para modelar bancos IndexedDB separados e clonar valores como o browser.
- O run [#50932828153](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/50932828153) passou nos três jobs, incluindo build Angular, Jest e integração sintética API/MongoDB.

O CI sintético cobre a interação browser/API com falha parcial, resposta perdida, retry idempotente e reconciliação após reload. Ainda não comprova uma sessão autenticada em ambiente real, Android, perda real do perfil do navegador, UX de recuperação em operação nem rollback de uma versão implantada. Não autoriza a ativação dos flags.

## Próximos critérios

1. Concluir revisão independente e integrar o PR #115 pelo fluxo normal.
2. A cobertura sintética de criação, resposta perdida e reconciliação passou no CI; os testes do adapter também cobrem registro corrompido e chave ausente mantendo a cópia legada. Continua pendente desenhar e validar uma recuperação acionável para usuário/suporte.
3. Aprovar a política de bloqueio de clientes anteriores e a UX de recuperação antes de habilitar armazenamento cifrado.
4. Executar a validação autenticada do cliente/API primeiro em Dev, depois HML e por último produção, mantendo os gates desligados até cada etapa ser aprovada.
5. Validar Android e rollback em cada etapa; preservar dados reais e manter procedimento de suporte para registros legados.

## Reteste da integração sintética — 21/12/2026

- O run [#50931890263](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/50931890263) passou pelos jobs de store, Chromium, build Angular e Jest, mas falhou na integração sintética API/MongoDB. A investigação mostrou que o harness verificava a pendência no banco legado `vyracare-invoice-operations`, enquanto o adapter cifrado grava em `vyracare-finance-pending-encrypted`.
- Atualizei as duas verificações do harness (pendência durável e limpeza após reconciliação) para abrir o banco cifrado v1. Commit `fa66885a962dca2f15265714d8311b772286df33`, já enviado ao PR #115.
- O run disparado pelo novo commit [#50932828153](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/50932828153) passou nos três jobs. A integração sintética registrou sequência POST `500,201,201`, três parcelas persistidas em um único lote e duas consultas de reconciliação; o teste confirmou retry com a mesma chave e recuperação após resposta perdida/reload.
- O PR #115 continua aberto, sem merge. A revisão/integração do PR e a validação em ambiente real continuam pendentes; os flags de rollout permanecem desligados.
- Esta correção altera a observação do teste; ela não comprova por si só recuperação real, Android, promoção de ambiente ou rollback implantado.

### Fechamento de testes do adapter cifrado — 22/12/2026

- [x] O PR [#115](https://github.com/vyracare/vyracare-app-finance-mfe/pull/115), commit `cae5eb728fb531a7df146097402139703d33eb5d`, recebeu sete cenários de teste de migração para cobrir caminhos ausentes no CI. O Jest local passou 16 suites/94 testes, com branches globais em 80,46% (limite: 80%).
- [x] O CI remoto Angular/Jest [#50940366659](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/50940366659) e o CI da operação sintética [#50940374117](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/50940374117) passaram. Builds, cobertura, IndexedDB cifrado, cliente/API sintéticos, retry idempotente e recuperação após perda de resposta ficaram verdes.
- [ ] O PR #115 continua sem revisão independente e sem merge. Não ativar os flags; o armazenamento cifrado ainda não foi promovido para ambiente.
- [ ] Permanecem pendentes uma recuperação acionável para chave/dado corrompido, prova de rollback e testes autenticados com API implantada nos três ambientes.

### Promotion HML backend after Dev validation — 22/12/2026

- The six HML APIs were deployed in sequence through the managed workflow: Appointments run [#50940580039](https://github.com/vyracare/vyracare-infra-pipes-dot-net/actions/runs/50940580039), Authentication [#50941083972](https://github.com/vyracare/vyracare-infra-pipes-dot-net/actions/runs/50941083972), Client [#50941684412](https://github.com/vyracare/vyracare-infra-pipes-dot-net/actions/runs/50941684412), Finance [#50942167091](https://github.com/vyracare/vyracare-infra-pipes-dot-net/actions/runs/50942167091), Proceedings [#50942703345](https://github.com/vyracare/vyracare-infra-pipes-dot-net/actions/runs/50942703345), Tenancy [#50943139906](https://github.com/vyracare/vyracare-infra-pipes-dot-net/actions/runs/50943139906).
- For each HML API, `/health` returned HTTP 200 and a browser-origin OPTIONS preflight returned 204 with `https://d2ukbrzje889m2.cloudfront.net`. Finance additionally returned `idempotency-key` and `x-invoice-client-version` in allow-headers.
- The six Lambdas remain on `dotnet10`; this deployment only validates CORS and the current managed build path.
- The client + HML Android authenticated smoke is pending run [#50943918680](https://github.com/vyracare/vyracare-app-mobile/actions/runs/50943918680). No production API was changed.
