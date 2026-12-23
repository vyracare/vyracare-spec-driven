# Reauditoria local do armazenamento de recebimentos — 23/12/2026

## Escopo

Reexecução isolada do cenário de parcelas, resposta perdida e migração do armazenamento do PR [Finance MFE #134](https://github.com/vyracare/vyracare-app-finance-mfe/pull/134). O teste usou apenas API e Mongo descartáveis no loopback. Nenhuma credencial, escrita ou registro de negócio de Dev, HML ou produção foi usado.

## Resultados aprovados

- O MFE compilou em configurações de desenvolvimento e produção com Node `26.15.1`. O Design System `2.2.1` foi empacotado localmente a partir do pin esperado.
- A suíte Jest passou com 16 suites e 94 testes ao fornecer o `testMatch` explicitamente; a configuração padrão não encontrou specs no Windows por causa do padrão de caminho.
- A API Finance compilou em Release, sem erros, no SDK local `10.0.301`. O workflow do repositório usa SDK `10.0.405`; portanto, a compilação local não substitui aquela versão de CI.
- O cenário do navegador chegou ao commit de três parcelas após uma falha atômica induzida (HTTP 500), rejeitou o cliente sem chave (HTTP 426), repetiu a mesma chave/corpo, simulou resposta perdida após o commit e recebeu o recibo pelo GET de reconciliação. O Mongo sintético continha três parcelas e um recibo no ponto de falha final.

## Falha ainda aberta

O runner falha na pós-condição que verifica a remoção da cópia em `localStorage`. A execução instrumentada confirmou que `removeItem(scope)` retorna `null` imediatamente e que o registro criptografado no IndexedDB chega a zero; depois, a chave antiga aparece novamente quando o teste consulta o browser. Fechar a página histórica depois de comprovar o HTTP 426 não eliminou a falha. O rastreamento capturou a gravação inicial, mas não identificou a escrita que restaura a chave.

O teste foi reexecutado com Mongo e token sintéticos. A falha permanece sem causa conclusiva; não é evidência suficiente para atribuí-la ao código de produção ou ao harness. As mudanças locais ao teste (checagem de IndexedDB sem criar o banco e proteção para `about:blank`) permanecem sem commit até a pós-condição ser corrigida e passar.

## Checks remotos e limites

No head `aca98b148ad73970b78bfd661ada905fa93082f7` do PR #134, os jobs de experimentos Finance e build Angular falharam antes de executar steps. A anotação do GitHub diz que pagamentos recentes falharam ou o limite de gasto precisa aumentar. O run [#51300830036](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/51300830036) mostra `steps=[]`; os checks não executaram os testes.

O smoke de entrada de lançamentos relatado em [finance-ui-api-integrated-browser-smoke-2026-12-23.md](finance-ui-api-integrated-browser-smoke-2026-12-23.md) continua sendo evidência apenas daquele cenário de criação/reconciliação. Ele não cobre remoção da cópia legada nem fecha esta reauditoria de migração.

Não habilitar as flags de armazenamento/enfileiramento e não promover alterações financeiras enquanto a pós-condição não passar e os checks remotos não rodarem. Permanecem pendentes testes de versões antigas, dados corrompidos, falhas parciais, Android, isolamento e rollback.
