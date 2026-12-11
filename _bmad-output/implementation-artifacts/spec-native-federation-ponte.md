---
title: Evoluir a ponte experimental Native Federation
type: refactor
created: 2026-12-03
status: in-review
route: dispatch
---

## Intencao

Evoluir a prova de conceito do host Native Federation e dos remotos Webpack para um incremento revisavel, mantendo os ambientes publicados protegidos. Substituir o carregador nativo depreciado por instancia injetavel, demonstrar o compartilhamento sem marcar bibliotecas nao carregadas e preparar os builds por ambiente.

## Limites

- Trabalhar nas branches experimentais; nao implantar ate validar CI/CD, artefatos, fallback, rollback e fluxo autenticado.
- Preservar login quando um remoto nao estiver disponivel e manter separacao entre dev, hml e prod.
- Nao presumir que URLs de artefatos Native Federation ou regras CloudFront ja estejam provisionadas.

## Tarefas

- [x] Usar a instancia retornada por `initFederation` no carregamento do dashboard e testar falhas.
- [x] Pré-carregar e validar os compartilhados antes de sinaliza-los como carregados; testar ausencia, erro e identidade.
- [x] Adaptar configuracoes de build/serve e tornar explicito o contrato de URLs por ambiente sem publicar artefatos ficticios.
- [x] Preparar estrategia de CI/CD, compatibilidade dos dois formatos de remoto e rollback.
- [x] Executar builds, testes e navegador com dados sinteticos e registrar evidencias e limitacoes.
- [ ] Commit e push de branches experimentais e documentacao no vyracare-spec-driven.

## Criterios de aceite

Dado dashboard indisponivel, quando o usuario abre login, a pagina permanece disponivel. Dada uma biblioteca compartilhada ausente ou com falha, a ponte falha de modo explicito e nao afirma que foi carregada. Dado o host e os remotos de teste, as cinco areas abrem sem multiplas instancias de Angular ou erros de runtime. Dado um build, suas URLs nao misturam ambientes. Um build isolado ou teste simulado nao comprova implantacao.

## Resultado e pendências

A ponte e as configurações foram validadas em branches experimentais. Os endereços nativos de dev, hml e prod permanecem vazios até que existam artefatos publicados; essas branches não estão prontas para implantação. A estratégia de entrega foi documentada, mas o empacotamento duplo e sua execução no GitHub Actions ainda precisam ser implementados e validados. Persistem revisão técnica independente, testes autenticados, CDN e rollback. O registro detalhado está em [piloto](../../02-architecture/native-federation-piloto.md) e [estratégia de entrega](../../03-delivery/native-federation-estrategia-entrega.md).

## Preparação do resolvedor no shell — 08/12/2026

