# Financeiro HML: idempotência de lançamento e estado das flags — 2026-12-21

## Ensaio sintético da API

Após a promoção HML e o smoke Android autenticado [#50922166090](https://github.com/vyracare/vyracare-app-mobile/actions/runs/50922166090), foi executado um ensaio de escrita com um tenant e um usuário sintéticos:

- cadastro HML: HTTP 201;
- login: HTTP 200;
- consulta da política de criação: HTTP 200;
- criação de recebimento Pix com `X-Finance-Entry-Client-Version: 2` e `Idempotency-Key`: HTTP 201;
- repetição do mesmo pedido e da mesma chave: HTTP 201 e o mesmo ID;
- consulta da lista: HTTP 200, exatamente um lançamento com o método Pix.

A repetição confirmou que o registro não foi duplicado na API HML. O usuário, a empresa sintética e o lançamento de teste permanecem na base HML; o fluxo atual não os remove automaticamente.

## Limite da evidência

Este ensaio chamou a API diretamente e comprovou persistência, leitura e repetição idempotente para um lançamento Pix. O smoke Android comprovou login e leitura pela WebView. Nenhum dos dois comprovou o formulário da interface criando o lançamento nem a recuperação da interface depois de uma confirmação perdida.

O teste de recuperação do formulário de parcelas no Dev [#50054666273](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/50054666273) passou em 17/12: a API confirmou três parcelas antes de a resposta do browser ser descartada; a recuperação reutilizou a chave existente, fez uma criação e duas consultas e retornou as três parcelas originais.

## Flags do frontend observadas na release HML

Na branch `release/v2026.12.21.50` do Finance MFE, as configurações continuam assim:

- `entrySafeCreation=false`;
- `entryTenantPolicy=false`;
- `invoiceSafeCreation=false`;
- `invoiceTenantPolicy=true`;
- `financePendingEncryptedStorage=false`.

Dev tem os mesmos gates de lançamento desligados; produção também mantém os gates desligados. Portanto, embora os adaptadores e fluxos de armazenamento criptografado existam no código, a interface ainda usa o caminho legado para criar lançamentos e não ativou a migração do armazenamento pendente. A validação de endpoint e a recuperação sintética de parcelas não substituem a ativação gradual dessas flags.

## Checklist financeiro atualizado

- [x] Dev: teste sintético de recuperação de parcelas com perda da resposta do browser.
- [x] HML: API de lançamento Pix, repetição idempotente e leitura sem duplicidade.
- [x] HML: Android WebView autenticada abre a área financeira e lê a lista.
- [ ] Ativar, primeiro em Dev, a política de escrita segura e o armazenamento criptografado; validar a migração do legado no browser e Android.
- [ ] Testar criação e reconciliação de lançamento pelo formulário, falha parcial e confirmação perdida em Dev e HML.
- [ ] Repetir validação de escrita parcelada, status e rollback nos três ambientes.
- [ ] Limpar os tenants e lançamentos sintéticos de HML e Dev após concluir a auditoria.
- [ ] Manter HML/produção com gates desligados até aprovação das validações integradas.