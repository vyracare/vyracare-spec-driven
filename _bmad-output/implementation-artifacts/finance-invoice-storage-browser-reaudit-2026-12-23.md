# Reauditoria local do armazenamento de recebimentos — 23/12/2026

## Escopo

Reexecução isolada do cenário de parcelas, resposta perdida e migração do armazenamento do PR [Finance MFE #134](https://github.com/vyracare/vyracare-app-finance-mfe/pull/134). O teste usou apenas API e Mongo descartáveis no loopback. Nenhuma credencial, escrita ou registro de negócio de Dev, HML ou produção foi usado.

## Resultados aprovados

- O MFE compilou em configurações de desenvolvimento e produção com Node `26.15.1`. O Design System `2.2.1` foi empacotado localmente a partir do pin esperado.
- A suíte Jest passou com 16 suites e 94 testes ao fornecer o `testMatch` explicitamente; a configuração padrão não encontrou specs no Windows por causa do padrão de caminho.
- A API Finance compilou em Release, sem erros, no SDK local `10.0.301`. O workflow do repositório usa SDK `10.0.405`; portanto, a compilação local não substitui aquela versão de CI.
- O cenário do navegador chegou ao commit de três parcelas após uma falha atômica induzida (HTTP 500), rejeitou o cliente sem chave (HTTP 426), repetiu a mesma chave/corpo, simulou resposta perdida após o commit e recebeu o recibo pelo GET de reconciliação. O Mongo sintético continha três parcelas e um recibo no ponto de falha final.
- Um segundo fluxo integrado do navegador autenticado passou com gravações sintéticas de `Withdrawal`, `ProLabore` e `ProductPurchase`. O proxy perdeu uma confirmação após o commit; a reconciliação encontrou o resultado sem duplicar o lançamento. O Mongo descartável terminou com três registros.

## Revalidação da limpeza legada

- A captura de eventos CDP nas duas abas mostrou somente a gravação inicial da operação e a remoção durante a reconciliação; não houve evento posterior que recriasse a chave. Após a remoção, as duas abas observaram zero chaves `vyracare:pending-invoice:*`.
- A causa da falha anterior foi a asserção imediata do harness após a limpeza assíncrona. O teste agora espera explicitamente a ausência da chave em `localStorage`, consulta o IndexedDB sem abrir/criar um banco inexistente e confirma que a cópia legada permanece enquanto o recibo ainda está pendente.
- Reexecutei o runner completo com builds isolados do cliente histórico, do cliente anterior à migração e do cliente durável, API local e MongoDB 7 descartável em replica set. O teste passou **1/1**: lote inválido retornou 500 e foi revertido; o cliente antigo retornou 426; retries mantiveram chave e corpo; a resposta perdida foi recuperada por GET; o banco terminou com 3 parcelas e 1 recibo; e a cópia de `localStorage` foi removida.
- A correção é no teste de integração, sem mudança no comportamento da aplicação nem ativação das flags em ambiente. A API usada foi o build Release já existente, compilado com SDK local 10.0.301.

## Checks remotos e limites

No head anterior `aca98b148ad73970b78bfd661ada905fa93082f7` do PR #134, os jobs falharam antes de executar steps. Após o push corretivo `5da1ebdeb18d3a1a364a8dc65998c4ed0f6ea949`, os runs Angular [#51313591704](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/51313591704) e integrado [#51313601367](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/51313601367) também terminaram com `steps=[]`. A anotação diz que pagamentos recentes falharam ou que o limite de gasto precisa aumentar. A correção local do harness foi enviada, mas a CI hospedada ainda não executou os testes.

O smoke de entrada de lançamentos relatado em [finance-ui-api-integrated-browser-smoke-2026-12-23.md](finance-ui-api-integrated-browser-smoke-2026-12-23.md) continua sendo evidência apenas daquele cenário de criação/reconciliação. A remoção da cópia legada foi coberta separadamente pela reexecução sintética descrita acima; compatibilidade, segurança e rollback nos ambientes ainda não estão fechados.

Não habilitar as flags de armazenamento/enfileiramento nem promover alterações financeiras até os checks remotos executarem. Permanecem pendentes testes de versões antigas, dados corrompidos, falhas parciais, Android, isolamento e rollback.
