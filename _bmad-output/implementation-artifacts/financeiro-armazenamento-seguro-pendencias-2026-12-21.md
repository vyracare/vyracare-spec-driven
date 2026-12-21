---
title: Financeiro — armazenamento local seguro de pendências
type: implementation-progress
status: pull-request-open-ci-passed-gated-review-pending
date: 2026-12-21
---

## Implementação preparada

O PR [#111](https://github.com/vyracare/vyracare-app-finance-mfe/pull/111) adiciona armazenamento IndexedDB v2 para metadados de operações financeiras pendentes. O conteúdo é cifrado com AES-GCM de 256 bits, IV aleatório de 12 bytes e chave `CryptoKey` não exportável persistida no IndexedDB. A chave de armazenamento (derivada do tenant e usuário) é usada como dado autenticado adicional para impedir a troca de ciphertext entre escopos. Um gate explícito `financePendingEncryptedStorage` seleciona o adaptador cifrado; os quatro arquivos de ambiente o definem como `false`.

O registro armazenado pelo fluxo contém somente o identificador da operação e o fingerprint SHA-256 do corpo canônico; os dados do lançamento não são guardados no IndexedDB pelo fluxo atual. Quando o gate for habilitado, registros em texto da versão 1 serão migrados para a forma cifrada na primeira leitura bem-sucedida. Enquanto o gate estiver desligado, `InvoiceIndexedDbStorage` v1 permanece selecionado para preservar o comportamento atual. Formatos desconhecidos, ciphertext adulterado, chave inválida e indisponibilidade de durabilidade estrita falham sem tentar uma gravação alternativa.

## Validação observada

- O typecheck isolado dos arquivos da store passou com o TypeScript 5.9.3 disponível localmente.
- `git diff --check` passou.
- Os dois checks do PR #111 passaram em [run #50758775905](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/50758775905): `operation-store` usou TypeScript 6.0.3; `browser-store` executou a store real no Chromium. O caso verificou ciphertext em repouso, chave não exportável, migração v1, adulteração, troca entre escopos e que o adaptador v1 recebe `VersionError` se o schema v2 for aberto.
- Os testes Jest foram ampliados para cifragem, migração v1, adulteração, troca de escopo, falha de armazenamento e fluxo financeiro. Não foi possível executá-los localmente: a instalação existente de `node_modules` está incompleta; o comando `npm test` não encontra Jest e a chamada direta do CLI não encontra `resolve-from`.
- O projeto declara Node `>=26.15.1 <27` e TypeScript 6.0.3; a máquina local tem Node 25.2.1 e TypeScript 5.9.3. A validação compatível com o projeto foi feita no CI do PR.
- `entrySafeCreation`, `invoiceSafeCreation` e `financePendingEncryptedStorage` permanecem `false` nos quatro builds. Nenhum valor de ambiente, recurso AWS ou base foi alterado.

## Limites e bloqueios

A chave não exportável melhora a proteção dos dados em repouso no perfil do navegador, mas não impede que um script malicioso executado na mesma origem use a chave. Isto não substitui autenticação ou autorização da API.

Um cliente mais antigo não abre o schema IndexedDB v2; o Chromium confirmou `VersionError`. A v1 permanece ativa enquanto o gate estiver desligado. Mesmo com a migração de registros v1 para a frente, a compatibilidade de rollback para um cliente anterior ainda não foi provada. Manter `entrySafeCreation`, `invoiceSafeCreation` e `financePendingEncryptedStorage` desligadas e não promover o PR até a revisão independente, a barreira de versões, recuperação em navegador/Android e uma estratégia de rollback compatível.

## Próximos critérios

1. Obter revisão independente e integrar o PR #111.
2. Exercitar cliente/API juntos em ambiente sintético, incluindo resposta perdida, registro corrupto, cliente anterior, repetição e recuperação.
3. Provar o limite de versão/rollback antes de qualquer ativação ou promoção.
4. Validar em Dev com conta de teste autenticada; depois HML; só então considerar produção, seguindo a ordem Dev → HML → produção.
