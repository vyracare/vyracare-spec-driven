# Smoke integrado do formulário financeiro com API sintética — 23/12/2026

## Escopo

Este registro cobre a correção do teste de navegador/API no PR [vyracare-app-finance-mfe #134](https://github.com/vyracare/vyracare-app-finance-mfe/pull/134). A branch parte do Finance `main` em `85f59c16d28cda9c83fb70f10fd3afa0ffaed3b2` e adiciona o caso antes ausente em `experiments/finance-entry/entry-backend.test.cjs`.

## Achado corrigido

O arquivo `entry-backend.test.cjs` tinha zero bytes no commit base. Como o runner chamava `node --test` diretamente, o processo podia sair com código zero sem executar nenhum caso. Portanto, execuções anteriores desse arquivo não eram evidência de integração do formulário com a API. O PR #134 adiciona um teste Playwright real e mantém as variáveis de ambiente da aplicação sob as flags sintéticas habilitadas pelo wrapper.

## Execução local isolada

- Resultado: `node experiments/finance-entry/run-entry-browser.cjs` — 1 teste passou, 0 falhas.
- Runtime do teste: Node `26.15.1`, Chrome local e `playwright-core@1.65.1`.
- API: Finance `1e7e9b8ab9ef201bad95848a637f318206f96288`, compilada localmente em Release com SDK `10.0.405`, no loopback `127.0.0.1:51904`.
- Front: build Angular Native temporário criado pelo próprio runner a partir do branch do PR. O design system `2.2.1` foi empacotado a partir do pin `d21e391d9a3ea55958265f7d6cc7318a31b894ee`; a alteração do lockfile foi temporária e restaurada após instalar dependências.
- Persistência: Mongo replica set descartável na imagem pinada `mongo@sha256:41e8195b2791692695e1dc9bd21cd51d0a3af05fff8ace9304a5c1acf94f1ae1`. O container foi removido ao final.
- Autenticação: token e tenant sintéticos assinados por chave de teste sem uso real. Nenhum JWT, senha, token de usuário ou dado de negócio real foi lido ou usado.

## Cenários comprovados

O navegador abriu o formulário de novo lançamento, selecionou Despesa e gravou:

1. Retirada, Dinheiro, valor sintético de R$ 42,75.
2. Pró-labore, Pix, valor sintético de R$ 42,75.

As duas chamadas passaram pela API com HTTP 201, bearer sintético, chave GUID de idempotência e header `X-Finance-Entry-Client-Version: 2`. A leitura posterior autenticada encontrou exatamente os dois tipos canônicos `Withdrawal` e `ProLabore`; não ocorreram erros de runtime no navegador.

## Limites e gates restantes

Esta execução local não comprova recuperação após resposta perdida, falha parcial, retry, compatibilidade de clientes antigos, isolamento com usuários reais, fluxo Android, CI GitHub, deploy ou promoção. Também não autoriza habilitar as flags financeiras nos ambientes. O PR #134 ainda precisa de checks remotos e integração na ordem acordada; os runners de Actions continuavam bloqueados por billing no momento da execução.

Depois da abertura do PR, os workflows [Invoice operation experiment #51269521534](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/51269521534) e [PR TO DEVELOP #51269449806](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/51269449806) terminaram com `steps=[]`, sem alocar runner. Esses checks não executaram o novo teste e não indicam falha funcional do código; precisam ser repetidos após desbloquear Actions.

