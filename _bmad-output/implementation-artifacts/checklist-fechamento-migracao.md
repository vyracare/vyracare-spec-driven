# Checklist de fechamento: Native Federation, .NET e ambientes

Última atualização: 15/12/2026. Esta é a lista de acompanhamento do trabalho em andamento. Marcar um item somente com evidência vinculada; testes sintéticos, health checks e CI isolado não equivalem a validação funcional em ambiente real. Novas descobertas podem acrescentar tarefas. Ordem de promoção: desenvolvimento → homologação → produção. Apple/TestFlight está fora deste fechamento, conforme solicitação anterior.

## O que libera o fechamento

| Dependência | Próxima confirmação necessária | Trabalho que libera |
| --- | --- | --- |
| OIDC financeiro | Conferir no CloudTrail a role, o `sub` e a audiência do evento negado. O responsável AWS revisa a relação de confiança e limita o acesso aos pacotes necessários. | Reexecutar CI limpo, validar a migração Angular/API com o financeiro seguro ativo somente no teste e avaliar o PR #72. |
| Pilotos na AWS | Disponibilizar recursos isolados autorizados para Lambda/S3 e para upload e promoção do Native Federation. A solicitação anterior recebeu rejeição automática. | Verificar as seis APIs no Lambda e a entrega federada real, incluindo permissões, observabilidade, retenção e rollback. |
| Checkout privado de tenancy | Disponibilizar credencial dedicada com leitura somente no repositório de tenancy e executar o PR #112. Deploy keys estão desabilitadas na organização. | Tornar repetível o CI auth/tenancy com menor privilégio. |
| Conta de teste e Android | Disponibilizar identidades de teste com perfis de acesso distintos em dev e hml e Android autorizado ou emulador. | Validar financeiro, isolamento entre empresas, convites e origens da WebView. Aplicar CORS após confirmar as origens reais. |

Depois dessas confirmações, ativar e validar cada mudança em dev, depois em homologação e por fim em produção. Conferir as versões efetivamente publicadas e restaurar uma aprovação nas oito regras temporárias. Os deploys da correção do shell e do lote de esteiras anterior já foram confirmados e não precisam ser repetidos para fechar esses itens.

## Evidências já obtidas

- [x] Preparar pilotos de Native Federation para shell e cinco remotos, com ensaios isolados. [Estratégia](../../03-delivery/native-federation-estrategia-entrega.md)
- [x] Preparar pilotos .NET 11 e testes isolados para as APIs; isso não significa runtime implantado. [Estado e limites](status-migracao-e-revogacao-convite-2026-12-11.md)
- [x] Restaurar compatibilidade de deploy .NET 10 nas APIs de clientes, atendimentos e financeiro após integração prematura dos pilotos e publicar as restaurações em dev. [Evidência](restauracao-deploy-dotnet10-2026-12-14.md)
- [x] Verificar em dev login e leitura autenticada das três APIs com conta sintética, isolamento selecionado de leitura e edição e restrição financeira de perfis específicos. [Leitura](smoke-autenticado-conta-sintetica-dev-2026-12-14.md), [edição entre empresas](alteracao-entre-empresas-dev-2026-12-14.md), [perfis](perfis-financeiros-dev-2026-12-14.md)
- [x] Verificar caminho normal de três parcelas em empresa sintética de dev, sem alegar atomicidade. [Evidência](parcelas-fluxo-atual-dev-2026-12-14.md)
- [x] Corrigir preservação de pendência local corrompida e orientar usuário no fluxo experimental; publicar em dev sem habilitar a opção segura. [Orientação](orientacao-recuperacao-financeiro-2026-12-14.md)

## 1. Financeiro — bloqueio para ativação segura

