---
title: Falha parcial de lote parcelado e recuperacao integrada do Financeiro
type: implementation-evidence
status: awaiting-ci-validation
date: 2026-12-20
---

## Objetivo

Acrescentar ao ensaio browser/API/Mongo descartavel o caso que faltava: falha validada durante a insercao de parcelas dentro da transacao, nenhuma fatura nem recibo parcialmente persistidos, repeticao do mesmo payload com a mesma chave e verificacao de um unico lote completo.

## Cenario preparado

O workflow `invoice-form-browser.yml` prepara a colecao `invoices` com um validador MongoDB sintetico que rejeita a parcela `2/3`, cria a colecao de recibos antes da transacao e inicia somente a API compilada com configuracao sintetica e replica set Docker. O formulario envia tres parcelas com chave V2. O ensaio espera HTTP 500, consulta o armazenamento descartavel e exige zero faturas e zero recibos; uma consulta de operacao deve retornar 404.

Depois, o teste remove o validador somente nessa base descartavel e repete o formulario sem alterar os campos. Ele verifica a mesma chave e o corpo JSON byte a byte, intercepta a resposta 201 depois do commit, migra a operacao pendente para IndexedDB no build sintetico, consulta o recibo e exige exatamente tres IDs retornados, tres faturas da empresa sintetica e um recibo. O cliente historico tambem deve continuar recebendo 426 pela barreira ativada exclusivamente na API de teste.

## Revisao e limites

O ensaio nao usa API Gateway, ambientes dev/homologacao/producao, dados reais ou bases desses ambientes. A API Finance referenciada pelo ensaio foi fixada no SHA `304bb3ee205527b775a2c18f337d4d7863eefdd4`. O job usa MongoDB descartavel em Docker e valores JWT/tenant de teste; a barreira V2 e aplicada apenas no processo sintético. O workflow existente configura acesso OIDC apenas para obter dependencias privadas do CodeArtifact e baixa um artefato historico do GitHub; nao grava dados nem publica em AWS.

Esta alteração prepara uma prova integrada de rollback e repetição no formulário. Não comprova capacidade transacional nas bases de dev, homologação ou produção, comportamento Android WebView nem ativa feature gates. Também não estabelece uma política de reparo para payload local corrompido.

## Estado da validação

O cenário foi implementado no worktree do MFE. `node --check` passou para `form-backend.test.cjs` e `run-form-browser.cjs`. A execução completa ainda não foi possível nesta máquina: Node instalado é `25.2.1` (o workflow usa `26.15.1`), as dependências/Jest/Playwright do MFE não estão instaladas no worktree, e o API local requer SDK `10.0.405`, ausente da máquina. Nenhuma suite integrada foi declarada aprovada neste incremento.

Primeira execução CI: [run 50647531270](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/50647531270). Os asserts anteriores ao retry passaram: a API retornou 500 quando Mongo rejeitou a parcela 2/3, o lote e o recibo estavam ausentes e a consulta da chave retornou 404. O teste falhou depois porque esperava exatamente dois POSTs; o log mostrou um POST rejeitado e dois POSTs com resposta 201 no retry path, cada replay da mesma chave idempotente. A primeira execução ainda não comparou os IDs retornados nesses dois 201. O teste foi ajustado para aceitar replays repetidos somente se todos usarem a mesma chave e payload, devolverem os mesmos três IDs e deixarem exatamente três faturas e um recibo.

Segunda execução CI: [run 50648318555](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/50648318555). A verificação de rollback e o lote de três faturas/um recibo avançaram; o teste parou ao ler IndexedDB logo após page.reload e encontrou 0 registros antes do esperado 1. O código do componente mantém a preparação assíncrona ativa até safeFlow.hasPending concluir a migração. O teste agora espera a mensagem de operação pendente, que só aparece após essa preparação, antes de contar IndexedDB. A causa apontada é uma corrida de sincronização do próprio teste; a run seguinte ainda precisa confirmar.

Terceira execução CI: [run 50660841048](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/50660841048). A verificação posterior ao reload avançou após sincronizar a migração. O teste parou porque duas notificações “Resultado nao confirmado” estavam visíveis e o locator exigia unicidade. O locator foi alterado para aguardar a primeira notificação; isso não reduz os asserts de chave, payload, lote, recibo nem IndexedDB.

Próximo passo: executar novamente o workflow de navegador com Mongo descartável para a branch feature/invoice-partial-batch-recovery, confirmar todos os asserts do lote e da migração e registrar o run. Se passar, revisar e integrar o ensaio; a ativação por ambiente continua uma etapa separada e condicionada a validações autenticadas e Android.
