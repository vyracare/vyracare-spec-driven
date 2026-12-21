---
title: Financeiro — armazenamento local seguro de pendências
type: implementation-progress
status: pull-request-open-ci-passed-review-pending
date: 2026-12-21
---

## Implementação preparada

O PR [#111](https://github.com/vyracare/vyracare-app-finance-mfe/pull/111) adiciona armazenamento IndexedDB v2 para metadados de operações financeiras pendentes. O conteúdo é cifrado com AES-GCM de 256 bits, IV aleatório de 12 bytes e chave `CryptoKey` não exportável persistida no IndexedDB. A chave de armazenamento (derivada do tenant e usuário) é usada como dado autenticado adicional para impedir a troca de ciphertext entre escopos.

O registro armazenado pelo fluxo contém somente o identificador da operação e o fingerprint SHA-256 do corpo canônico; os dados do lançamento não são guardados no IndexedDB pelo fluxo atual. Registros em texto da versão 1 são migrados para a forma cifrada na primeira leitura bem-sucedida. Formatos desconhecidos, ciphertext adulterado, chave inválida e indisponibilidade de durabilidade estrita falham sem tentar uma gravação alternativa.

## Validação observada

- O typecheck isolado dos arquivos da store passou com o TypeScript 5.9.3 disponível localmente.
- `git diff --check` passou.
- Os dois checks do PR #111 passaram em [run #50757042037](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/50757042037): `operation-store` usou TypeScript 6.0.3; `browser-store` executou a store real no Chromium. O novo caso verificou ciphertext em repouso, chave não exportável, migração v1, adulteração e troca entre escopos.
- Os testes Jest foram ampliados para cifragem, migração v1, adulteração, troca de escopo, falha de armazenamento e fluxo financeiro. Não foi possível executá-los localmente: a instalação existente de `node_modules` está incompleta; o comando `npm test` não encontra Jest e a chamada direta do CLI não encontra `resolve-from`.
- O projeto declara Node `>=26.15.1 <27` e TypeScript 6.0.3; a máquina local tem Node 25.2.1 e TypeScript 5.9.3. A validação compatível com o projeto foi feita no CI do PR.
- Nenhuma flag foi alterada; nenhum ambiente ou recurso AWS foi modificado.

## Limites e bloqueios

A chave não exportável melhora a proteção dos dados em repouso no perfil do navegador, mas não impede que um script malicioso executado na mesma origem use a chave. Isto não substitui autenticação ou autorização da API.

Um cliente mais antigo não entende os envelopes cifrados. Mesmo com a migração de registros v1 para a frente, a compatibilidade de rollback para um cliente anterior ainda não foi provada. Manter `entrySafeCreation` e `invoiceSafeCreation` desligadas e não promover o PR até validar CI, a barreira de versões, recuperação em navegador/Android e uma estratégia de rollback compatível.

## Próximos critérios

1. Obter revisão independente e integrar o PR #111.
2. Exercitar cliente/API juntos em ambiente sintético, incluindo resposta perdida, registro corrupto, cliente anterior, repetição e recuperação.
3. Provar o limite de versão/rollback antes de qualquer ativação ou promoção.
4. Validar em Dev com conta de teste autenticada; depois HML; só então considerar produção, seguindo a ordem Dev → HML → produção.
