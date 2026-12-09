---
title: Integridade e repetição segura do parcelamento financeiro
type: technical-spec
status: investigation
---

## Problema e evidência

A criação de parcelas na API financeira grava cada documento separadamente. Uma falha após a primeira gravação pode deixar um grupo incompleto; uma repetição da requisição pode criar outro grupo. O teste de caracterização `InvoiceFailureCanLeaveAnEarlierInstallmentPersisted` no [piloto .NET 11](https://github.com/vyracare/vyracare-api-finance/pull/9), commit `9cfe9d5`, injeta uma falha em repositório simulado e confirma que a primeira parcela continua registrada no simulador. O [CI 48342685934](https://github.com/vyracare/vyracare-api-finance/actions/runs/48342685934) passou com 12 testes. Esse teste demonstra o comportamento do serviço com a falha simulada; não prova ocorrência ou extensão em bases reais.

## Critérios para a solução

- Criar todas as parcelas de um pedido ou nenhuma, inclusive em falhas intermediárias, sem apagar ou modificar parcelas preexistentes.
- Usar identificador de operação estável por empresa para repetição segura: a mesma chave e o mesmo conteúdo retornam o resultado original; a mesma chave com conteúdo diferente é recusada.
- Isolar chaves e dados por tenant, inclusive em chamadas simultâneas e após falhas de rede ou reinício.
- A interface deve manter a mesma chave ao repetir uma operação cujo resultado é incerto e criar nova chave para uma operação distinta; preservar validações e permissões atuais.
- Planejar compatibilidade do contrato para clientes existentes e evolução de índices sem assumir que todos os clientes atualizem simultaneamente.
- Validar a capacidade transacional e restrições da topologia Mongo de cada ambiente antes de escolher ou ativar o mecanismo; uma inserção em lote comum não deve ser tratada como garantia de atomicidade.
- Testar com dados sintéticos: falha após gravação parcial, falha de confirmação, repetição, payload conflitante, concorrência com a mesma chave, isolamento por tenant, divisão em centavos e regressões de leitura e notificações.
- Documentar migração, observabilidade, recuperação e rollback; promover dev, homologação e produção nessa ordem com evidências.

## Situação

Não há correção implantada. O teste de caracterização não é o comportamento desejado e deve ser substituído por testes de atomicidade e idempotência quando a solução for implementada. Não fazer alterações em dados reais como parte desta investigação.

## Prova isolada de mecanismo

O commit `28b1fe7` do [piloto financeiro](https://github.com/vyracare/vyracare-api-finance/pull/9) executou uma prova em MongoDB descartável configurado como replica set, sem usar a API ou dados reais. Uma falha sintética após a primeira inserção reverteu todas as parcelas e o registro de operação; uma repetição sequencial com a mesma chave e conteúdo retornou os mesmos identificadores, conteúdo diferente foi recusado e outra empresa pôde usar a mesma chave. O [CI 48345058514](https://github.com/vyracare/vyracare-api-finance/actions/runs/48345058514) passou.

Esta prova demonstra apenas o mecanismo em um ambiente sintético. Ela não implementa a correção na API nem comprova concorrência pela mesma chave, falha de confirmação, compatibilidade da topologia dos ambientes ou segurança do contrato de repetição. Esses pontos e a atualização coordenada da interface continuam pendentes antes de promover qualquer alteração.

## Protótipo de persistência na API

O [PR de rascunho 10](https://github.com/vyracare/vyracare-api-finance/pull/10) implementa uma porta experimental para gravar o recibo da operação e as parcelas em uma transação Mongo, com identificação por empresa, chave de operação e hash do conteúdo. Os testes usam replica set descartável e cobrem reversão por falha de inserção, repetição sequencial, conteúdo conflitante, isolamento por empresa e oito chamadas simultâneas com a mesma chave. O commit `6d8bc41` acrescenta cálculo experimental de fingerprint no servidor. O [CI 48348618983](https://github.com/vyracare/vyracare-api-finance/actions/runs/48348618983) passou com 16 testes.

O protótipo **não está conectado ao endpoint existente nem à interface**, e o endpoint atual continua com o risco descrito. O hash precisa ser calculado e aplicado pelo servidor ao integrar o contrato; ainda faltam testes de falha de confirmação, comportamento em indisponibilidade e topologia sem transações, segurança e limites da chave, rollout compatível de interface e API, migração e rollback. O ensaio de concorrência é pontual, não uma prova de ausência de corridas em produção. Nenhum dado ou ambiente real foi alterado.
