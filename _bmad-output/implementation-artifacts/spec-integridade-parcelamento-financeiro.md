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


O [PR experimental 10](https://github.com/vyracare/vyracare-api-finance/pull/10) integra o mecanismo ao endpoint `POST /api/finance/invoices` quando recebe `Idempotency-Key` válida. O hash é calculado no servidor; uma repetição com os mesmos dados retorna as mesmas parcelas e conteúdo diferente retorna 409. O [CI 48352121604](https://github.com/vyracare/vyracare-api-finance/actions/runs/48352121604) passou com testes HTTP sintéticos de concorrência, isolamento entre empresas e compatibilidade com o contrato anterior. Com MongoDB standalone descartável, o teste verificou resposta 503 sem parcelas gravadas.

O caminho sem chave permanece disponível e vulnerável ao problema original. Na data do ensaio, nenhuma correção havia sido implantada. A interface ainda não envia a chave e os gateways financeiros de dev, hml e prod não a permitem em CORS. O [PR experimental 20 de infraestrutura](https://github.com/vyracare/vyracare-infra-pipes-dot-net/pull/20) prepara configuração opcional de cabeçalhos no módulo compartilhado; a revisão mais recente preserva o padrão das demais APIs e requer revisão. Seu [CI 48351035141](https://github.com/vyracare/vyracare-infra-pipes-dot-net/actions/runs/48351035141) passou sem implantação.

Antes da promoção, falta validar a topologia e a capacidade transacional de cada ambiente, o comportamento perante falhas de confirmação, os clientes existentes, a persistência segura da chave na interface, a observabilidade, o rollback e a transição para eliminar o caminho vulnerável. O ensaio pontual de concorrência não prova ausência de corridas. A sequência continua sendo dev, homologação e produção, com evidências em cada etapa. Na data desses ensaios nenhum dado ou ambiente real havia sido alterado; a situação posterior está registrada abaixo.


## Experimento de chave pendente no cliente

O [PR rascunho 13](https://github.com/vyracare/vyracare-app-finance-mfe/pull/13) propõe um armazenamento de uma operação pendente por usuário e empresa. Mesma operação reutiliza a chave; conteúdo divergente é recusado até a resolução da operação anterior. O ensaio Node local e o [CI 48367259739](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/48367259739) passaram com locks simulados, oito chamadas concorrentes, retomada, conflito, isolamento e erros de armazenamento.

O código não está conectado ao formulário nem à API; a publicação posterior está registrada abaixo. Faltam revisão de privacidade, tipagem e build Angular, testes com Web Locks e armazenamento reais no navegador e WebView, falha de rede e reinício, além de uma experiência acessível para resolver operações incertas. Um hash não anonimiza dados. Essa proposta exige também CORS, suporte transacional e validação nos ambientes; não habilitar a solução até que o fluxo completo seja comprovado.


O experimento do cliente passou também em Chromium com Web Locks e localStorage reais: oito abas compartilharam a chave, uma recarga e o reinício de um perfil isolado preservaram a operação, conteúdo diferente foi recusado e a conclusão permitiu uma nova chave. O [CI 48368790401](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/48368790401) passou com o ensaio em Linux; a verificação TypeScript estrita também passou localmente. Os dados e o perfil eram sintéticos e temporários. O ensaio não valida WebView Android, chamadas HTTP, falha de confirmação, recuperação do conteúdo original ou integração do formulário. Em particular, como o conteúdo não é guardado, ainda é necessário definir uma recuperação utilizável para quem não conseguir reproduzi-lo. Nenhum ambiente foi alterado pelo experimento.


O [CI 48369150354](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/48369150354), commit `359379d`, passou a checagem TypeScript 6 estrita e repetiu os ensaios Node e Chromium com reinício de perfil. A execução anterior identificou um comando incompatível com a presença de `tsconfig.json`; o novo comando isolado usa `--ignoreConfig`. Isso não substitui o build Angular completo nem altera os critérios pendentes acima.


## Recuperação de operação concluída

O [PR experimental da API](https://github.com/vyracare/vyracare-api-finance/pull/10), commit `8ed9809`, acrescenta consulta ao recibo por chave, restrita à permissão financeira de gestão e ao tenant. Ela retorna o resultado originalmente registrado com `Cache-Control: no-store`. O [CI 48370952863](https://github.com/vyracare/vyracare-api-finance/actions/runs/48370952863) passou com Mongo descartável, incluindo recuperação, chave inválida, acesso anônimo, papel sem permissão e isolamento por empresa. Localmente, 13 testes passaram e três de integração Mongo foram ignorados por ausência da base local.

O [PR experimental posterior do cliente](https://github.com/vyracare/vyracare-app-finance-mfe/pull/15), retomando o commit `5dd4a2c`, permite obter a chave pendente sem reconstruir os dados originais; os testes locais Node e Chromium passaram. **Uma resposta 404 não prova que a operação falhou**, pois uma requisição anterior ainda pode ser confirmada: o cliente não deve descartar a chave ou criar outra automaticamente por causa dessa resposta. Os protótipos ainda não estão conectados entre si ou ao formulário. Faltam testes integrados com falhas de confirmação e tratamento de recuperação para resultado incerto, build Angular, WebView, topologia real, CORS e rollout. A situação posterior da implantação está registrada abaixo.


## Situação após integração em desenvolvimento

Os PRs experimentais da [API 10](https://github.com/vyracare/vyracare-api-finance/pull/10) e do [cliente 13](https://github.com/vyracare/vyracare-app-finance-mfe/pull/13) foram integrados a `develop`; suas esteiras publicaram em dev ([API](https://github.com/vyracare/vyracare-api-finance/actions/runs/48371654021), [cliente](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/48370474030)). A função financeira dev está ativa e `/health` respondeu HTTP 200, sem teste autenticado ou validação da topologia Mongo. Não há evidência nesta etapa de implantação dos incrementos em homologação ou produção.

O formulário continua sem usar a chave e o caminho legado sem transação continua sujeito a gravação parcial. O merge do cliente incorporou `359379d`, anterior à recuperação `5dd4a2c`; esta foi reaplicada sobre a nova base no [PR 15](https://github.com/vyracare/vyracare-app-finance-mfe/pull/15), posteriormente integrado a develop. Os testes Node e Chromium passaram localmente e no [CI 48382624301](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/48382624301). A API com chave permanece sujeita à validação de CORS, Mongo real e falhas de confirmação antes de qualquer ativação no cliente ou promoção coordenada.


O [PR experimental 15](https://github.com/vyracare/vyracare-app-finance-mfe/pull/15), commit `ff256e3`, acrescenta um coordenador sem integração com Angular ou API. Em testes com transporte simulado, uma resposta perdida é reconciliada pela consulta sem nova criação; 404, erro de autorização ou recibo inválido preservam a chave. Se o servidor confirma a criação, mas a limpeza local falha, o resultado continua informado como confirmado com limpeza pendente. O [CI 48383066679](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/48383066679) passou com TypeScript, testes Node e Chromium. O ensaio não usa HTTP real ou Mongo nem demonstra o tratamento de confirmação desconhecida. Persistem os critérios de integração, privacidade, WebView e rollout já descritos.


## Transporte HTTP experimental

O [PR 15](https://github.com/vyracare/vyracare-app-finance-mfe/pull/15) foi integrado e o [CI de publicação em dev 48383659915](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/48383659915) passou; o coordenador não está conectado ao formulário. O [PR 18](https://github.com/vyracare/vyracare-app-finance-mfe/pull/18), integrado a develop, acrescenta adaptador HTTP opt-in: usa a mesma chave e JSON na criação, consulta o recibo, trata apenas 404 como indefinido e propaga outros erros. Um teste Angular com HTTP simulado recupera uma criação após resposta perdida sem enviar outro POST. O build Angular development e os 27 testes Jest passaram localmente; isso não valida a API real ou o banco. O adaptador foi publicado em dev pela [esteira 48385765103](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/48385765103), mas ainda não estava conectado ao formulário.


O [CI 48384390044](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/48384390044) do primeiro PR não executou build ou testes: a chamada OIDC foi negada porque o papel de CI permite branches `feat/*`, `fix/*`, `feature/*` e `release/*`, não o contexto `pull_request`. A validação foi movida para a branch `feature/invoice-http-validation`, já abrangida pela política existente, sem alteração de IAM; o PR anterior foi encerrado e substituído pelo [PR rascunho 18](https://github.com/vyracare/vyracare-app-finance-mfe/pull/18). O [novo CI 48385124469](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/48385124469) passou no build e nos testes Angular; não houve publicação.


## Formulário com ativação controlada

O [PR 20](https://github.com/vyracare/vyracare-app-finance-mfe/pull/20), commit `929bdf6`, prepara integração do formulário com a operação segura, com `invoiceSafeCreation: false` em todos os ambientes. Com a opção ligada em testes, a interface mantém operação pendente em resposta perdida, resultado desconhecido ou conflito; indisponibilidade de contexto ou armazenamento bloqueia o fluxo seguro sem retorno automático ao legado. Os 32 testes Jest locais e builds Angular development e dev passaram. A [esteira do PR 48386572050](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/48386572050) passou no build e nos testes.

O PR foi integrado a develop e publicado em dev pela [esteira 48387537300](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/48387537300). A opção permanece desligada; o caminho legado permanece vulnerável. Antes de ativar, são necessários testes reais de CORS, transações e falhas de confirmação, autenticação e permissões, acessibilidade, privacidade, recuperação de casos sem recibo, Android WebView, observabilidade e rollback. O 404 não prova falha e não libera automaticamente a criação de outra operação.


## Ensaio local do formulário no navegador

O [PR 22](https://github.com/vyracare/vyracare-app-finance-mfe/pull/22), commit `e967345`, posteriormente integrado a develop, prepara um ensaio em cópia temporária do front, com opção segura ligada apenas nessa cópia, navegador em viewport móvel e servidor sintético no loopback; a rede externa é bloqueada. Ao interromper a resposta após uma confirmação simulada, o Chromium repetiu o POST sete vezes usando a mesma chave e conteúdo, enquanto o servidor simulado registrou uma operação. Após recarga, um 404 preservou a chave; uma consulta posterior recuperou o recibo sem novo POST. A execução local passou e a cópia temporária foi removida. O número de tentativas não é garantido em outros navegadores ou redes.

O ensaio usa autenticação e servidor simulados: não valida AWS, CORS entre origens, Mongo real, concorrência real no servidor, confirmação transacional, WebView Android ou dados reais. A opção permanece desligada nos ambientes. A primeira esteira específica falhou antes do teste porque a instalação não usava `--legacy-peer-deps`; o comando foi alinhado à esteira oficial. O [CI 48388794054](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/48388794054), commit `49b02fc`, passou em Linux e também observou sete tentativas com uma operação simulada e duas consultas.


## Ensaio integrado em preparação

O [PR rascunho 24](https://github.com/vyracare/vyracare-app-finance-mfe/pull/24) prepara um teste em CI com Chromium, uma revisão fixa da API financeira, JWT sintético e MongoDB replica set descartável. O proxy de teste interrompe a resposta depois que a API retorna sucesso e consulta o recibo; a API é iniciada sem credenciais AWS e o navegador fica restrito ao loopback. O teste local com servidor simulado continua passando; o ensaio integrado passou no CI Linux, conforme evidência abaixo.

A primeira execução do CI integrado não iniciou o teste porque foi fornecido um token ausente para checkout; a API é pública e a segunda execução usa o token padrão. Não foram alteradas permissões de acesso ou ambientes reais. O ensaio não cobre CORS, AWS, WebView ou falha durante a confirmação transacional.


O [CI 48390380529](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/48390380529), commit `a991a72`, passou com a API financeira fixada em `cbcc0f8`, JWT sintético e MongoDB replica set descartável. O Chromium fez sete tentativas com a mesma chave e conteúdo após respostas interrompidas pelo proxy; a consulta autenticada ao banco via API encontrou **um** recebimento, e a consulta posterior recuperou o mesmo identificador. O primeiro 404 foi simulado pelo proxy para verificar que a chave permanece pendente. O resultado é limitado a esta execução sintética: não prova comportamento de todas as falhas de commit, topologia real, CORS, WebView ou dados de qualquer ambiente. O Mongo foi descartado ao término do job.


## Verificação somente leitura das bases e CORS — 09/12/2026

Usando a configuração protegida já associada a cada função financeira, uma consulta local somente leitura verificou dev, homologação e produção. Nos três casos, `hello` identificou replica set, sessões disponíveis, primário gravável e `maxWireVersion` 25. Em cada base, foi iniciada uma transação com `readConcern: snapshot`, feita uma busca por um identificador sintético fixo na coleção `invoices` e a transação foi cancelada. As três leituras e os três cancelamentos retornaram sem erro; nenhum documento foi criado, alterado ou removido. Credenciais e endereços da base não foram registrados.

Essa evidência **não comprova** permissão de escrita transacional, confirmação de uma transação de gravação, comportamento de falhas ou a execução pela função Lambda. Os testes de gravação existentes usam MongoDB descartável no CI, não essas bases. A consulta das configurações dos três API Gateways confirmou que nenhum inclui `idempotency-key` em `AllowHeaders`; o preflight real de dev respondeu 204, mas não permitiu o cabeçalho. O [PR de infraestrutura 20](https://github.com/vyracare/vyracare-infra-pipes-dot-net/pull/20) foi posteriormente integrado, conforme registro abaixo. A opção do formulário continua desligada; não ativar antes de validar o contrato completo, incluindo CORS e confirmação de gravação, sem expor dados reais.


O [PR de infraestrutura 20](https://github.com/vyracare/vyracare-infra-pipes-dot-net/pull/20), commit `f6e3830`, foi ajustado para aceitar cabeçalhos CORS extras por API, com lista vazia por padrão, em vez de adicionar `idempotency-key` a todas as APIs. Os três testes Terraform locais com providers simulados verificaram preservação dos cabeçalhos existentes, inclusão explícita e rejeição de valor inválido; `terraform validate` e actionlint passaram. O [CI 48393405414](https://github.com/vyracare/vyracare-infra-pipes-dot-net/actions/runs/48393405414) passou. A mudança não aplica Terraform, não configura a API financeira e não modifica os gateways; após a revisão serão necessárias alterações explícitas no chamador e validação sequencial de dev, homologação e produção.


O [PR de infraestrutura 20](https://github.com/vyracare/vyracare-infra-pipes-dot-net/pull/20) foi integrado a `main` no commit `6c1cc89`, com cabeçalhos adicionais desligados por padrão. O [PR 12 da API financeira](https://github.com/vyracare/vyracare-api-finance/pull/12), commit `1fbbe1b`, configura a inclusão explícita de `idempotency-key` nas esteiras de dev, homologação e produção. Actionlint passou localmente; o [CI da API](https://github.com/vyracare/vyracare-api-finance/actions/runs/48394003568) deve ser conferido. A alteração de infraestrutura integrada não aplicou mudanças aos gateways; o merge da API inicia o deploy em dev, onde o preflight deve ser validado antes da promoção.


O PR 12 foi integrado e o [deploy de dev 48394280959](https://github.com/vyracare/vyracare-api-finance/actions/runs/48394280959) passou. Após a publicação, o preflight do endpoint de recebimentos a partir da origem web dev retornou 204 e incluiu `idempotency-key`; `/health` respondeu 200. Essas consultas não exercitam login, gravação ou confirmação transacional. O [PR de release 13](https://github.com/vyracare/vyracare-api-finance/pull/13) foi integrado e iniciou a [esteira da revisão anterior 48394707217](https://github.com/vyracare/vyracare-api-finance/actions/runs/48394707217); a revisão após o merge foi validada separadamente abaixo. O formulário seguro permanece desligado.


A primeira execução de release `48394707217` usou o commit anterior criado com a branch e não adicionou o cabeçalho em homologação. A execução seguinte [48394857358](https://github.com/vyracare/vyracare-api-finance/actions/runs/48394857358), no commit de merge `37f23f1`, passou e publicou a revisão correta. Após ela, o preflight da origem de homologação retornou 204 e incluiu `idempotency-key`; `/health` respondeu 200. Essas verificações não exercitam login ou gravação. O [PR 14 de produção](https://github.com/vyracare/vyracare-api-finance/pull/14) foi integrado e iniciou a [esteira 48395598385](https://github.com/vyracare/vyracare-api-finance/actions/runs/48395598385), que posteriormente concluiu com sucesso. O formulário seguro permanece desligado.


Após a publicação em produção, o preflight do endpoint financeiro a partir da origem web de produção retornou 204 e incluiu `idempotency-key`; `/health` respondeu 200 e o alias `live` apontava para a versão 3 no momento da consulta. Assim, o cabeçalho foi verificado em dev, homologação e produção nessa ordem. Essas consultas não validam login, escrita transacional, confirmação após falha ou dados reais. A opção do formulário permanece desligada e o fluxo legado continua sujeito a parcelas incompletas; não ativá-la antes de completar os critérios de segurança e operação descritos nesta spec.


## Gravação transacional sintética em dev — 09/12/2026

Duas execuções locais acessaram a base de desenvolvimento com a configuração protegida da API, criaram duas coleções sintéticas novas com nomes aleatórios e verificaram: (1) cancelamento de uma transação que inseria recibo e duas parcelas, sem persistência desses documentos; (2) confirmação de outra transação entre as duas coleções, com `writeConcern: majority`, verificando um recibo e duas parcelas. Em ambas, a limpeza removeu somente as coleções recém-criadas, após conferir nome, UUID e ausência de documentos externos; consultas posteriores confirmaram a remoção. Nenhum documento preexistente foi alterado, e credenciais e conteúdo real não foram registrados.

O [PR rascunho 15](https://github.com/vyracare/vyracare-api-finance/pull/15) registra um diagnóstico reproduzível que exige opções explícitas e restringe conta, função e banco de desenvolvimento. O [CI de proteção 48396960214](https://github.com/vyracare/vyracare-api-finance/actions/runs/48396960214) passou verificando a recusa de execução sem as opções explícitas, sem conectar à AWS. O [CI padrão 48396960609](https://github.com/vyracare/vyracare-api-finance/actions/runs/48396960609) passou no build e testes da API. O ensaio real usou um cliente local e a credencial configurada para a base, não a função Lambda ou o formulário; não comprova idempotência na AWS, isolamento de tenants, falha de confirmação, CORS autenticado, WebView ou transações em homologação e produção. A opção segura permanece desligada.


## Lambda temporária com dados sintéticos em dev — 09/12/2026

Uma cópia temporária da versão `live` da Lambda financeira de dev foi criada após conferir o SHA-256 do pacote baixado. Ela reutilizou o papel de execução e a conexão configurados em dev, com chave JWT, usuário, tenant e recebimento sintéticos. Três invocações simultâneas com a mesma chave retornaram os mesmos três identificadores de parcelas; a consulta recuperou os mesmos IDs e outro tenant sintético recebeu 404. Os três documentos e o recibo sintéticos foram removidos em uma transação após conferir tenant, identificadores e descrição. A função temporária e seu grupo de logs foram removidos; consultas independentes não encontraram funções ou grupos de logs com o prefixo do ensaio.

Na primeira execução, o grupo de logs apareceu depois da primeira tentativa de limpeza: a função e os documentos sintéticos foram removidos, e o grupo foi removido e verificado separadamente. A rotina foi ajustada para aguardar o aparecimento tardio e, na segunda execução, informou sucesso do teste e limpeza confirmada. O [PR rascunho 17](https://github.com/vyracare/vyracare-api-finance/pull/17) registra o procedimento com execução explícita e restrição a dev; o [CI de proteção 48456504661](https://github.com/vyracare/vyracare-api-finance/actions/runs/48456504661) passou sem acessar a AWS e o [CI padrão 48456469738](https://github.com/vyracare/vyracare-api-finance/actions/runs/48456469738) passou no build e testes.

O teste invocou uma **cópia temporária**, não o alias implantado nem o API Gateway. Não usou credenciais de usuários reais, não validou o aplicativo ou WebView, e não induziu falha durante a confirmação Mongo. O teste tocou a base de dev apenas com registros sintéticos que foram removidos. A opção do formulário continua desligada; homologação e produção não receberam esse teste de escrita.


## Resposta incerta na confirmação — ensaio isolado

O [PR rascunho 18](https://github.com/vyracare/vyracare-api-finance/pull/18), commit `0651030`, injeta em um MongoDB replica set descartável e exclusivo uma resposta `UnknownTransactionCommitResult` no primeiro `commitTransaction`. O teste acompanha os comandos e exige pelo menos duas tentativas de confirmação; depois verifica os mesmos identificadores na repetição, um recibo e três parcelas. O [CI 48457408204](https://github.com/vyracare/vyracare-api-finance/actions/runs/48457408204) passou: o teste específico foi executado e aprovado, não ignorado. A opção de failpoint só é aceita com flag explícita e URI loopback dedicada; o Mongo é destruído ao final do job.

Esse failpoint injeta um erro antes da execução do comando; ele **não prova perda de resposta após um commit já confirmado**, nem cobre todas as falhas, a topologia AWS ou o WebView. A [documentação do MongoDB](https://www.mongodb.com/docs/manual/core/transactions-in-applications/) descreve a repetição de commit diante de resultado desconhecido. Nenhum ambiente real foi alterado neste ensaio; a opção segura continua desligada.


## Resposta perdida depois de commit confirmado — ensaio isolado

O [PR rascunho 20](https://github.com/vyracare/vyracare-api-finance/pull/20), commit `2e6c1ed`, adiciona um proxy de teste restrito ao loopback entre o driver e um MongoDB replica set descartável. Ao receber do servidor uma resposta de commit bem-sucedida, o proxy consulta o banco por conexão independente e exige observar um recibo e três parcelas antes de interromper a conexão sem entregar a resposta ao driver. O teste exige nova tentativa de commit e verifica os mesmos IDs, um recibo e três parcelas após repetição. O [CI 48458803371](https://github.com/vyracare/vyracare-api-finance/actions/runs/48458803371) passou com o teste específico executado e não ignorado; também passaram a suíte geral e o teste anterior de erro de commit.

O proxy está limitado a MongoDB descartável em loopback e ao protocolo sem compressão usado no ensaio. Isso não comprova redes reais, todas as falhas, AWS, API Gateway ou Android WebView. A compilação local passou, mas a política de aplicativos do Windows bloqueou o carregamento da DLL de testes; a execução ocorreu no CI Linux. Nenhum ambiente real foi alterado, e a opção segura continua desligada.


## API Gateway temporário com dados sintéticos em dev — 10/12/2026

Um HTTP API Gateway e uma cópia temporária da Lambda financeira de dev foram criados com chave JWT aleatória e tenant sintético. O preflight da origem sintética aceitou `authorization`, `content-type` e `idempotency-key`. Três POSTs simultâneos com a mesma chave retornaram as mesmas três parcelas; a consulta recuperou os mesmos identificadores e outro tenant sintético recebeu 404. O ensaio usou a base de dev, mas somente documentos do tenant sintético. Após conferir tenant, IDs e descrição, os três documentos e o recibo foram removidos em transação. O gateway, a Lambda e o grupo de logs temporários foram removidos; consultas independentes não encontraram recursos com o prefixo do ensaio.

Uma tentativa anterior de usar um banco separado recebeu erro de autorização na primeira listagem, antes de qualquer comando de criação ou gravação; uma nova consulta somente leitura confirmou a mesma restrição. A verificação independente não encontrou gateway ou Lambda temporários daquela tentativa. O [PR rascunho 22](https://github.com/vyracare/vyracare-api-finance/pull/22) registra o procedimento restrito a dev; o [CI de guardas 48467893129](https://github.com/vyracare/vyracare-api-finance/actions/runs/48467893129) passou sem acessar AWS, e o [CI padrão 48467888099](https://github.com/vyracare/vyracare-api-finance/actions/runs/48467888099) passou no build e testes. A revisão `12baa37` reforça a descoberta de recursos quando a criação tem resultado incerto, confirma o hash da função antes da exclusão e não declara limpeza de dados quando o escopo sintético não foi verificado.

O ensaio usou recursos temporários e JWT sintético: não validou os endpoints implantados, uma sessão de usuário real, navegador, WebView ou falha durante o commit. Nenhum registro preexistente foi alterado; a opção segura permanece desligada.


## Persist?ncia ap?s rein?cio e promo??o ? 10/12/2026

A execu??o [48392031749](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/48392031749), no commit `2ea82a55`, falhou uma vez no teste de rein?cio do Chromium: o registro pendente estava ausente ap?s reabrir o perfil persistente. Outras execu??es da mesma revis?o passaram e a segunda tentativa dessa execu??o tamb?m passou. Isso indica comportamento intermitente ainda sem causa comprovada; o novo sucesso n?o demonstra durabilidade em encerramentos abruptos, falhas do sistema ou WebView. Investigar a persist?ncia e validar recupera??o sem duplica??o antes de ativar a op??o segura.

O [PR 22 da API financeira](https://github.com/vyracare/vyracare-api-finance/pull/22), com o procedimento de ensaio sint?tico, foi integrado. O [PR 23](https://github.com/vyracare/vyracare-api-finance/pull/23) foi integrado ? release `c8123ef`; a [esteira de homologa??o](https://github.com/vyracare/vyracare-api-finance/actions/runs/48527557791) deve ser verificada pelo SHA dessa revis?o antes de qualquer promo??o subsequente. A presen?a da implementa??o n?o significa que o fluxo seguro esteja ativado.


## Repeti??o local e promo??o da API ? 10/12/2026

A esteira de homologa??o [48527557791](https://github.com/vyracare/vyracare-api-finance/actions/runs/48527557791), no SHA `c8123ef`, terminou com sucesso; o endpoint p?blico `/health` de homologa??o respondeu HTTP 200. Isso n?o comprova autentica??o, escrita ou recupera??o no navegador. O [PR 24](https://github.com/vyracare/vyracare-api-finance/pull/24) foi integrado a `main` no SHA `c309f40`; consultar a [esteira de produ??o 48529228507](https://github.com/vyracare/vyracare-api-finance/actions/runs/48529228507) antes de considerar a publica??o conclu?da.

O teste de armazenamento e rein?cio do navegador foi executado dez vezes no Windows com Chrome instalado e Node 24.15.0; as dez execu??es passaram. Os arquivos do teste e do armazenamento s?o id?nticos aos da revis?o `2ea82a55` que apresentou uma falha em CI Linux. O resultado n?o explica a falha intermitente nem comprova durabilidade ap?s encerramento abrupto, nem no WebView; a op??o segura continua desativada.

A [esteira de produ??o 48529228507](https://github.com/vyracare/vyracare-api-finance/actions/runs/48529228507), no SHA `c309f40`, terminou com sucesso, e o endpoint `/health` de produ??o respondeu HTTP 200. N?o foram exercitados sess?o autenticada ou lan?amentos reais.


## Experimento de persist?ncia transacional no navegador ? 10/12/2026

O [PR experimental 26](https://github.com/vyracare/vyracare-app-finance-mfe/pull/26), commit `9b3365a`, testa IndexedDB com transa??o solicitando `durability: strict`, confirma??o no evento `complete` e Web Locks para coordenar oito abas sint?ticas. O teste exige que todas reutilizem a mesma chave e que ela permane?a ap?s fechar e reabrir normalmente um perfil persistente. A execu??o local com Chrome no Windows passou. O [CI Linux](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/48531564448) deve ser consultado para o resultado.

Este ? apenas um ensaio isolado, sem integra??o ao formul?rio ou altera??o de ambiente. N?o demonstra a causa da falha anterior, disponibilidade do recurso no Android WebView, resist?ncia a interrup??o abrupta, limpeza do armazenamento ou garantia absoluta contra perda de dados. A alternativa precisa de valida??o e desenho de recupera??o antes de substituir o armazenamento existente ou habilitar o fluxo seguro.

No [CI 48531564448](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/48531564448), o novo teste IndexedDB passou no Chromium Linux, mas o job falhou porque o teste existente de localStorage observou a mesma chave em outra aba ap?s a conclus?o da opera??o. Essa segunda falha intermitente ocorre em ponto diferente da perda ap?s rein?cio e requer investiga??o; n?o est? demonstrado se a causa est? no navegador, no teste ou na implementa??o. O experimento n?o foi integrado ao fluxo de produ??o.


## Diagn?stico da remo??o entre abas ? 10/12/2026

O PR experimental 26 foi integrado a `develop` em `b328e5f`; cont?m apenas testes, sem ativar o fluxo financeiro. O [PR experimental 27](https://github.com/vyracare/vyracare-app-finance-mfe/pull/27), commit `53dd80b`, amplia o ensaio IndexedDB: depois de concluir uma opera??o em uma aba, oito abas criam e compartilham uma nova chave; ap?s rein?cio normal, recuperam essa nova opera??o. Tamb?m acrescenta ao teste anterior uma verifica??o expl?cita da visibilidade da remo??o do localStorage em ambas as abas, para ajudar a localizar eventual falha. Os dois testes passaram localmente no Windows e no [CI Linux 48543123289](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/48543123289). A falha anterior n?o se repetiu nessa execu??o.

Os testes n?o comprovam recupera??o ap?s perda abrupta, Android WebView ou integra??o com API. Nenhuma altera??o funcional foi feita e a op??o segura permanece desativada.


## Transa??o abortada no armazenamento experimental ? 10/12/2026

O PR 27 foi integrado a `develop` no commit `d697c99` e cont?m apenas testes. O [PR experimental 29](https://github.com/vyracare/vyracare-app-finance-mfe/pull/29), commit `7a347dc`, inclui uma tentativa de sobrescrever a chave pendente em transa??o IndexedDB explicitamente abortada. Em seguida, outra aba deve recuperar a chave original. O teste passou localmente no Chrome do Windows e no [CI Linux 48543668512](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/48543668512).

Uma transa??o explicitamente abortada n?o reproduz queda de energia, encerramento for?ado do processo, corrup??o ou limpeza do armazenamento. O experimento n?o foi integrado ao formul?rio, e o fluxo seguro continua desligado.


## Encerramento abrupto do navegador isolado ? 10/12/2026

O PR experimental 29 foi integrado a `develop` em `57d5d8f`. O [PR experimental 31](https://github.com/vyracare/vyracare-app-finance-mfe/pull/31), commit `3145c16`, cria um perfil Chromium tempor?rio, grava uma chave sint?tica em IndexedDB e aguarda a conclus?o da transa??o com `durability: strict`. Em seguida solicita ao processo isolado o comando `Browser.crash`, confirma o fechamento do contexto, reabre o mesmo perfil e verifica a chave. O ensaio passou localmente no Chrome em Windows e no [CI Linux 48544657285](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/48544657285).

A falha ? induzida ap?s confirma??o da transa??o. O ensaio n?o representa queda de energia, corrup??o ou limpeza de dados, nem interrup??o antes do commit, WebView Android ou fluxo real de API. N?o altera a aplica??o nem habilita o fluxo seguro.


## Adaptador IndexedDB experimental ? 10/12/2026

O PR experimental 31 foi integrado a `develop` em `e2dc579`. O [PR experimental 34](https://github.com/vyracare/vyracare-app-finance-mfe/pull/34), commit `f463962`, adapta o armazenamento existente para aceitar opera??es ass?ncronas e adiciona um adaptador IndexedDB que exige `durability: strict` para escrita e aguarda a conclus?o da transa??o. O teste com a implementa??o real verifica concorr?ncia de oito abas, rejei??o de conte?do diferente, conclus?o e nova opera??o. Localmente passaram esse teste, sete testes existentes e a verifica??o TypeScript. O [CI Linux 48545287476](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/48545287476) tamb?m passou.

O adaptador ainda n?o ? utilizado pelo formul?rio nem foi promovido. O desenho de migra??o das chaves pendentes em localStorage, testes ponta a ponta com a API e suporte no Android WebView permanecem pendentes; n?o ? seguro presumir que a troca de armazenamento preserve automaticamente uma opera??o anterior. A op??o continua desativada.


## C?pia experimental de pend?ncias legadas ? 10/12/2026

O PR experimental 34 foi integrado a `develop` em `6e3adf4`, mas o formul?rio ainda n?o usa o adaptador IndexedDB. O [PR experimental 35](https://github.com/vyracare/vyracare-app-finance-mfe/pull/35), commit `020666a`, prop?e copiar sob o mesmo Web Lock uma opera??o legada v?lida, confirmar a grava??o e manter a origem. A c?pia repetida ? idempotente; diverg?ncias, registros inv?lidos ou falhas de escrita e confirma??o interrompem o procedimento sem apagar a origem. Quatro testes sint?ticos e a verifica??o TypeScript passaram localmente e no [CI Linux 48545865501](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/48545865501).

A fun??o ainda n?o ? usada na aplica??o, nem os testes de c?pia usam IndexedDB real. Conservar a c?pia legada n?o resolve por si s? o acesso concorrente de uma vers?o antiga: uma aba antiga pode alterar somente o localStorage e divergir do novo armazenamento. ? necess?rio definir e testar uma estrat?gia de transi??o e recupera??o para clientes antigos, sem supor que o lock sozinho resolva o problema. O fluxo seguro continua desativado.


## C?pia legada com armazenamento real no navegador ? 10/12/2026

O PR experimental 35 foi integrado a `develop` em `481c7b8`; sua fun??o continua sem uso no formul?rio. O [PR experimental 37](https://github.com/vyracare/vyracare-app-finance-mfe/pull/37), commit `f7d147e`, usa o armazenamento real do navegador com dados sint?ticos: cria uma opera??o legada, executa oito c?pias concorrentes sob Web Locks, verifica uma grava??o e sete repeti??es, recupera a mesma chave dos dois armazenamentos ap?s reload e verifica que uma diverg?ncia posterior ? recusada quando a c?pia ? consultada novamente. O teste passou localmente no Chrome Windows e no [CI Linux 48546680121](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/48546680121).

O teste n?o garante que uma aba antiga deixe de enviar novos lan?amentos, nem valida a recupera??o com API ou WebView. A migra??o n?o est? integrada ao fluxo e n?o deve ser ativada enquanto a estrat?gia de coexist?ncia e recupera??o de clientes antigos n?o estiver definida e testada.


## Barreira experimental para clientes antigos ? 10/12/2026

O PR experimental 37 do MFE foi integrado em `develop`. O [PR experimental 25 da API](https://github.com/vyracare/vyracare-api-finance/pull/25), commit `54f5e33`, adiciona a op??o `Finance:RequireInvoiceClientV2`, desligada por padr?o. Se for habilitada no futuro, a cria??o de recebimentos exige cabe?alho de vers?o `2` e chave de idempot?ncia, recusando clientes sem a vers?o antes de gravar. A consulta de opera??es n?o foi alterada. Dez testes focados passaram localmente com SDK 10.0.301; o [CI isolado 48548047718](https://github.com/vyracare/vyracare-api-finance/actions/runs/48548047718), iniciado manualmente, passou na su?te e nos ensaios sint?ticos.

O cabe?alho ? apenas mecanismo de compatibilidade, n?o autentica??o ou autoriza??o e n?o comprova integridade do cliente. O MFE ainda n?o o envia, o CORS do API Gateway precisa permiti-lo e o comportamento de clientes antigos e de opera??es pendentes precisa ser validado ponta a ponta. Habilitar a op??o agora interromperia a cria??o para clientes atuais. N?o houve implanta??o nem ativa??o da barreira.

O restore local tamb?m emitiu NU1903 para `Microsoft.Bcl.Cryptography` 10.0.2, associado ao [GHSA-jhxf-6qff-p2jg](https://github.com/advisories/GHSA-jhxf-6qff-p2jg); o arquivo de depend?ncias resolvidas indica que `Microsoft.IdentityModel.Tokens` 8.19.2 a referencia. ? necess?rio avaliar atualiza??o compat?vel antes de concluir a revis?o. O aviso por si s? n?o comprova explorabilidade no sistema.


## Atualiza??o experimental do pacote criptogr?fico ? 10/12/2026

O [GHSA-jhxf-6qff-p2jg](https://github.com/advisories/GHSA-jhxf-6qff-p2jg) informa corre??o em `Microsoft.Bcl.Cryptography` 10.0.16 e tamb?m lista pacotes de runtime afetados. Na branch `fix/crypto-advisory-2026` da API financeira, commit `f0466e3`, uma refer?ncia direta fixa `Microsoft.Bcl.Cryptography` em 10.0.16. O restore resolveu essa vers?o e `dotnet list package --vulnerable --include-transitive` n?o encontrou pacotes vulner?veis na API com as fontes consultadas. Localmente, usando SDK 10.0.301 apenas no teste, passaram 23 testes; cinco testes que exigem infraestrutura foram ignorados. O [CI principal 48548911522](https://github.com/vyracare/vyracare-api-finance/actions/runs/48548911522) e o [ensaio com MongoDB descart?vel 48549018864](https://github.com/vyracare/vyracare-api-finance/actions/runs/48549018864) passaram. O [PR 27](https://github.com/vyracare/vyracare-api-finance/pull/27) foi integrado a develop em `0a1f8f3`; ? preciso conferir a [publica??o em dev 48549300547](https://github.com/vyracare/vyracare-api-finance/actions/runs/48549300547) e depois seguir a sequ?ncia de ambientes.

A corre??o do pacote n?o comprova a vers?o do runtime .NET gerenciado nas Lambdas. As outras cinco APIs tamb?m referenciam `Microsoft.AspNetCore.Authentication.JwtBearer` 10.0.15 em seus checkouts locais: ? necess?rio inspecionar suas depend?ncias resolvidas, corrigir onde aplic?vel e verificar o runtime em dev, homologa??o e produ??o, sem presumir que todos estejam afetados em execu??o.

A consulta de configura??o do alias `live` da API financeira em dev informa runtime `dotnet10` e uma vers?o de runtime identificada por ARN; essa informa??o isolada n?o identifica o patch .NET e n?o prova corre??o do runtime.


## Atualiza??o criptogr?fica nas demais APIs ? 10/12/2026

A [publica??o em dev 48549300547](https://github.com/vyracare/vyracare-api-finance/actions/runs/48549300547), no SHA `0a1f8f3`, passou e o `/health` financeiro respondeu HTTP 200. O PR 28 foi integrado ? release `0a97f4d`; conferir a [publica??o em homologa??o 48550294739](https://github.com/vyracare/vyracare-api-finance/actions/runs/48550294739) antes de produ??o. O health n?o comprova login nem opera??es financeiras.

Foram criadas branches isoladas `fix/crypto-advisory-2026` com refer?ncia direta a `Microsoft.Bcl.Cryptography` 10.0.16 em autentica??o (`0d96b3c`), clientes (`cb2edb5`), atendimentos (`2d45703`), empresas (`ad2b4ff`) e procedimentos (`4be40fe`). Todas compilaram localmente com SDK 10.0.301 e as auditorias NuGet locais n?o listaram pacotes vulner?veis. O executor local de autentica??o n?o descobriu testes; sua [esteira Linux 48550473888](https://github.com/vyracare/vyracare-api-authentication/actions/runs/48550473888) executou 42. Verificar tamb?m as esteiras de [clientes](https://github.com/vyracare/vyracare-api-client/actions/runs/48550631609), [atendimentos](https://github.com/vyracare/vyracare-api-appointments/actions/runs/48550626530), [empresas](https://github.com/vyracare/vyracare-api-tenancy/actions/runs/48550626432) e [procedimentos](https://github.com/vyracare/vyracare-api-proceedings/actions/runs/48550627731) antes de integrar. Essas branches n?o comprovam publica??o.

A vers?o efetiva de patch do runtime gerenciado AWS segue sem comprova??o; corrigir a depend?ncia NuGet n?o comprova a corre??o dos componentes de runtime listados no advisory.

A esteira de homologa??o financeira `48550294739` passou no SHA `0a97f4d` e `/health` respondeu 200. O [PR 29](https://github.com/vyracare/vyracare-api-finance/pull/29) foi integrado a `main` em `b98163a`; conferir a [publica??o de produ??o 48550980386](https://github.com/vyracare/vyracare-api-finance/actions/runs/48550980386).

As esteiras das cinco branches de corre??o passaram. Os PRs de autentica??o [96](https://github.com/vyracare/vyracare-api-authentication/pull/96), atendimentos [10](https://github.com/vyracare/vyracare-api-appointments/pull/10) e empresas [11](https://github.com/vyracare/vyracare-api-tenancy/pull/11) foram integrados; verificar as publica??es em dev [autentica??o](https://github.com/vyracare/vyracare-api-authentication/actions/runs/48550887875), [atendimentos](https://github.com/vyracare/vyracare-api-appointments/actions/runs/48550888057) e [empresas](https://github.com/vyracare/vyracare-api-tenancy/actions/runs/48550957830). Os PRs de [clientes 44](https://github.com/vyracare/vyracare-api-client/pull/44) e [procedimentos 36](https://github.com/vyracare/vyracare-api-proceedings/pull/36) aguardam revis?o independente exigida pelo GitHub. As demais promo??es e valida??es funcionais seguem pendentes.


## Promo??o das corre??es criptogr?ficas ? 10/12/2026

A [publica??o financeira em produ??o 48550980386](https://github.com/vyracare/vyracare-api-finance/actions/runs/48550980386), SHA `b98163a`, passou e `/health` respondeu HTTP 200. As publica??es em dev de autentica??o `435565bb`, atendimentos `0e4f93f2` e empresas `f9462c20` passaram. Foram integradas suas releases para homologa??o: [autentica??o 48551749838](https://github.com/vyracare/vyracare-api-authentication/actions/runs/48551749838), SHA `a10c478d`; [atendimentos 48551746826](https://github.com/vyracare/vyracare-api-appointments/actions/runs/48551746826), SHA `3f4706d2`; e [empresas 48551746665](https://github.com/vyracare/vyracare-api-tenancy/actions/runs/48551746665), SHA `da7d3bf7`. Conferir conclus?o e eventual concorr?ncia com execu??es anteriores antes de prosseguir.

Os PRs de clientes 44 e procedimentos 36 foram integrados, e as publica??es em dev [clientes 48551531394](https://github.com/vyracare/vyracare-api-client/actions/runs/48551531394), SHA `78166406`, e [procedimentos 48551587928](https://github.com/vyracare/vyracare-api-proceedings/actions/runs/48551587928), SHA `f7a92b3a`, precisam ser conferidas antes da promo??o. O health e o sucesso de esteira n?o substituem testes autenticados, nem demonstram qual patch de runtime AWS est? em execu??o.


As publica??es de clientes `78166406` e procedimentos `f7a92b3a` em dev passaram, e seus endpoints `/health` responderam 200. Seus PRs de release foram integrados: acompanhar homologa??o de [clientes 48552201766](https://github.com/vyracare/vyracare-api-client/actions/runs/48552201766), SHA `bfba1953`, e [procedimentos 48552288861](https://github.com/vyracare/vyracare-api-proceedings/actions/runs/48552288861), SHA `0856665d`. As cinco esteiras de homologa??o das APIs n?o financeiras estavam pendentes na ?ltima consulta; sucesso de execu??o anterior da mesma branch n?o substitui a confirma??o do SHA posterior.


As revis?es de homologa??o de atendimentos `3f4706d2`, empresas `da7d3bf7` e autentica??o `a10c478d` passaram nas respectivas esteiras. O `/health` de atendimentos respondeu 200; autentica??o e empresas n?o apresentaram `/health` nos endere?os consultados, mas `swagger/v1/swagger.json` respondeu 200. Isso comprova disponibilidade desses endpoints, n?o fluxos autenticados. Os PRs para produ??o foram integrados; acompanhar [atendimentos 48552654806](https://github.com/vyracare/vyracare-api-appointments/actions/runs/48552654806), SHA `9852afe2`; [empresas 48552656373](https://github.com/vyracare/vyracare-api-tenancy/actions/runs/48552656373), SHA `aadb9600`; e [autentica??o 48552735217](https://github.com/vyracare/vyracare-api-authentication/actions/runs/48552735217), SHA `431edbc2`. Clientes e procedimentos ainda precisam concluir a homologa??o antes da promo??o.

A homologa??o de clientes `bfba1953` passou na [esteira 48552201766](https://github.com/vyracare/vyracare-api-client/actions/runs/48552201766), e `/health` respondeu 200. O [PR de produ??o 46](https://github.com/vyracare/vyracare-api-client/pull/46) exige revis?o independente no GitHub e n?o foi integrado.


## Publica??es e revis?o de procedimentos ? 10/12/2026

As esteiras de produ??o de autentica??o `431edbc2`, atendimentos `9852afe2` e empresas `aadb9600` passaram. Em produ??o, o `/health` de atendimentos e os documentos Swagger de autentica??o e empresas responderam HTTP 200; n?o foram testadas opera??es autenticadas.

A release de homologa??o de procedimentos `0856665d` passou na [esteira 48552288861](https://github.com/vyracare/vyracare-api-proceedings/actions/runs/48552288861) e seu `/health` respondeu 200. O [PR 38 para produ??o](https://github.com/vyracare/vyracare-api-proceedings/pull/38) exige revis?o independente. O PR 46 de clientes foi integrado a `main` em `10a48294`; acompanhar a [esteira de produ??o 48553478113](https://github.com/vyracare/vyracare-api-client/actions/runs/48553478113).

A [publica??o de clientes em produ??o 48553478113](https://github.com/vyracare/vyracare-api-client/actions/runs/48553478113) passou no SHA `10a48294`; o `/health` do endpoint publicado `4uh1kerr9a` respondeu 200. O checkout local antigo do MFE cont?m outro endere?o, mas o arquivo de configura??o em `main` remoto aponta para `4uh1kerr9a`; o funcionamento autenticado e o artefato efetivamente servido ainda n?o foram validados nesta consulta.

O CloudFront de produ??o do MFE de clientes aponta para o prefixo `green/20261208182226`. Na consulta dos arquivos JavaScript servidos por essa distribui??o, os arquivos `104.61a4c1ef8c234b77.js` e `181.6fc5f63dcacee12e.js` continham o endpoint de produ??o atual `4uh1kerr9a`. A inspe??o ? est?tica: n?o comprova navega??o autenticada, respostas de neg?cio ou aus?ncia de outros problemas.


## Runtime gerenciado observado e alerta de seguran?a ? 10/12/2026

A publica??o de procedimentos em produ??o [48554502356](https://github.com/vyracare/vyracare-api-proceedings/actions/runs/48554502356), SHA `81117892`, passou e o `/health` do endpoint informado pela esteira respondeu HTTP 200. Assim, as seis corre??es de depend?ncia foram publicadas nos tr?s ambientes; os testes autenticados seguem pendentes.

Uma fun??o Lambda tempor?ria, sem dados ou configura??es da aplica??o, foi criada com runtime gerenciado `dotnet10` e retornou `RuntimeInformation.FrameworkDescription` igual a `.NET 10.0.14`. Seu ARN de vers?o de runtime coincidia com o da vers?o ativa `live` financeira em dev. Consultas posteriores ?s vers?es referenciadas pelos aliases `live` das seis APIs em dev, homologa??o e produ??o encontraram o mesmo ARN de runtime nas 18 vers?es; as 18 estavam em modo de atualiza??o `Auto`. A fun??o tempor?ria e seu grupo de logs foram removidos e consultas independentes n?o encontraram recursos com o prefixo da sondagem. Trata-se de uma observa??o pontual: a AWS pode atualizar o runtime posteriormente.

O [GHSA-jhxf-6qff-p2jg](https://github.com/advisories/GHSA-jhxf-6qff-p2jg) lista runtimes .NET 10 at? 10.0.15 como afetados e aponta 10.0.16 como corrigido. Ter instalado o pacote `Microsoft.Bcl.Cryptography` 10.0.16 n?o demonstra corre??o do runtime. A coincid?ncia dos ARNs ? evid?ncia de que as vers?es consultadas usavam a mesma vers?o de runtime da sondagem; n?o prova explorabilidade dos endpoints. **N?o declarar o alerta totalmente corrigido.** Avaliar e testar alternativa de runtime corrigido e rollback, ou verificar disponibiliza??o e propaga??o da corre??o gerenciada pela AWS; repetir a medi??o antes de concluir. A [documenta??o AWS](https://docs.aws.amazon.com/lambda/latest/dg/runtimes-update.html) descreve o modo autom?tico e os identificadores de vers?o de runtime.


## Sondagem isolada com runtime corrigido ? 10/12/2026

Foi compilado um programa m?nimo sem dados de neg?cio para `linux-x64`, self-contained, com `Microsoft.NETCore.App` 10.0.16 e `Amazon.Lambda.RuntimeSupport`, e publicado como fun??o tempor?ria `provided.al2023`. A invoca??o sint?tica retornou `.NET 10.0.16`. A fun??o e seu grupo de logs foram removidos; consultas independentes n?o encontraram recursos com o prefixo tempor?rio. Nenhuma API ou base existente foi alterada.

O programa usou globaliza??o invariante apenas para esta sondagem. A prova n?o valida cultura brasileira, ICU, APIs reais, JWT, MongoDB, API Gateway, desempenho, observabilidade, empacotamento de produ??o ou revers?o. Uma implanta??o self-contained exige manuten??o e atualiza??o pr?prias do runtime, conforme a [documenta??o AWS](https://docs.aws.amazon.com/lambda/latest/dg/runtimes-update.html). Antes de mudar qualquer API, preparar piloto versionado com globaliza??o adequada, testes de contrato e isolamento, observabilidade e rollback, e comparar com a disponibilidade de uma atualiza??o gerenciada AWS. A sondagem n?o altera o achado anterior sobre runtime gerenciado 10.0.14.


## Piloto da API de procedimentos no runtime corrigido ? 10/12/2026

O [PR experimental 39](https://github.com/vyracare/vyracare-api-proceedings/pull/39), commit `6ddbc76`, prepara um teste isolado da API de procedimentos com publica??o self-contained `linux-x64`. A publica??o local declarou `Microsoft.NETCore.App` e `Microsoft.AspNetCore.App` 10.0.16, sem habilitar globaliza??o invariante. A [esteira experimental 48556849319](https://github.com/vyracare/vyracare-api-proceedings/actions/runs/48556849319) passou ap?s verificar esse manifesto, executar testes e testar a API com JWT e Mongo sint?ticos, vinte cria??es simult?neas e isolamento entre duas empresas. N?o h? implanta??o na esteira.

Esse piloto usa Kestrel em cont?iner isolado; n?o comprova a execu??o da API em Lambda, empacotamento e distribui??o de ICU para Lambda, fluxo de produ??o, persist?ncia financeira nem rollback. A vers?o gerenciada AWS observada anteriormente permanece pendente de corre??o.


## Pacote experimental Lambda com ICU ? 10/12/2026

O PR 39 foi integrado a `develop` no SHA `cb3414b`. O [PR experimental 40](https://github.com/vyracare/vyracare-api-proceedings/pull/40), commit `380c177`, prepara uma esteira sem deploy para publicar a API self-contained em .NET/ASP.NET Core 10.0.16, construir imagem Lambda com ICU, executar um smoke sint?tico no emulador e gerar ZIP tempor?rio com configura??o sint?tica, bibliotecas ICU e bootstrap execut?vel. A [esteira Linux 48557616683](https://github.com/vyracare/vyracare-api-proceedings/actions/runs/48557616683) passou, incluindo o smoke no emulador e a gera??o do ZIP. O artefato baixado foi comparado ao SHA-256 do CI; a configura??o ? sint?tica, o bootstrap tem permiss?o 0755 e o tamanho descompactado ? 158.227.608 bytes. O Docker local estava indispon?vel.

A imagem usada no emulador tem ICU instalado no sistema; esse teste, mesmo se passar, n?o comprova que o ZIP extra?do funcionar? com ICU local no ambiente real. N?o h? implanta??o de API, acesso a dados reais ou teste de rollback nessa etapa.

A tentativa de executar o ZIP em Lambda tempor?ria com bucket tempor?rio foi rejeitada antes da execu??o pela revis?o autom?tica do comando, com a mensagem `blocked by policy` e sem motivo adicional. Nenhum recurso dessa tentativa foi criado. O teste AWS com ZIP e a valida??o de revers?o permanecem pendentes.


## Valida??o do ZIP extra?do com ICU local ? 10/12/2026

O PR experimental 40 foi integrado a `develop` em `b00bdbd`. O [PR experimental 42](https://github.com/vyracare/vyracare-api-proceedings/pull/42), commit `449fd61`, amplia a esteira para extrair o ZIP sint?tico e executar a API no emulador em imagem Lambda base, exigindo aus?ncia de ICU de sistema e configurando o ICU inclu?do no pacote. O smoke cobre autoriza??o, isolamento, valida??o, valores decimais e datas com Mongo e JWT sint?ticos. A [esteira Linux 48558717146](https://github.com/vyracare/vyracare-api-proceedings/actions/runs/48558717146) passou: o ZIP extra?do executou no emulador com ICU local e o smoke sint?tico concluiu com sucesso.

N?o h? deploy nem uso de dados reais. Mesmo com sucesso, o teste em emulador n?o substitui Lambda AWS, verifica??o dos bin?rios em ambiente real, observabilidade, carga ou rollback. A tentativa AWS anterior foi rejeitada pela revis?o autom?tica do comando e permanece pendente.


## Compatibilidade de dados em revers?o sint?tica ? 10/12/2026

O PR experimental 42 foi integrado a `develop` em `64b6595`. O [PR experimental 43](https://github.com/vyracare/vyracare-api-proceedings/pull/43), commit `41d5cae`, prepara duas APIs de procedimentos self-contained em cont?ineres locais isolados, com runtimes 10.0.14 e 10.0.16 e Mongo descart?vel. O smoke deve criar registro sint?tico na vers?o anterior, ler e criar na corrigida, verificar a leitura das duas grava??es ao retornar ? vers?o anterior e testar isolamento de outra empresa. Consultar a [esteira 48559811812](https://github.com/vyracare/vyracare-api-proceedings/actions/runs/48559811812). O runtime antigo ? usado exclusivamente no experimento isolado.

Isso n?o testa alias Lambda, revers?o de implanta??o AWS, transa??es financeiras ou dados reais. A consulta do alias ativo financeiro em dev ainda retornava o mesmo ARN de runtime gerenciado observado na sondagem 10.0.14; n?o foi realizada uma nova sondagem da vers?o naquela consulta. A tentativa anterior de Lambda AWS tempor?ria foi rejeitada pela revis?o autom?tica do comando e continua pendente.


O primeiro [CI 48559811812](https://github.com/vyracare/vyracare-api-proceedings/actions/runs/48559811812) falhou antes do smoke: o cliente no host n?o conseguiu acessar cont?ineres em rede Docker interna. O commit `574333b` do PR 43 move o cliente para dentro da rede sint?tica, sem publicar portas no host nem permitir sa?da externa; o [CI 48560314779](https://github.com/vyracare/vyracare-api-proceedings/actions/runs/48560314779) passou e registrou sucesso nas leituras, grava??es e isolamento sint?ticos. A falha anterior n?o demonstra incompatibilidade das APIs ou sucesso de rollback.

O uso da vers?o 10.0.14 restringiu-se ao cont?iner de teste e n?o ? uma recomenda??o de retorno a um runtime afetado em produ??o. O resultado n?o cobre Lambda real ou alias.


## Patch de seguran?a do piloto .NET 11 ? 10/12/2026

A [Microsoft](https://github.com/dotnet/core/blob/main/release-notes/11.0/README.md) publicou o runtime 11.0.1; o 11.0.0 integra a faixa afetada pelo [GHSA-jhxf-6qff-p2jg](https://github.com/advisories/GHSA-jhxf-6qff-p2jg). O [PR experimental 45](https://github.com/vyracare/vyracare-api-proceedings/pull/45), sobre a branch piloto .NET 11, atualiza SDK para 11.0.101, JwtBearer e Bcl.Cryptography para 11.0.1 e exige pelo menos 11.0.1 no validador do ZIP. Localmente, 22 testes Python foram executados, um ignorado. A [esteira isolada 48561348527](https://github.com/vyracare/vyracare-api-proceedings/actions/runs/48561348527) deve ser conferida.

A altera??o ainda n?o est? no piloto principal ou nos ambientes. A esteira gen?rica reutiliz?vel e os outros pilotos .NET 11 ainda precisam ser atualizados e validados; n?o presumir que todos usem o patch corrigido. O ensaio AWS da API com runtime pr?prio e o rollback operacional permanecem pendentes.


O [CI 48561348527](https://github.com/vyracare/vyracare-api-proceedings/actions/runs/48561348527) passou a auditoria NuGet e testes, mas bloqueou a imagem experimental por `CVE-2026-136270` no glibc da release Amazon Linux fixada. O [aviso AWS ALAS2023-2026-3597](https://alas.aws.amazon.com/AL2023/ALAS2023-2026-3597.html) aponta corre??o na release `2023.12.20261209`; o commit `ed21a59` atualiza essa release na imagem do piloto e a [esteira 48561730631](https://github.com/vyracare/vyracare-api-proceedings/actions/runs/48561730631) passou, incluindo a varredura e os ensaios sint?ticos. A atualiza??o da imagem de constru??o n?o comprova a vers?o do sistema operacional do runtime gerenciado AWS nem corrige os ambientes existentes.

O [PR experimental 47](https://github.com/vyracare/vyracare-api-proceedings/pull/47), commit `dbc7924`, aplica a mesma atualiza??o da release de constru??o ao piloto .NET 10 e adiciona varredura de imagem para achados altos ou cr?ticos. O [CI 48561898106](https://github.com/vyracare/vyracare-api-proceedings/actions/runs/48561898106) passou com a varredura e os ensaios sint?ticos. Trata-se da imagem experimental de constru??o, n?o de atualiza??o do runtime gerenciado AWS.

Em consulta aos PRs experimentais de clientes 43, atendimentos 9 e financeiro 9, os respectivos arquivos `global.json` ainda solicitavam SDK `11.0.100`. Devem ser atualizados e testados com o patch corrigido antes de qualquer promo??o; essa leitura n?o estabelece qual vers?o foi executada em um CI anterior.


## Atualiza??o dos demais pilotos .NET 11 ? 10/12/2026

O [PR experimental 21 da infraestrutura](https://github.com/vyracare/vyracare-infra-pipes-dot-net/pull/21), SHA `e0075f2`, atualiza a esteira sint?tica para SDK 11.0.101 e a imagem de constru??o para a release Amazon Linux com corre??o do glibc; o validador rejeita frameworks abaixo de 11.0.1. Localmente foram executados 12 testes Python, com tr?s ignorados no Windows. A branch n?o altera a esteira principal nem faz deploy.

Os PRs experimentais [clientes 47](https://github.com/vyracare/vyracare-api-client/pull/47), commit `74b1a52`, [atendimentos 13](https://github.com/vyracare/vyracare-api-appointments/pull/13), `9815a62`, e [financeiro 30](https://github.com/vyracare/vyracare-api-finance/pull/30), `5d6108d`, atualizam SDK e pacotes para 11.0.1 e chamam a revis?o exata `e0075f2` da infraestrutura experimental. As esteiras de [clientes 48564804107](https://github.com/vyracare/vyracare-api-client/actions/runs/48564804107), [atendimentos 48564804021](https://github.com/vyracare/vyracare-api-appointments/actions/runs/48564804021) e [financeiro 48564804187](https://github.com/vyracare/vyracare-api-finance/actions/runs/48564804187) passaram, incluindo pacotes sint?ticos, testes das APIs e prova transacional financeira. N?o h? deploy nessas esteiras.

Os PRs visam branches piloto, n?o `develop`; a integra??o das altera??es, valida??o AWS e promo??o continuam pendentes. A revis?o exata da infraestrutura experimental precisa ser mantida coerente com os chamadores.

Os PRs experimentais da infraestrutura 21, clientes 47, atendimentos 13 e financeiro 30 foram integrados ?s suas branches piloto, respectivamente em `181afbb0`, `6c92007e`, `dfe60487` e `67186bfc`. As execu??es dos commits integrados passaram: [clientes 48565195383](https://github.com/vyracare/vyracare-api-client/actions/runs/48565195383), [atendimentos 48565197868](https://github.com/vyracare/vyracare-api-appointments/actions/runs/48565197868) e [financeiro 48565199134](https://github.com/vyracare/vyracare-api-finance/actions/runs/48565199134). Elas n?o fazem deploy; a infraestrutura principal e os ambientes n?o foram atualizados por essas integra??es.

Na consulta dos PRs abertos de autentica??o e empresas, n?o foram encontrados pilotos .NET 11 identificados como tais. ? necess?rio conferir branches e planejar ou preparar esses pilotos antes de concluir as seis APIs.


## Pilotos .NET 11 de autentica??o e empresas ? 10/12/2026

Foram criados os PRs experimentais [autentica??o 99](https://github.com/vyracare/vyracare-api-authentication/pull/99) e [empresas 14](https://github.com/vyracare/vyracare-api-tenancy/pull/14). Ambos mudam apenas as branches piloto para `net11.0`, SDK 11.0.101 e pacotes corrigidos 11.0.1. Suas esteiras auditam depend?ncias, executam testes, geram pacote sint?tico pela infraestrutura experimental `e0075f2` e verificam respostas HTTP de autoriza??o usando chave e banco Mongo descart?veis. No piloto de empresas, o teste inclui recusa de acesso entre empresas e de papel sem privil?gio.

Os commits posteriores `866d6f6` (autentica??o) e `661d26e` (empresas) incluem Mongo descart?vel para o startup da aplica??o; conferir as execu??es correspondentes a esses SHAs, n?o apenas as primeiras execu??es. As esteiras n?o fazem deploy. Os testes HTTP s?o limitados a rejei??es e n?o comprovam login, provisionamento, convites completos ou funcionamento em Lambda.

A [esteira de autentica??o 48621238392](https://github.com/vyracare/vyracare-api-authentication/actions/runs/48621238392), SHA `866d6f6`, passou. A [esteira de empresas 48621237317](https://github.com/vyracare/vyracare-api-tenancy/actions/runs/48621237317), SHA `661d26e`, gerou o pacote mas falhou no smoke: o perfil de lan?amento iniciou a API na porta 5006 em vez da porta isolada 51906. Os commits `f3cbe18` e `94008a0` desativam o perfil de lan?amento nos testes dos respectivos pilotos; os novos runs [autentica??o 48621776771](https://github.com/vyracare/vyracare-api-authentication/actions/runs/48621776771) e [empresas 48621775386](https://github.com/vyracare/vyracare-api-tenancy/actions/runs/48621775386) passaram, incluindo o smoke HTTP e o pacote sint?tico. A falha de porta n?o prova comportamento incorreto da API.


## Prote??o do ambiente ap?s integra??o prematura ? 10/12/2026

Os PRs piloto .NET 11 de autentica??o 99 e empresas 14 foram integrados a `develop`, disparando as publica??es autom?ticas de dev [48622274757](https://github.com/vyracare/vyracare-api-authentication/actions/runs/48622274757) e [48622311997](https://github.com/vyracare/vyracare-api-tenancy/actions/runs/48622311997). Ambas foram canceladas na compila??o/publica??o do pacote, antes da implanta??o. Consultas aos aliases `live` de dev encontraram autentica??o na vers?o 24 e empresas na vers?o 5, ativas com runtime `dotnet10`, iguais ?s vers?es consultadas anteriormente. N?o foi executado teste autenticado nessa verifica??o.

Para restaurar `develop` ao conte?do anterior, foram criadas as branches de revers?o `fix/restore-dotnet10-develop`: autentica??o `dcf764b` e empresas `1056fe0`. As compara??es de conte?do com os respectivos commits anteriores `435565b` e `f9462c2` n?o apresentaram diferen?as. Acompanhar os CIs [autentica??o 48622556580](https://github.com/vyracare/vyracare-api-authentication/actions/runs/48622556580) e [empresas 48622556698](https://github.com/vyracare/vyracare-api-tenancy/actions/runs/48622556698) e seus PRs antes de considerar `develop` restaurado. As branches piloto preservam o trabalho, mas n?o devem ser integradas a `develop` at? a esteira e runtime de implanta??o .NET 11 estarem prontos e validados.


As branches de restaura??o passaram nas esteiras e foram integradas pelos PRs [autentica??o 100](https://github.com/vyracare/vyracare-api-authentication/pull/100), merge `fda656e1`, e [empresas 15](https://github.com/vyracare/vyracare-api-tenancy/pull/15), merge `b7f60870`. As publica??es corretivas em dev s?o [autentica??o 48622860514](https://github.com/vyracare/vyracare-api-authentication/actions/runs/48622860514) e [empresas 48622866898](https://github.com/vyracare/vyracare-api-tenancy/actions/runs/48622866898); ambas conclu?ram com sucesso. Os aliases de dev estavam ativos em `dotnet10`, vers?es 25 e 6, respectivamente, e os documentos Swagger responderam HTTP 200; n?o houve teste de login ou de neg?cio.

O [PR 22 da infraestrutura](https://github.com/vyracare/vyracare-infra-pipes-dot-net/pull/22), merge `df93b7a`, adiciona aos CDs de autentica??o e gen?rico uma verifica??o do `runtimeconfig` publicado antes de executar Terraform. Ela exige `net10.0`, pacote framework-dependent e frameworks .NET/ASP.NET Core 10, recusando pacotes incompat?veis; quatro testes locais e a esteira do PR passaram. A trava ? para as pr?ximas execu??es que utilizem os workflows compartilhados atualizados e ainda precisa ser observada em uma publica??o real. Ela n?o corrige o patch do runtime AWS e precisa ser ajustada intencionalmente quando o CD suportar .NET 11.


## Valida??o da trava com pacotes publicados ? 10/12/2026

O [PR 23 da infraestrutura](https://github.com/vyracare/vyracare-infra-pipes-dot-net/pull/23), commit `17bde8c`, adiciona ao CI um ensaio sem deploy que gera aplicativos sint?ticos e verifica a trava com pacotes publicados: aceita `net10.0` framework-dependent e recusa `net11.0` e `net10.0` self-contained. Os checks passaram e o PR foi integrado a `main` em `e1c13b8`. O teste n?o substitui execu??o da trava no CD real e n?o verifica o patch do runtime gerenciado.

A consulta do alias financeiro de dev continuou retornando o mesmo ARN de runtime da sondagem anterior que indicou .NET 10.0.14; n?o foi feita nova medi??o do patch, e a atualiza??o do runtime AWS permanece pendente.


## Fluxos sint?ticos de autentica??o e empresas em .NET 11 ? 10/12/2026

O [PR experimental 17 de empresas](https://github.com/vyracare/vyracare-api-tenancy/pull/17), commit `bcfbfc9`, adiciona ensaio HTTP usando Mongo descart?vel: rejei??o sem chave interna, provisionamento de duas empresas, owner, teste de 30 dias, repeti??o idempotente, v?nculo administrativo e isolamento de membros. A [esteira 48631737406](https://github.com/vyracare/vyracare-api-tenancy/actions/runs/48631737406) passou e registrou os resultados.

O [PR experimental 101 de autentica??o](https://github.com/vyracare/vyracare-api-authentication/pull/101), commit `9decbd3`, prepara teste HTTP de cadastro, claims de owner, duplicidade e login com Mongo descart?vel e servi?o de empresas **simulado** em loopback. A [esteira 48632062737](https://github.com/vyracare/vyracare-api-authentication/actions/runs/48632062737) passou e registrou o resultado do fluxo sint?tico. Esses PRs apontam para branches piloto e n?o executam deploy. O mock n?o comprova integra??o entre as APIs reais, e os testes n?o validam Lambda AWS ou ambientes.

Os PRs 101 e 17 foram integrados ?s branches experimentais em `819f5f5` e `3758ad1`, respectivamente; n?o foram integrados a `develop`. Os novos runs [autentica??o 48632391933](https://github.com/vyracare/vyracare-api-authentication/actions/runs/48632391933) e [empresas 48632391369](https://github.com/vyracare/vyracare-api-tenancy/actions/runs/48632391369) passaram. A publica??o para os ambientes continua condicionada ao runtime e CD compat?veis.


## Integra??o sint?tica das APIs de autentica??o e empresas ? 11/12/2026

O [PR experimental 102](https://github.com/vyracare/vyracare-api-authentication/pull/102), commit `2d8b741`, prepara um teste sem deploy com as APIs de autentica??o e empresas em .NET 11, usando a revis?o exata `3758ad17b6f8546432edd94d4dae66ca5fab14bf` do piloto de empresas, Mongo descart?vel, credenciais e contas sint?ticas e servi?os acess?veis apenas em loopback. O ensaio verifica dois cadastros, owner, per?odo de teste de 30 dias, login, duplicidade e rejei??o de convite entre empresas. A [esteira 48784709310](https://github.com/vyracare/vyracare-api-authentication/actions/runs/48784709310) passou e registrou o sucesso do fluxo integrado sint?tico.

A esteira usa configura??o substitu?da por valores sint?ticos e n?o faz deploy; a autentica??o entre servi?os usa chave sint?tica. O teste n?o comprova execu??o em Lambda AWS, frontend, Android, fluxos completos de convites ou rollback. O PR aponta para a branch piloto, n?o para `develop`.

O commit `6ffe644` acrescentou o gatilho para executar o teste integrado em atualiza??es da branch piloto. A [esteira 48784993034](https://github.com/vyracare/vyracare-api-authentication/actions/runs/48784993034) passou; o PR 102 foi integrado ? branch experimental em `6a27617c`. Os novos runs [integra??o 48785265240](https://github.com/vyracare/vyracare-api-authentication/actions/runs/48785265240) e [piloto 48785265961](https://github.com/vyracare/vyracare-api-authentication/actions/runs/48785265961) passaram. A revis?o de empresas permanece fixada por SHA e deve ser atualizada deliberadamente quando o piloto dela mudar.

## Convites no piloto integrado — 11/12/2026

O piloto de autenticação e tenancy em .NET 11 passou a exercitar, com MongoDB e contas sintéticas isoladas, a criação de convite, a rejeição de aceite por usuário com e-mail diferente, o aceite pelo destinatário, a rejeição de um segundo aceite e a conferência dos vínculos entre empresas. A execução [48786796891](https://github.com/vyracare/vyracare-api-authentication/actions/runs/48786796891) passou; o teste foi incorporado somente à branch experimental pelo [PR 103](https://github.com/vyracare/vyracare-api-authentication/pull/103), sem publicação nos ambientes.

Na análise estática do repositório de tenancy, o vínculo é inserido e o estado do convite é atualizado em operações separadas. Uma falha entre elas pode deixar o vínculo criado e o convite pendente; o tratamento de vínculo existente retorna sem atualizar o convite. Essa hipótese ainda não foi reproduzida e não há evidência de ocorrência em dados reais. Investigar com teste de falha em banco descartável e definir correção e estratégia de recuperação antes de considerar o fluxo resiliente.

### Investigação da falha parcial no aceite

A branch isolada `experiment/dotnet11-invitation-failure` da API de tenancy contém um teste de caracterização que simula uma falha depois da criação do vínculo e antes da persistência do aceite. O teste verifica o comportamento do handler na repetição: retorno de sucesso com convite ainda pendente. A simulação utiliza repositório falso e não prova falha no MongoDB nem ocorrência em ambientes reais. A execução é rastreada na [esteira 48788936378](https://github.com/vyracare/vyracare-api-tenancy/actions/runs/48788936378); consultar seu resultado antes de concluir a validação. A correção e testes com falhas e concorrência em banco real descartável continuam pendentes.

A execução 48788936378 terminou com sucesso: a simulação confirmou que, quando o repositório falso falha após criar o vínculo, o handler retorna sucesso na nova tentativa sem solicitar a atualização do convite. O teste caracteriza o comportamento atual, não corrige o problema nem reproduz uma falha real do MongoDB.

### Vínculo inativo e correção do aceite

O [PR experimental 18](https://github.com/vyracare/vyracare-api-tenancy/pull/18) acrescenta testes de caracterização para vínculos suspensos ou revogados: o handler atual retorna sucesso e deixa o convite pendente sem reativar o vínculo. A execução [48790064209](https://github.com/vyracare/vyracare-api-tenancy/actions/runs/48790064209) registra a validação; verificar o resultado antes de considerá-la concluída. Os testes descrevem comportamento indesejado e devem ser substituídos pelos testes da correção antes da integração. A solução deve preservar vínculos inativos, lidar com concorrência e revogação, e garantir consistência ou recuperação explícita das duas gravações. Transações exigem verificar suporte e configuração em cada ambiente; a arquitetura documenta MongoDB Atlas, mas a capacidade efetiva ainda não foi validada aqui. Não houve deploy ou alteração de dados.

A execução 48790064209 passou, confirmando os dois comportamentos no teste com repositório falso. Ela não valida transações, concorrência ou dados reais.

O conflito do PR experimental 18 foi resolvido no commit `3cd635d`, incorporando a base `experiment/dotnet11-tenancy` e preservando os testes de ciclo de vida e os gatilhos das branches experimentais. A [execução 48791065312](https://github.com/vyracare/vyracare-api-tenancy/actions/runs/48791065312) valida o merge; consultar o resultado. O PR permanece em rascunho: contém testes de caracterização de comportamento indesejado, não uma correção pronta para integração ou publicação.

### Rejeição de convite com vínculo inativo — 11/12/2026

O PR experimental 18 foi integrado à branch piloto de tenancy no commit `02013c0`, sem deploy. O [PR experimental 19](https://github.com/vyracare/vyracare-api-tenancy/pull/19), commit `5b92a9d`, altera o handler para recusar aceite quando o vínculo existente não estiver ativo, mantendo o convite pendente e sem reativar o vínculo; os testes de caracterização para suspenso e revogado foram atualizados para exigir rejeição. A [esteira 48792605477](https://github.com/vyracare/vyracare-api-tenancy/actions/runs/48792605477) valida o piloto; conferir seu resultado. O PR não corrige a gravação parcial nem testa concorrência, e não representa entrega em dev, homologação ou produção.

A esteira 48792605477 passou. O PR 19 foi integrado apenas à branch experimental em `49f181bc`; a recuperação de falha parcial e a concorrência continuam pendentes e a correção não foi promovida aos ambientes.

### Experimento de recuperação de convite — 11/12/2026

O [PR experimental 20](https://github.com/vyracare/vyracare-api-tenancy/pull/20) tenta recuperar uma gravação parcial: ao repetir um aceite cujo vínculo já está ativo, conclui o convite por atualização condicional que exige estado pendente, empresa correspondente e validade. O teste do handler simula falha antes da segunda gravação. O commit `8c7cfdd` acrescenta teste com MongoDB descartável para oito atualizações concorrentes e recusa de convites revogados ou expirados; a [esteira 48793765452](https://github.com/vyracare/vyracare-api-tenancy/actions/runs/48793765452) registra o resultado. Esses testes não comprovam atomicidade da primeira gravação, comportamento de revogação ou suspensão concorrente no fluxo completo, nem compatibilidade com as bases reais. O PR permanece em rascunho sem deploy e requer revisão antes de integração.

A esteira 48793765452 passou com 11 testes e `VYRACARE_TEST_MONGO=loopback`, incluindo a atualização condicional no MongoDB descartável; também validou o pacote sintético. Isso não encerra as limitações acima nem libera o PR para promoção.

### Estado obsoleto no primeiro aceite — 11/12/2026

O PR experimental 20 foi integrado à branch piloto de tenancy em `0ac267f`, sem deploy; o teste integrado de autenticação ainda usa revisão anterior fixa e não valida essa mudança. A branch isolada `experiment/dotnet11-invite-race`, commit `adc38b5`, acrescenta teste de caracterização com MongoDB descartável: grava um convite revogado e executa o primeiro aceite com uma cópia anterior em estado de aceite, para verificar se a substituição por identificador sobrescreve a revogação e insere vínculo. A [esteira 48794693323](https://github.com/vyracare/vyracare-api-tenancy/actions/runs/48794693323) registra o resultado. A simulação representa ordenação de operações, não prova revogação concorrente em produção. Não integrar o teste de comportamento indesejado como se fosse correção; substituir por testes dos resultados esperados ao corrigir o fluxo.

A esteira 48794693323 passou com 12 testes e MongoDB local ativado. O teste confirmou que, na ordenação simulada, o caminho inicial sobrescreve o estado revogado para aceito e insere o vínculo. Não há evidência de ocorrência em dados reais; é necessário corrigir o caminho inicial e comprovar preservação da revogação e ausência de vínculo, incluindo falhas e concorrência, antes da promoção.

### Primeiro aceite transacional experimental — 11/12/2026

O [PR experimental 21](https://github.com/vyracare/vyracare-api-tenancy/pull/21) propõe atualizar condicionalmente o convite pendente e criar o vínculo na mesma transação Mongo. A esteira usa replica set descartável e testa rejeição de estado revogado, rollback ao falhar a inserção e confirmação do caminho de sucesso. A [execução 48796739116](https://github.com/vyracare/vyracare-api-tenancy/actions/runs/48796739116) registra a validação. Ainda são necessários testes de concorrência no fluxo completo, falha de confirmação, revisão de segurança e capacidade e permissões transacionais nas bases de tenancy de cada ambiente; não ativar antes dessas verificações. A recuperação de vínculo existente utiliza caminho separado e requer análise de corrida com suspensão. O experimento não altera ambientes reais.

A execução 48796739116 passou com 13 testes no replica set descartável, incluindo rollback por falha de inserção e preservação de convite revogado. O commit `46113a2` acrescenta oito tentativas simultâneas do primeiro aceite com índice único, verificando somente um sucesso e um vínculo; o resultado consta na [execução 48797019654](https://github.com/vyracare/vyracare-api-tenancy/actions/runs/48797019654). São testes de repositório, não do fluxo HTTP completo ou de falha de confirmação. A revisão sobre transações e os demais limites permanecem pendentes.

A execução 48797019654 passou com 14 testes no replica set descartável; no ensaio de oito chamadas concorrentes ao repositório, somente uma teve sucesso e foi criado um vínculo. O PR continua experimental, e os limites anteriores permanecem.

### Teste HTTP integrado do aceite transacional — 11/12/2026

O PR experimental 21 de tenancy foi integrado à branch piloto no commit `43ef6efc`, sem deploy. O [PR experimental 104 de autenticação](https://github.com/vyracare/vyracare-api-authentication/pull/104) fixa essa revisão de tenancy e configura replica set Mongo descartável para executar as duas APIs e dados sintéticos. Além dos cenários anteriores de cadastro, login, convite e isolamento, acrescenta oito pedidos simultâneos de aceite pela API; a [execução 48798264575](https://github.com/vyracare/vyracare-api-authentication/actions/runs/48798264575) registra o resultado. Não cobre perda de confirmação transacional, revogação ou suspensão concorrente, capacidade das bases reais nem execução Lambda.

A execução 48798264575 passou com os dois serviços e replica set descartável: no cenário HTTP de oito aceites simultâneos, apenas um retornou sucesso e o usuário teve um único vínculo na empresa de destino. O PR 104 foi integrado à branch experimental de autenticação em `1038b2cb`, sem deploy. As limitações e verificações pendentes descritas acima continuam aplicáveis.

### Resposta incerta na confirmação — 11/12/2026

As execuções pós-merge [autenticação 48798528482](https://github.com/vyracare/vyracare-api-authentication/actions/runs/48798528482) e [integração 48798527899](https://github.com/vyracare/vyracare-api-authentication/actions/runs/48798527899) passaram. A branch experimental de tenancy `experiment/dotnet11-invite-commit-fault`, commit `3733aba`, prepara teste isolado em replica set descartável com failpoint sintético: uma resposta de erro `UnknownTransactionCommitResult` é injetada para o primeiro comando de confirmação e o teste verifica a repetição do comando e a persistência de um único vínculo. O teste é executado separadamente devido ao escopo global do failpoint; a [execução 48800345538](https://github.com/vyracare/vyracare-api-tenancy/actions/runs/48800345538) registra o resultado. Não simula perda de resposta após confirmação já aplicada, indisponibilidade prolongada, nem comportamento de bases reais ou Lambda.

A primeira execução 48800345538 falhou no teste de confirmação: o erro sintético escolhido fez o driver considerar o servidor indisponível, impedindo a conclusão da verificação. O commit `7cb8494` troca o erro injetado e a [execução 48800633025](https://github.com/vyracare/vyracare-api-tenancy/actions/runs/48800633025) registra a nova tentativa. Nenhum ambiente real foi envolvido.

A execução 48800633025 passou: 14 testes normais e o teste separado de falha de confirmação. Nesse cenário sintético, o driver emitiu mais de um comando de confirmação e o banco registrou um único vínculo. O teste está no [PR experimental 22](https://github.com/vyracare/vyracare-api-tenancy/pull/22); os limites da simulação permanecem e não houve deploy.

### Resposta HTTP perdida após aceite — 11/12/2026

O PR experimental 22 de tenancy foi integrado à branch piloto em `9ba5ef63`, sem deploy. A branch `experiment/dotnet11-invite-response-loss` de autenticação, commit `9ec26ff`, prepara teste integrado com um proxy local que recebe o sucesso da API de tenancy e interrompe a conexão antes de devolver a resposta ao cliente. O ensaio repete o aceite e consulta os vínculos; a [execução 48802870207](https://github.com/vyracare/vyracare-api-authentication/actions/runs/48802870207) registra o resultado. Isso simula perda de resposta HTTP depois de a API concluir, não a perda de resposta do MongoDB após o commit, e não envolve ambientes reais.

A execução 48802870207 passou: a API retornou sucesso ao proxy, a conexão foi interrompida antes da entrega ao cliente, e a repetição recebeu HTTP 400 enquanto a consulta confirmou um único vínculo. O [PR experimental 105](https://github.com/vyracare/vyracare-api-authentication/pull/105) caracteriza esse comportamento; é necessário definir uma recuperação segura que não revele acesso indevido nem reative vínculos, e substituir a expectativa do erro quando houver solução. O teste não prova perda da resposta de commit Mongo.

### Recuperação do resultado do convite — 11/12/2026

O PR experimental 105 foi integrado à branch piloto de autenticação em `cd93353`, sem deploy. O [PR experimental 23 de tenancy](https://github.com/vyracare/vyracare-api-tenancy/pull/23), commit `ec1d0c3`, propõe devolver o resultado de convite já aceito enquanto ele for válido somente após verificar e-mail, usuário autenticado, identificador do vínculo registrado no convite e estado ativo do vínculo. Testes isolados abrangem identidade diferente, vínculo alterado, suspenso e revogado. O [PR experimental 106 de autenticação](https://github.com/vyracare/vyracare-api-authentication/pull/106) fixa essa revisão e testa repetição após perda da resposta HTTP. As execuções [tenancy 48803605225](https://github.com/vyracare/vyracare-api-tenancy/actions/runs/48803605225) e [integração 48803713550](https://github.com/vyracare/vyracare-api-authentication/actions/runs/48803713550) registram os resultados. Pendentes revisão de segurança, janela de validade, corridas com mudança de estado, testes de infraestrutura e promoção; nenhum deploy ocorreu.

As execuções 48803605225 e 48803713550 passaram. No cenário integrado, a repetição após perda da resposta HTTP retornou sucesso com o vínculo já existente; os ensaios não comprovam ausência de corridas nem perda de confirmação Mongo. Ambos os PRs permanecem experimentais e não foram publicados nos ambientes.

### Segurança da repetição do convite — 11/12/2026

Os PRs experimentais 23 de tenancy e 106 de autenticação foram integrados às suas branches piloto em `17e5c2db` e `106ceb22`, sem deploy. O [PR experimental 24 de tenancy](https://github.com/vyracare/vyracare-api-tenancy/pull/24) acrescenta teste de expiração no instante limite. O [PR experimental 107 de autenticação](https://github.com/vyracare/vyracare-api-authentication/pull/107) fixa a revisão integrada de tenancy e testa, via HTTP, rejeição de outra identidade após o aceite. As execuções [48804886278](https://github.com/vyracare/vyracare-api-tenancy/actions/runs/48804886278) e [48804964860](https://github.com/vyracare/vyracare-api-authentication/actions/runs/48804964860) registram os resultados. Ainda não demonstram segurança contra suspensão concorrente, confirmação Mongo perdida ou implantação real.

As execuções 48804886278 e 48804964860 passaram. Os PRs 24 e 107 foram integrados apenas às branches experimentais nos commits `53c4000b` e `1693fd2c`. Eles comprovam esses cenários de teste, não a implantação ou os demais critérios de segurança e operação.

### Suspensão durante conclusão de convite — 11/12/2026

As execuções pós-merge [tenancy 48805224814](https://github.com/vyracare/vyracare-api-tenancy/actions/runs/48805224814), [autenticação 48805223418](https://github.com/vyracare/vyracare-api-authentication/actions/runs/48805223418) e [integração 48805223675](https://github.com/vyracare/vyracare-api-authentication/actions/runs/48805223675) passaram. A execução [48806258298](https://github.com/vyracare/vyracare-api-tenancy/actions/runs/48806258298) confirmou em Mongo descartável que, ao usar uma cópia antiga do vínculo ativo depois de sua suspensão, o caminho atual conclui o convite apesar de o vínculo permanecer suspenso; o teste simula uma ordenação, não comprova ocorrência real.

O [PR experimental 25](https://github.com/vyracare/vyracare-api-tenancy/pull/25) propõe validar e atualizar condicionalmente o vínculo e o convite na mesma transação, mantendo o convite pendente quando o vínculo já foi suspenso. A [execução 48806507137](https://github.com/vyracare/vyracare-api-tenancy/actions/runs/48806507137) registra o resultado. Requer verificar concorrência real e efeitos da atualização do vínculo, revisar o caminho de repetição já aceita e validar topologia/permissões antes de qualquer deploy.

A execução 48806507137 passou no replica set descartável: para a ordenação simulada, a proposta retorna falha, preserva o convite pendente e mantém o vínculo suspenso. O teste não comprova todas as intercalações concorrentes; o PR 25 permanece em rascunho e não foi publicado.

### Integração de convite para vínculo existente — 11/12/2026

O PR experimental 25 de tenancy foi integrado somente à branch piloto em `970a4ba4`; a [esteira 48807706380](https://github.com/vyracare/vyracare-api-tenancy/actions/runs/48807706380) passou. O [PR experimental 108 de autenticação](https://github.com/vyracare/vyracare-api-authentication/pull/108) fixa essa revisão e testa por HTTP aceite e repetição de convite para usuário já vinculado, verificando que um convite de administrador não eleva o vínculo existente de membro. A [execução 48807911450](https://github.com/vyracare/vyracare-api-authentication/actions/runs/48807911450) registra o resultado. Não testa suspensão concorrente na API nem altera ambientes.

A execução 48807911450 passou. O PR 108 foi integrado à branch experimental em `cef8294f`; a confirmação da esteira pós-merge deve ser consultada. Os testes não comprovam segurança de todas as corridas.

### Pendências para conclusão — 11/12/2026

1. Finalizar segurança dos convites, incluindo corridas de suspensão e revogação, perda da confirmação Mongo já aplicada, revisão de autorização e execução autenticada com isolamento; verificar capacidade transacional e permissões das bases de tenancy antes de ativar.
2. Concluir o fluxo financeiro atômico e idempotente, integrando cliente e servidor somente após verificar transações, recuperação, concorrência, CORS, WebView e rollback. O caminho legado permanece sujeito a gravação parcial.
3. Concluir Native Federation no shell e nos cinco remotos: publicação de versões imutáveis, segurança de origem, cache e reversão; testar integração real antes de ativar. Os builds opcionais não comprovam ativação nos ambientes.
4. Concluir a entrega .NET 11 das seis APIs: runtime compatível, pacote e CD, observabilidade e rollback; executar piloto real em Lambda antes de promover. A sonda anterior de recursos temporários foi rejeitada por política automática, e não deve ser contornada. A última medição conhecida do runtime gerenciado apontou .NET 10.0.14; verificar atualização e mitigação com evidência antes de liberação.
5. Promover revisões validadas em dev, depois homologação e produção; conferir versões e aliases, testes autenticados e multi-tenant, integração com APIs e Android, reversão e documentação. Testes sintéticos e health checks não comprovam o funcionamento completo.

### Conferência dos aliases das APIs — 11/12/2026

Consulta somente de leitura em `us-east-1` confirmou as 18 funções das seis APIs com configuração `dotnet10`. Também foram consultados os 18 aliases `live` de dev, homologação e produção: todos estavam `Active`, com runtime `dotnet10` e o mesmo identificador de versão gerenciada, sufixo `11475236114e8ef0dec97b975d6a8107bcfe7363ea86e3e58f192783036578ca`. Os aliases retornaram as seguintes versões, na ordem dev/hml/prod: agenda 4/6/3; autenticação 25/17/18; clientes 27/11/12; financeiro 11/15/5; procedimentos 24/15/11; tenancy 6/7/3.

A inspeção dos aliases é evidência da configuração consultada, não da versão de patch .NET efetivamente carregada, da correção de vulnerabilidades ou do funcionamento autenticado. O identificador corresponde ao mesmo valor registrado anteriormente para o financeiro dev; não houve nova medição de patch. As execuções pós-merge [autenticação 48808136290](https://github.com/vyracare/vyracare-api-authentication/actions/runs/48808136290) e [integração 48808137227](https://github.com/vyracare/vyracare-api-authentication/actions/runs/48808137227) passaram nas branches experimentais. Nenhum recurso AWS foi criado ou alterado nesta conferência.

## Checklist Finance — preflight CORS por origem — 20/12/2026

- [x] Executar 36 preflights sem token ou dados de negócio: três rotas (`POST /invoices`, `POST /entries`, `GET /notifications/unread`) nas APIs de Dev, HML e produção, cruzadas com os três origins web e `https://localhost`. Todos retornaram `HTTP 204`.
- [x] Confirmar que cada API permite apenas o origin web do próprio ambiente e `https://localhost`; os preflights dos origins web de outros ambientes não incluem cabeçalhos CORS, então o browser os bloqueia.
- [x] Confirmar `Access-Control-Allow-Headers` com `authorization`, `content-type`, `idempotency-key` e `x-invoice-client-version`, e `Access-Control-Allow-Methods: DELETE,GET,OPTIONS,PATCH,POST,PUT`.
- [ ] Validar requisições autenticadas e fluxos completos cliente + API + persistência; preflight não demonstra execução da Lambda, autorização, CRUD ou isolamento multi-tenant.
- [ ] Validar a origem no WebView Android em dispositivo instalado; `https://localhost` foi inferida de `androidScheme: https`, sem teste real de dispositivo.
- [ ] Corrigir e validar `financeRemoteEntry` do shell em HML e produção: os valores em `environments.hml.ts` e `environments.prod.ts` estão vazios. O CORS da API não prova que esses shells carreguem o MFE financeiro.

Evidência detalhada: [36 preflights CORS por origem](financeiro-preflight-cors-origens-2026-12-20.md).

## Auditoria dos 403 em notificações — 20/12/2026

- [x] Registrar a regra de leitura: Finance notifications exige `Finance.Read`; tenant administrator, `access_level` Administrador/Gestor ou `job_role` Financeiro permite a leitura. O middleware também retorna 403 para sessão autenticada sem `tenant_id`, `membership_id` ou `tenant_role`.
- [x] Confirmar que Atendimentos não usa `Finance.Read`, mas exige autenticação global e aplica o mesmo requisito de contexto de tenant. O shell converte erros das duas consultas em `[]`, ocultando 403 como ausência de notificações.
- [x] Executar testes unitários locais com `--no-restore`: Finance 7 aprovados; middleware de Atendimentos 2 aprovados. São testes sintéticos/offline; não exercitam o request real nem AWS.
- [ ] Determinar a causa do 403 reportado em HML. Sem request ID/corpo e claims relevantes, não é possível distinguir autorização esperada, contexto de tenant incompleto ou recusa do API Gateway. Nenhum token foi lido; não alterar permissões com base apenas no status.

Detalhes, comandos e fontes: [auditoria dos 403 de notificações](financeiro-403-notificacoes-2026-12-20.md).