O [PR 132](https://github.com/vyracare/vyracare-app-shell/pull/132), commit `1ae3794`, adiciona o resolvedor de referências versionadas e seus testes, sem alterar rotas ou ativar remotos nativos. O build Webpack dev e 143 testes passaram localmente, e o [CI 48138142236](https://github.com/vyracare/vyracare-app-shell/actions/runs/48138142236) passou. O build emitiu aviso de arquivo ainda não utilizado; as actions existentes emitiram avisos de runtime Node 20.

O PR aguarda revisão independente exigida pelo GitHub. Nenhum merge ou deploy ocorreu nesta etapa; a integração do resolvedor às rotas, a publicação nativa e os testes autenticados continuam pendentes.

## Atualização de estado — 11/12/2026

O PR 132 foi integrado em `ca514996` em 09/12/2026; as referências anteriores à espera de revisão descrevem aquele momento e não o estado atual. O incremento prepara o resolvedor e não ativa Native Federation nas rotas. A ativação, os testes autenticados, a publicação versionada e o rollback continuam pendentes conforme a [estratégia de entrega](../../03-delivery/native-federation-estrategia-entrega.md).

## Limite de leitura da referência nativa — 11/12/2026

O [PR experimental 135 do shell](https://github.com/vyracare/vyracare-app-shell/pull/135) limita a leitura do ponteiro a 4096 bytes durante o consumo do stream, rejeita `Content-Length` acima do limite, cancela a leitura excedente e interrompe a requisição em caso de erro. Os testes incluem conteúdo multibyte, limite por cabeçalho e cancelamento; a suíte local passou com 145 testes usando Node 25.2.1 e dependências da instalação local. A [esteira 48829145410](https://github.com/vyracare/vyracare-app-shell/actions/runs/48829145410) usa Node 24.15 e registra a validação limpa. O PR aponta para uma branch experimental e não ativa o resolvedor ou publica nos ambientes; não substitui os testes de CDN, rollback e autenticação.

A execução 48829145410 passou com build e testes em Linux. O PR 135 foi integrado exclusivamente à branch experimental `experiment/native-release-base` em `459782ac`; não houve merge em `develop` nem deploy. A ativação do resolvedor e a validação de entrega permanecem pendentes.

## Proteção do ponteiro no piloto de cinco remotos — 11/12/2026

O [PR experimental 136](https://github.com/vyracare/vyracare-app-shell/pull/136), commit `4019da4`, aplica ao shell nativo do piloto a leitura limitada de ponteiros validada no PR 135. Localmente, com Node 25.2.1 e dependências reaproveitadas de outra cópia (lockfile não idêntico), passaram 154 testes e o build nativo de desenvolvimento. Um ensaio Chromium com sessão sintética abriu dashboard, pacientes, funcionários, procedimentos e financeiro sem erros de navegação; usou artefatos locais previamente disponíveis, cuja procedência não foi reconferida nesta execução, e bloqueou ou simulou chamadas externas.

A [esteira 48830410565](https://github.com/vyracare/vyracare-app-shell/actions/runs/48830410565) registra build e testes com instalação própria em Linux e Node 24. Os ensaios não validam autenticação real, persistência, CDN, rollback operacional ou aplicativo instalado. O PR tem base experimental e não publica nos ambientes.

A execução 48830410565 passou com build e testes em Linux. O PR 136 foi integrado exclusivamente à branch experimental do shell em `f2500158`; não houve merge em `develop` nem publicação. As limitações de autenticação, artefatos, CDN, rollback e dispositivo permanecem.

## Pacotes rastreáveis para o teste dos cinco remotos — 11/12/2026

Os artefatos `angular-dist` de [dashboard 47149159798](https://github.com/vyracare/vyracare-app-dashboard-mfe/actions/runs/47149159798), [pacientes 47649479533](https://github.com/vyracare/vyracare-app-user-mfe/actions/runs/47649479533), [perfil 47397736629](https://github.com/vyracare/vyracare-app-profile-mfe/actions/runs/47397736629), [procedimentos 47648097136](https://github.com/vyracare/vyracare-app-proceedings-mfe/actions/runs/47648097136) e [financeiro 47650915846](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/47650915846) foram novamente baixados do GitHub Actions. As execuções estavam concluídas com sucesso e os commits retornados pela API corresponderam aos manifestos. Todos eram `dev`; a conferência dos arquivos declarados e SHA-256 passou em 64, 64, 63, 64 e 62 arquivos, respectivamente. O pacote financeiro usado nesta repetição corresponde a `ca78deb`, diferente do pacote local usado no ensaio anterior.

O script [verify-native-pilot-packages.cjs](../../05-operations/scripts/verify-native-pilot-packages.cjs) repete a conferência local para esses commits. Para reproduzir, use `gh run download <run> --repo vyracare/<repositorio> --name angular-dist --dir <raiz>/<nome>` com os cinco runs acima, usando os diretórios `dashboard`, `user`, `profile`, `proceedings` e `finance`; depois execute `node 05-operations/scripts/verify-native-pilot-packages.cjs <raiz>`. Confirme separadamente no GitHub que cada run pertence ao repositório esperado e concluiu com sucesso: o script confere a consistência interna do manifesto com commits fixados, mas não autentica por si só a origem ou o digest do arquivo ZIP.

Com o shell experimental `4019da4`, esses cinco pacotes rebaixados abriram as cinco áreas no Chromium mobile na mesma sessão sintética; respostas de API foram simuladas e a rede externa bloqueada. O build local usou Node 25.2.1 e dependências reaproveitadas; o CI limpo do shell passou separadamente em Linux/Node 24. Essa evidência não cobre sessão real, permissões do servidor, dados, CDN, rollback ou aplicativo instalado. Nenhum ambiente foi alterado.

## CI reproduzível para cinco remotos — 11/12/2026

O [PR experimental 137](https://github.com/vyracare/vyracare-app-shell/pull/137) prepara uma esteira sem deploy que compila o shell nativo em Node 24, consulta o sucesso e commit das cinco execuções fixadas, baixa os respectivos pacotes, verifica arquivos e hashes usando a revisão `19c4f50` deste repositório e abre as cinco áreas no Chromium com sessão sintética e rede externa bloqueada. A primeira [execução 48835773295](https://github.com/vyracare/vyracare-app-shell/actions/runs/48835773295) passou pelo build, mas recebeu HTTP 404 ao consultar o CI financeiro com o token padrão do GitHub. O commit `3ce7e84` usa a credencial já configurada para leitura entre repositórios; a [execução 48835974439](https://github.com/vyracare/vyracare-app-shell/actions/runs/48835974439) registra o resultado. O token é fornecido como segredo somente à etapa de download e não é impresso.

O ensaio é sintético e depende da disponibilidade dos artefatos fixados; não valida login real, persistência, CDN, rollback ou aplicativo instalado. A conferência dos hashes do manifesto não autentica por si só o digest do ZIP nem é uma assinatura de fornecimento. A branch e o PR são experimentais e não publicam em ambientes.

A execução 48835974439 passou: os cinco runs e commits fixados foram conferidos, os hashes declarados passaram e o Chromium navegou pelas cinco áreas com dados sintéticos. O PR 137 foi integrado apenas à branch experimental em `c996a01`. O [PR 138](https://github.com/vyracare/vyracare-app-shell/pull/138) prepara o gatilho em atualizações dessa branch; a [execução 48836373073](https://github.com/vyracare/vyracare-app-shell/actions/runs/48836373073) registra sua validação. Embora o arquivo inclua `workflow_dispatch`, a execução manual depende do registro do workflow na branch padrão do GitHub e não foi comprovada aqui. A automação depende dos artefatos fixados, que possuem prazo de retenção, e não representa deploy.

A execução 48836373073 passou na branch de teste do gatilho. O PR 138 foi integrado à branch piloto em `1c0fd7f4`, iniciando automaticamente a [execução 48836582113](https://github.com/vyracare/vyracare-app-shell/actions/runs/48836582113) no destino. A verificação automática continua usando artefatos de CI fixados e sujeitos à expiração; não publica artefatos nem comprova os fluxos reais.

A execução automática pós-merge 48836582113 também passou na branch piloto, confirmando o gatilho e o fluxo sintético completo nessa revisão.

## Isolamento de falhas dos remotos nativos — 11/12/2026

O [PR experimental 139](https://github.com/vyracare/vyracare-app-shell/pull/139), commit `3b95d61`, acrescenta ao teste Chromium dois cenários para cada um dos cinco remotos: ponteiro indisponível e ponteiro que indica origem não autorizada. O teste verifica erro controlado, ausência de requisição à origem não autorizada, preservação do login e, para os remotos carregados sob demanda, acesso ao dashboard antes e depois da falha. Os dez cenários passaram localmente com pacotes dev previamente conferidos, sessão sintética e rede externa bloqueada ou simulada. O build local usou Node 25 e dependências reaproveitadas.

A [execução 48837572445](https://github.com/vyracare/vyracare-app-shell/actions/runs/48837572445) registra o resultado da instalação e do teste automatizado no Linux com Node 24. Esses ensaios não validam CORS/CSP reais, falhas de CDN, sessão autenticada real, dados ou aplicativo instalado; não houve publicação nos ambientes.

A execução 48837572445 passou no Linux com Node 24, incluindo os dez cenários de indisponibilidade e referência inválida. O PR 139 foi integrado somente à branch experimental em `e9fbdb50`, iniciando a [execução pós-merge 48837941432](https://github.com/vyracare/vyracare-app-shell/actions/runs/48837941432). As limitações acima continuam aplicáveis; nenhum deploy ocorreu.

A execução pós-merge 48837941432 também passou, confirmando os cenários na branch piloto integrada.