- [ ] Integrar armazenamento durável ao formulário com migração de operações pendentes, sem perder a chave ou criar duplicidade.
  - [x] Verificar em testes unitários a barreira existente contra clientes antigos na API: 10 testes passaram com SDK 10.0.301; a barreira continua desativada e sem validação de convivência em ambiente.
  - [x] Testar leitura pelo cliente anterior após cópia para IndexedDB e preservar a cópia durável quando a origem legada é corrompida; dois testes Chrome locais passaram no [PR #67](https://github.com/vyracare/vyracare-app-finance-mfe/pull/67), commit `042c86a`. Não comprova rollback em ambiente.
  - [x] Confirmar a execução histórica Angular/API/Mongo na revisão financeira `7b00631`. Sete tentativas de envio resultaram em uma fatura e duas consultas de recuperação. A execução precede a integração IndexedDB e não comprova a migração durável atual. [CI histórico](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/49277277554).
  - [x] Validar a migração no formulário Angular com API simulada no Chrome. Uma pendência do localStorage passou para IndexedDB após a perda da resposta e as duas cópias foram removidas depois da reconciliação, sem novo POST. [PR #74](https://github.com/vyracare/vyracare-app-finance-mfe/pull/74). API real, MongoDB, Android e CI com instalação limpa permanecem pendentes.
  - [x] Compilar o frontend financeiro em checkout isolado com dependências em cache. Chromium recuperou uma única confirmação após resposta simulada perdida, e 29 testes dos serviços passaram. A migração durável do formulário e a API real ficaram fora desse ensaio.
  - [x] Integrar os testes de isolamento de pendências de diferentes empresas e usuários no mesmo navegador. [PR #71](https://github.com/vyracare/vyracare-app-finance-mfe/pull/71) e [CI](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/49530239114). O release financeiro #70 segue com instalação limpa bloqueada pelo OIDC.
  - [x] Integrar os testes experimentais do [PR #69](https://github.com/vyracare/vyracare-app-finance-mfe/pull/69). O teste em oito abas confirmou o reúso da chave original, e os testes de conflito passaram no CI de armazenamento. O teste integrado Angular/API permanece pendente.
  - [x] Testar conflito entre cópias válidas divergentes no Chrome: migração falha fechada e preserva ambas; [PR #67](https://github.com/vyracare/vyracare-app-finance-mfe/pull/67), commit `53a33bc`. Solução operacional e integração completa permanecem pendentes.
  - [x] Testar corrupção no IndexedDB em Chromium: após reload, migração preserva cópias e recupera operação após restauração sintética; [PR #67](https://github.com/vyracare/vyracare-app-finance-mfe/pull/67). Não há ferramenta operacional de reparo comprovada.
  - [ ] Executar [teste integrado da migração preparado no PR #67](https://github.com/vyracare/vyracare-app-finance-mfe/pull/67); sintaxe verificada, execução depende da instalação Angular ainda bloqueada por OIDC.
  - [ ] Validar integração experimental do [PR #63](https://github.com/vyracare/vyracare-app-finance-mfe/pull/63), integrado à develop: testes direcionados passaram. O [deploy da revisão em dev](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/49530423624) foi confirmado com a opção desligada no código. O teste integrado, a validação da barreira contra clientes antigos e o build Angular limpo de promoção continuam pendentes.
  - [x] Preparar e testar adaptador experimental de cópia e conclusão com interrupção e oito abas; [PR #61](https://github.com/vyracare/vyracare-app-finance-mfe/pull/61) integrado à develop, ainda sem conexão ao formulário. [Evidência](migracao-financeira-conclusao-piloto-2026-12-14.md)
- [ ] Definir e testar convivência com abas, aplicativos e versões antigas; proteger o corte e definir reversão segura sem perder pendências.
- [ ] Definir tratamento operacional para registros locais corrompidos e recuperação após limpeza indisponível; não excluir pendências sem confirmação.
- [ ] Validar API e cliente juntos: atomicidade e idempotência, repetição, divergência de payload, concorrência, falhas parciais e confirmação perdida.
  - [x] Executar 29 cenários da API em execuções separadas com MongoDB sintético descartável, incluindo falha de confirmação e resposta perdida após commit. SDK 10.0.301; não substitui o teste integrado com frontend e ambiente real. [Evidência](financeiro-integracao-sintetica-29-cenarios-2026-12-14.md).
  - [x] API implantada em dev: três pedidos simultâneos com a mesma chave retornaram os mesmos IDs; conflito de payload e isolamento de consulta foram verificados. [Evidência](idempotencia-concorrente-endpoint-dev-2026-12-14.md)
  - [x] Chrome na origem do shell de dev: criação e consulta autenticadas com cabeçalhos de idempotência funcionaram. [Evidência e ressalva CORS](cors-idempotencia-chrome-dev-2026-12-14.md)
  - [ ] Revisar o CORS amplo (origem *) observado em dev e validar a política necessária nos três ambientes.
    - [x] Inventário inicial: preflights dos três ambientes retornaram origem ampla; preparado piloto para parametrizar o API Gateway.
    - [x] Simular preflight financeiro com origem `https://localhost`: dev, hml e produção responderam 204 com origem `*`; não comprova origem real do APK.
    - [x] Conferir configuração das APIs financeiras nos três ambientes: cabeçalhos de idempotência e versão presentes, mas origens continuam `*`; identificar origens web e WebView antes de restringir. [Evidência](cors-api-gateway-parametros-2026-12-14.md)
- [ ] Testar permissões de leitura e escrita, isolamento multi-tenant, migração e rollback no navegador e no Android WebView.
- [ ] Ativar gradualmente em dev, depois hml e prod somente após os critérios acima, observar e registrar plano de reversão. Até então `invoiceSafeCreation` e barreira V2 permanecem desativadas; o fluxo legado pode gravar parcelas parcialmente.

## 2. Native Federation — bloqueio para ativação

- [ ] Concluir integração compatível do shell e cinco remotos, dependências compartilhadas, autenticação e falhas isoladas.
  - [x] Compilar e carregar, no Chromium móvel, os cinco remotos nativos a partir das revisões de develop: dashboard `acda628`, user `99112c9`, profile `29bcd7d`, proceedings `a1b904a` e financeiro com base `e700ff9`. A navegação e os perfis financeiros passaram. O shell era experimental anterior e a sessão e as APIs eram simuladas. O build local com Node 24.15.0 usou cache npm e scripts de instalação desativados.
  - [x] Repetir a instalação em cache e a compilação nativa financeira com Node 24.15.0 nas duas etapas. O ensaio em Chromium de troca, rollback local e aba aberta passou. O CI limpo permanece pendente.
  - [x] Compilar o pacote nativo financeiro da revisão atual localmente, com dependências isoladas do cache npm, e carregá-lo com os outros quatro remotos no shell experimental em Chromium. Os testes de navegação e de perfis financeiros passaram com sessão e APIs sintéticas. Os outros pacotes são históricos.
  - [ ] Reproduzir o build nativo financeiro com instalação limpa em CI. A execução do [PR #73](https://github.com/vyracare/vyracare-app-finance-mfe/pull/73) falhou no OIDC. O PR segue em rascunho.
  - [x] Confirmar 15 entradas Webpack dos cinco MFEs nos três ambientes, com HTTP 200 e conteúdo JavaScript. O acesso anônimo a financeiro em dev também redirecionou ao login. Essa verificação cobre a entrega atual.
  - [x] Validar interface de proprietário, leitura e membro no shell com os cinco remotos; [CI](https://github.com/vyracare/vyracare-app-shell/actions/runs/49361844296), [PR #142](https://github.com/vyracare/vyracare-app-shell/pull/142). Identidades e APIs simuladas; não valida autorização real do backend.
  - [x] Integrar ao shell atual a proteção para não carregar financeiro antes dos guards; [PR #143](https://github.com/vyracare/vyracare-app-shell/pull/143) integrado. Dev e [hml](https://github.com/vyracare/vyracare-app-shell/actions/runs/49525988351) publicados; login HTTP 200. Não ativa Native Federation.
  - [x] Confirmar publicação do shell em produção após integração do [PR #145](https://github.com/vyracare/vyracare-app-shell/pull/145) pelo autor, sem revisão registrada. O [deploy passou](https://github.com/vyracare/vyracare-app-shell/actions/runs/49528101592). Chromium móvel anônimo redirecionou para login em hml e produção, sem carregar o remoto financeiro.
  - [ ] Validar acesso financeiro com conta de teste autenticada em hml e produção.
  - [x] Bloquear carregamento antecipado do remoto financeiro para visitante e membro sem permissão na branch piloto; [CI](https://github.com/vyracare/vyracare-app-shell/actions/runs/49360161660), [PR #141](https://github.com/vyracare/vyracare-app-shell/pull/141). Identidades e APIs sintéticas; autorização efetiva permanece no backend.
  - [x] Testar shell e cinco remotos no Chromium móvel, incluindo abertura direta e reload; [CI aprovado](https://github.com/vyracare/vyracare-app-shell/actions/runs/49356694921) e [PR #140 integrado no piloto](https://github.com/vyracare/vyracare-app-shell/pull/140). A autenticação e as APIs eram sintéticas.
  - [x] Ensaiar troca de versão e rollback financeiro no Chromium móvel com ponteiro local. A aba já aberta continuou funcionando, e os dois pacotes ficaram acessíveis. [PR experimental #146](https://github.com/vyracare/vyracare-app-shell/pull/146). A entrega AWS e o rollback real permanecem pendentes.
- [ ] Implementar e comprovar entrega imutável com origem, cache, CORS/CSP, retenção de versões e rollback, preservando recursos de sessões antigas.
  - [x] Corrigir verificações de integridade na promoção, no planejamento e no upload experimental; 84 testes locais passaram. [Evidência](native-integridade-promocao-piloto-2026-12-14.md); execução real na AWS ainda pendente.
- [ ] Validar políticas de confiança e permissões combinadas IAM/OIDC reais para cada ambiente, proteger o ponteiro e testar acesso real e auditoria.
  - [x] Automatizar testes offline do piloto em Linux e Windows; [CI aprovado](https://github.com/vyracare/vyracare-infra-pipes-angular/actions/runs/49355368239) e [PR #19 integrado](https://github.com/vyracare/vyracare-infra-pipes-angular/pull/19). Isso não valida a AWS.
  - [x] Revisar avisos e simular 36 decisões sintéticas IAM para dev, hml e produção; [PR #20](https://github.com/vyracare/vyracare-infra-pipes-angular/pull/20), [CI](https://github.com/vyracare/vyracare-infra-pipes-angular/actions/runs/49416107878). Permissões efetivas combinadas e OIDC real permanecem pendentes.
  - [x] Revalidar as 12 políticas sintéticas no Access Analyzer; sem ERROR ou SECURITY_WARNING. Revisar WARNING `WILDCARD_WITHOUT_LIKE_OPERATOR` (cabeçalho literal `If-None-Match: *`) e sugestão `CONFIRM_AUDIENCE_CLAIM_TYPE`; não comprova permissões efetivas.
  - [x] Access Analyzer executado para 12 políticas sintéticas; revisar avisos e sugestões. [Evidência](access-analyzer-validado-2026-12-14.md)
  - [x] Simular as condições sintéticas S3 de upload e promoção nos três ambientes. [Evidência](simulacao-iam-condicional-s3-2026-12-14.md)
  - [x] Simular claims de audiência e identificar configuração atual dos environments do dashboard. [Evidência](simulacao-oidc-e-environments-2026-12-14.md)
  - [x] Criar environments do dashboard com restrições de branch dev, hml e production. [Evidência](environments-dashboard-oidc-2026-12-14.md)
  - [x] Preparar verificador offline de assinatura e claims de entrega com testes sintéticos. [Evidência](verificador-oidc-entrega-2026-12-14.md)
  - [x] Preparar workflow OIDC controlado para dev, sem registrar token ou assumir role. [Evidência](oidc-dev-workflow-preparado-2026-12-14.md)
  - [x] Integrar acionamento do dashboard e comprovar claims com token real em dev, no workflow de teste. [Evidência](oidc-token-real-dev-validado-2026-12-14.md)
  - [x] Preparar sessão STS de teste restrita e confiança específica, sem criar role. [Evidência](preparo-sts-restrito-dev-2026-12-14.md)
  - [x] Revisar role temporária sem políticas, executar troca STS controlada e confirmar a limpeza. [Evidência](oidc-sts-dev-concluido-2026-12-14.md)
    - [x] Papel de teste criado, conferido e removido após o [PR de acionamento](https://github.com/vyracare/vyracare-app-dashboard-mfe/pull/62) ter sido integrado. [Evidência](oidc-sts-dev-concluido-2026-12-14.md)
  - [ ] Definir revisão apropriada e validar regras organizacionais e claims OIDC reais antes de ativar a confiança.
- [ ] Executar testes autenticados entre microfrontends, isolamento de empresas e app Android; implantar de forma coordenada em dev → hml → prod e verificar rollback.

## 3. .NET 11 — bloqueio para adoção

- [ ] Validar runtime, empacotamento e dependências das seis APIs com piloto real em Lambda e dados sintéticos isolados.
  - [x] Verificar criação e consulta entre empresas no emulador com dados sintéticos: [atendimentos](https://github.com/vyracare/vyracare-api-appointments/actions/runs/49362562953), [clientes](https://github.com/vyracare/vyracare-api-client/actions/runs/49362564404), [financeiro sequencial](https://github.com/vyracare/vyracare-api-finance/actions/runs/49362562374).
  - [x] Diagnosticar falha sob 20 invocações simultâneas em uma única instância: o emulador registrou `ReserveFailed: AlreadyReserved`. O [novo teste com quatro emuladores](https://github.com/vyracare/vyracare-api-finance/actions/runs/49414916338) passou, com até quatro invocações efetivamente simultâneas. Não comprova concorrência no Lambda AWS.
  - [ ] Configurar credencial dedicada de leitura ao tenancy no [PR #112](https://github.com/vyracare/vyracare-api-authentication/pull/112). O CI confirmou que o fluxo interrompe o checkout se o segredo estiver ausente.
  - [x] Ampliar CI auth/tenancy: proprietário acessa funcionário próprio e recebe 404 no cruzamento entre empresas; [execução](https://github.com/vyracare/vyracare-api-authentication/actions/runs/49526171021). Credencial do checkout não persistiu na configuração Git; escopo do segredo organizacional segue sem confirmação.
  - [x] Executar integração auth e tenancy real em emuladores no [CI remoto](https://github.com/vyracare/vyracare-api-authentication/actions/runs/49524717431), dados sintéticos; [PR #111](https://github.com/vyracare/vyracare-api-authentication/pull/111) continua em rascunho. Checkout privado utilizou segredo organizacional existente com escopo não verificado; revisar acesso mínimo ou usar GitHub App de leitura limitada. Não houve deploy AWS.
  - [x] Executar integração local entre bootstraps reais auth e tenancy .NET 11.0.101 com Mongo sintético: duas empresas, Owner, login, duplicidade e isolamento da listagem passaram. Auth `a51e802`, tenancy `ac621782`, infra `047cdb3`; [PR experimental #111](https://github.com/vyracare/vyracare-api-authentication/pull/111). CI remoto permanece bloqueado por acesso ao repositório privado; não houve execução AWS.
  - [x] Validar cadastro, claims Owner, duplicidade e login no [emulador de autenticação](https://github.com/vyracare/vyracare-api-authentication/actions/runs/49415990502), com Mongo sintético e tenancy simulado; integração real entre APIs continua pendente.
  - [x] Validar provisionamento de duas empresas, trial de 30 dias, replay e vínculos isolados no [emulador de tenancy](https://github.com/vyracare/vyracare-api-tenancy/actions/runs/49414916055), usando chave e Mongo sintéticos; não comprova integração fim a fim com autenticação.
  - [x] Verificar 401 sem credenciais e 403 com token sintético sem contexto/permissões em cinco APIs no emulador: [atendimentos](https://github.com/vyracare/vyracare-api-appointments/actions/runs/49359999703), [clientes](https://github.com/vyracare/vyracare-api-client/actions/runs/49360000781), [financeiro](https://github.com/vyracare/vyracare-api-finance/actions/runs/49360000244), [autenticação](https://github.com/vyracare/vyracare-api-authentication/actions/runs/49359997952), [tenancy](https://github.com/vyracare/vyracare-api-tenancy/actions/runs/49359998498). Não comprova CRUD entre empresas nem execução AWS.
  - [x] Executar bootstrap .NET 11 das seis APIs no emulador Lambda: [clientes](https://github.com/vyracare/vyracare-api-client/actions/runs/49356874507), [atendimentos](https://github.com/vyracare/vyracare-api-appointments/actions/runs/49356873574), [financeiro](https://github.com/vyracare/vyracare-api-finance/actions/runs/49356873380), [autenticação](https://github.com/vyracare/vyracare-api-authentication/actions/runs/49356872707) e [tenancy](https://github.com/vyracare/vyracare-api-tenancy/actions/runs/49356872277) validaram inicialização e Swagger; procedimentos teve verificações funcionais adicionais. Não houve execução no Lambda AWS.
  - [x] Confirmar as esteiras experimentais após os merges de [rollback Native Federation](https://github.com/vyracare/vyracare-app-shell/actions/runs/49534451513) e [compatibilidade local de procedimentos](https://github.com/vyracare/vyracare-api-proceedings/actions/runs/49534457172).
  - [x] Repetir o teste de recuperação de dados de procedimentos usando os bootstraps no emulador Lambda. A versão .NET 10 leu o registro após parar a .NET 11, e outra empresa recebeu 404. O baseline usou runtime customizado local, sem equivalência ao runtime gerenciado AWS. [CI](https://github.com/vyracare/vyracare-api-proceedings/actions/runs/49593617322) e [PR experimental #58](https://github.com/vyracare/vyracare-api-proceedings/pull/58).
  - [x] Parar o candidato .NET 11 de procedimentos e recuperar em .NET 10 o registro gravado por ele. Outra empresa recebeu 404. [CI](https://github.com/vyracare/vyracare-api-proceedings/actions/runs/49534185530) e [PR experimental #57](https://github.com/vyracare/vyracare-api-proceedings/pull/57). Ensaio de dados sintéticos em contêiner, sem rollback de infraestrutura.
  - [x] Verificar leitura bidirecional de dados sintéticos no Proceedings .NET 10.0.16 e 11.0.1 e isolamento entre empresas. [CI](https://github.com/vyracare/vyracare-api-proceedings/actions/runs/49530355158) e [PR #54](https://github.com/vyracare/vyracare-api-proceedings/pull/54). A reversibilidade dos dados foi testada em contêiner, e o rollback de publicação no Lambda permanece pendente.
  - [x] Executar bootstrap .NET 11 de procedimentos em emulador Lambda com MongoDB sintético, verificando saúde, autenticação e isolamento; [CI aprovado](https://github.com/vyracare/vyracare-api-proceedings/actions/runs/49355567793), [PR #53 integrado à branch experimental](https://github.com/vyracare/vyracare-api-proceedings/pull/53). Não substitui execução no Lambda AWS nem nas outras APIs.
  - [x] Gerar pacotes Linux autocontidos temporários com SDK 11.0.101 e validar estrutura e baseline no CI das seis APIs: [procedimentos](https://github.com/vyracare/vyracare-api-proceedings/actions/runs/49352048537), [atendimentos](https://github.com/vyracare/vyracare-api-appointments/actions/runs/49353017306), [clientes](https://github.com/vyracare/vyracare-api-client/actions/runs/49353017598), [financeiro](https://github.com/vyracare/vyracare-api-finance/actions/runs/49353017124), [autenticação](https://github.com/vyracare/vyracare-api-authentication/actions/runs/49353018369) e [tenancy](https://github.com/vyracare/vyracare-api-tenancy/actions/runs/49353017092). Isto não comprova execução no Lambda ou deploy.
  - [x] Gerar e verificar pacote Linux autocontido de procedimentos com SDK 11.0.101 e runtime 11.0.1 no [CI](https://github.com/vyracare/vyracare-api-proceedings/actions/runs/49352048537). Pacote temporário; não comprova execução em Lambda. [PR experimental #52](https://github.com/vyracare/vyracare-api-proceedings/pull/52).
  - [ ] Validar em Lambda o [PR experimental #25](https://github.com/vyracare/vyracare-infra-pipes-dot-net/pull/25), integrado à branch piloto: validação estrutural de ELF e CI Linux aprovados. Pacote local real com runtime 11.0.0 foi corretamente rejeitado pela baseline 11.0.1; execução no Lambda não foi comprovada.
- [ ] Concluir CD, compatibilidade de runtime, observabilidade e procedimento comprovado de reversão para as seis APIs.
  - [x] Integrar `GET /health` de autenticação na aplicação e no API Gateway. Terraform validado, testes e builds aprovados. [API #113](https://github.com/vyracare/vyracare-api-authentication/pull/113) e [infraestrutura #30](https://github.com/vyracare/vyracare-infra-pipes-dot-net/pull/30).
  - [x] Confirmar HTTP 200 em `GET /health` e HTTP 401 em `GET /api/auth/me` sem token após publicação de [dev](https://github.com/vyracare/vyracare-api-authentication/actions/runs/49591015026) e [homologação](https://github.com/vyracare/vyracare-api-authentication/actions/runs/49591900163).
  - [x] Confirmar HTTP 200 em `GET /health` e HTTP 401 em `GET /api/auth/me` sem token após a [publicação em produção](https://github.com/vyracare/vyracare-api-authentication/actions/runs/49593310214), promovida pelos [PRs #114](https://github.com/vyracare/vyracare-api-authentication/pull/114) e [#115](https://github.com/vyracare/vyracare-api-authentication/pull/115). As 18 sondas, seis APIs em três ambientes, retornaram HTTP 200.
  - [x] Adicionar resposta de liveness a `GET /health` de tenancy. A rota do API Gateway existia nos três ambientes e devolvia 404 antes da correção. Build e testes passaram no [PR #34 integrado](https://github.com/vyracare/vyracare-api-tenancy/pull/34). A resposta indica que a aplicação está respondendo e não consulta o banco.
  - [x] Verificar liveness de tenancy em contêiner isolado após parar o MongoDB. O processo já iniciado continuou retornando 200 em `/health` e 401 em rota interna sem chave. A inicialização ainda depende da configuração do banco.
  - [x] Confirmar HTTP 200 em `GET /health` após os deploys de [dev](https://github.com/vyracare/vyracare-api-tenancy/actions/runs/49586076230) e [homologação](https://github.com/vyracare/vyracare-api-tenancy/actions/runs/49586766882).
  - [x] Confirmar HTTP 200 em `GET /health` após a [publicação em produção](https://github.com/vyracare/vyracare-api-tenancy/actions/runs/49587638248). A alteração foi promovida pelos [PRs #35](https://github.com/vyracare/vyracare-api-tenancy/pull/35) e [#36](https://github.com/vyracare/vyracare-api-tenancy/pull/36).
- [ ] Testar endpoints e integrações autenticadas, autorização, tenant e falhas; promover cada revisão validada em dev → hml → prod.
- [ ] Confirmar versão e integridade efetivamente implantadas, monitorar e registrar evidências em cada ambiente. O runtime gerenciado observado anteriormente era .NET 10; não presumir migração concluída.

## 4. Empresas e convites

- [ ] Revisar autorização e segurança da aceitação e repetição de convites, incluindo outros intercalamentos com suspensão e revogação.
- [ ] Testar esgotamento das tentativas e falhas de commit do driver, permissões reais de transação em ambiente isolado e recuperação operacional.
- [ ] Integrar correção, validar fluxo completo autenticado e isolamento em dev, hml e prod, com rollback.

## 5. Fechamento e ambientes

- [ ] Validar funcionalmente em dev os fluxos restantes de cadastro, edição, permissões, financeiro, notificações e integração entre serviços, com dados sintéticos.
- [ ] Promover apenas versões validadas para hml e repetir testes autenticados, multi-tenant, compatibilidade e rollback.
- [ ] Promover para produção após hml, repetir verificações apropriadas, monitorar e confirmar paridade de versões e configuração.
- [ ] Testar o aplicativo Android instalado com WebView, autenticação, recuperação financeira, versões antigas e conexão; ADB não detectou aparelho na última consulta.
- [ ] Consolidar documentação, evidências, inventário de dados sintéticos criados em dev, decisões, commits, pushes e pendências operacionais; confirmar estado dos PRs e das esteiras.

## Revisão pelo GitHub

- [x] Instalar a App revisora e testar em branch isolada. O GitHub registrou o review e manteve o requisito de aprovação pendente. [Resultado](../../05-operations/github-app-revisao-piloto.md).
- [ ] Disponibilizar uma identidade revisora elegível nos repositórios em que a proteção exige aprovação.
- [x] Aplicar a janela temporária de zero aprovações nas regras de `develop` e `main` de shell, dashboard, clientes e procedimentos. A configuração anterior exigia uma aprovação em cada branch. A comparação antes e depois confirmou que só o número de aprovações mudou.
- [ ] Ao concluir as três frentes, restaurar uma aprovação nas oito regras. `lenin123` pode revisar PRs de outros autores quando elegível. Para PRs da própria conta, o GitHub exige outra identidade para registrar a aprovação.

## Promoções das esteiras e testes

- [x] Integrar os PRs de release após as publicações em dev. Este lote contém esteiras e testes do piloto, sem alteração de runtime. Homologação: [dashboard](https://github.com/vyracare/vyracare-app-dashboard-mfe/actions/runs/49532617338), [clientes](https://github.com/vyracare/vyracare-api-client/actions/runs/49532617866), [atendimentos](https://github.com/vyracare/vyracare-api-appointments/actions/runs/49532618319) e [API financeira](https://github.com/vyracare/vyracare-api-finance/actions/runs/49532618328).
- [x] Confirmar as quatro esteiras de homologação. A entrada Webpack do dashboard e os endpoints de saúde das três APIs responderam HTTP 200 após os deploys.
- [x] Integrar os quatro PRs para produção após as verificações de homologação. Esteiras: [dashboard](https://github.com/vyracare/vyracare-app-dashboard-mfe/actions/runs/49533290485), [clientes](https://github.com/vyracare/vyracare-api-client/actions/runs/49533292012), [atendimentos](https://github.com/vyracare/vyracare-api-appointments/actions/runs/49533291990) e [API financeira](https://github.com/vyracare/vyracare-api-finance/actions/runs/49533290294).
- [x] Confirmar o sucesso dos quatro deploys de produção. Depois da publicação, a entrada Webpack do dashboard e os endpoints de saúde das APIs de clientes, atendimentos e financeiro responderam HTTP 200. A validação autenticada permanece no checklist.

- [x] Publicar a revisão financeira atual em dev. A release do frontend segue pendente porque a instalação limpa é recusada no OIDC. [PR #72](https://github.com/vyracare/vyracare-app-finance-mfe/pull/72).
- [x] Reexecutar o CI de compatibilidade .NET 10 e 11 de procedimentos após a integração do gatilho à branch piloto. [PR #55](https://github.com/vyracare/vyracare-api-proceedings/pull/55) e [CI](https://github.com/vyracare/vyracare-api-proceedings/actions/runs/49531230385).
- [x] Conferir o runtime na AWS. As seis APIs permanecem em .NET 10 nos três ambientes.
- [ ] Configurar acesso de leitura dedicado ao tenancy. A política da organização desabilita deploy keys. O [PR #112](https://github.com/vyracare/vyracare-api-authentication/pull/112) aguarda o token restrito.

## Bloqueios observados

- O acesso ao IAM Access Analyzer foi restabelecido para a identidade local; a revisão das políticas reais e dos avisos continua pendente. [Evidência](access-analyzer-validado-2026-12-14.md).
- Tentativa anterior de criar recursos AWS temporários para o piloto Lambda foi rejeitada pela revisão automática com `blocked by policy`, sem detalhe adicional. Não contornar a rejeição.
- CI limpo do financeiro [falhou antes da instalação](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/49351867389): a AWS negou `sts:AssumeRoleWithWebIdentity` no contexto do PR; testes Angular e build permanecem pendentes.
- A consulta local ao CloudTrail foi negada em `cloudtrail:LookupEvents`, impedindo confirmar a role e o subject exatos da falha OIDC financeira. Um administrador deve conferir o evento negado e a política de confiança antes de ajustá-la.
- A revisão automática rejeitou a inicialização de smoke HTTP sintético financeiro antes da execução; o container preparado foi removido.
- O token padrão não acessou o repositório privado tenancy na [primeira execução](https://github.com/vyracare/vyracare-api-authentication/actions/runs/49419627522); uma [nova execução](https://github.com/vyracare/vyracare-api-authentication/actions/runs/49524717431) passou com segredo organizacional existente cujo escopo precisa ser revisado.
- Nenhum aparelho Android foi detectado pelo ADB. É necessário dispositivo autorizado ou emulador para evidência de WebView.

O checklist não fixa prazo: duração depende da resolução dos bloqueios, das validações e de eventuais falhas encontradas.
