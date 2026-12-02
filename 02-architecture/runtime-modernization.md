# Modernizacao de Runtimes e Frameworks

Auditoria realizada em 11 de novembro de 2026 para definir a evolucao dos frontends Angular e das APIs .NET sem romper Module Federation, Design System, esteiras ou AWS Lambda.

## Estado encontrado

### Frontend

- shell, MFEs e template usam Angular `20.3`;
- o Design System usa Angular CLI `20.3.13` e TypeScript `5.8`, enquanto as aplicacoes usam TypeScript `5.9`;
- as aplicacoes usam Jest `29` e `jest-preset-angular` entre `14.1` e `14.6`;
- o shell usa `@angular-architects/module-federation` `20.x`;
- o ambiente local esta executando Node `25.2.1`, uma linha impar e fora das faixas suportadas pelo Angular 22;
- existem versoes diferentes do Design System entre os MFEs, embora o shell compartilhe uma instancia singleton em runtime.

Em 11 de novembro de 2026, a versao estavel mais recente publicada no npm e Angular `22.2.6`. Angular 22 exige Node `^22.22.3`, `^24.15.0` ou `^26.0.0`, TypeScript `>=6.0 <6.1` e RxJS `^6.5.3` ou `^7.4.0`. Angular 20 permanece em LTS somente ate 28 de novembro de 2026.

Fontes oficiais:

- [Angular: versionamento e suporte](https://angular.dev/reference/releases)
- [Angular: compatibilidade de Node, TypeScript e RxJS](https://next.angular.dev/reference/versions)
- [Angular Update Guide](https://angular.dev/update)

### Backend

- todas as APIs e o template apontam para `net10.0`;
- as funcoes AWS Lambda usam o runtime gerenciado `dotnet10`;
- a maquina possui SDKs `8.0.421` e `10.0.301`, sem `global.json` comum;
- ha divergencia de dependencias entre APIs e template, inclusive MongoDB Driver `2.24` no template e `3.12` nas APIs;
- pacotes de teste e integracao AWS tambem estao em versoes diferentes.

.NET 11 foi publicado em 10 de novembro de 2026 como STS. .NET 10 continua LTS, esta na versao de runtime `10.0.15` e possui suporte ate novembro de 2028. O AWS Lambda oferece runtime gerenciado `dotnet10` e nao oferece `dotnet11`; a politica da AWS prioriza runtimes .NET LTS.

Fontes oficiais:

- [.NET: politica e ciclo de suporte](https://dotnet.microsoft.com/en-us/platform/support/policy/dotnet-core)
- [.NET 11: downloads oficiais](https://dotnet.microsoft.com/en-us/download/dotnet/11.0)
- [AWS Lambda: runtimes suportados](https://docs.aws.amazon.com/lambda/latest/dg/lambda-runtimes.html)

## Decisao vigente

### Frontend: migrar para Angular 22

A migracao e recomendada e deve ocorrer antes do encerramento do LTS do Angular 20. Ela nao sera feita como uma substituicao mecanica simultanea em todos os repositorios.

Ordem de migracao:

1. padronizar Node `24` LTS em versao compativel (`>=24.15`) nas maquinas e esteiras;
2. atualizar o template Angular e confirmar o caminho Angular 20 -> 21 -> 22 com `ng update`;
3. atualizar o Design System, seus peers, Jest e Storybook; publicar uma nova major do pacote;
4. atualizar o shell e Module Federation, mantendo o shell como fornecedor da instancia singleton;
5. atualizar um MFE piloto e executar teste integrado shell + remoto;
6. atualizar os demais MFEs em ondas pequenas;
7. atualizar templates e esteiras somente depois que o caminho estiver comprovado;
8. promover por `dev`, `hml` e `prod`, com rollback por artefato.

Cada onda deve validar build, testes, carregamento de `remoteEntry`, navegacao direta, guards, Design System singleton, mobile responsivo e bundle de producao.

Depois da compatibilidade basica, a revisao de uso do framework deve priorizar:

- zoneless real, removendo o carregamento residual de Zone.js e seus alertas nos testes;
- signals para estado local derivado, sem converter indiscriminadamente streams HTTP ou eventos complexos;
- `takeUntilDestroyed` e APIs de lifecycle do Angular para evitar subscriptions manuais;
- control flow nativo e `@defer` em areas pesadas quando houver ganho mensuravel;
- standalone components e lazy loading por rota;
- clientes HTTP tipados e tratamento consistente de loading, vazio e erro;
- preservacao das regras de componentes macro no Design System.

Recursos experimentais nao entram no baseline de producao apenas por serem novos. A adocao exige estabilidade, caso de uso e teste de regressao.

### Backend: permanecer em .NET 10 LTS

O backend nao deve migrar para `net11.0` enquanto depender do runtime gerenciado do Lambda. Usar .NET 11 exigiria runtime customizado ou imagem de container, aumentaria manutencao e nao ampliaria a janela de suporte em relacao ao .NET 10 LTS.

A modernizacao do backend deve:

1. atualizar o SDK .NET 10 e os patches ASP.NET Core para a linha `10.0.15` ou posterior compativel;
2. adicionar `global.json` para reproduzir builds locais e de CI;
3. centralizar versoes comuns com `Directory.Packages.props` depois de validar todos os repositorios;
4. atualizar dependencias por familias, separando patches de majors com breaking changes;
5. alinhar template e APIs na mesma major do MongoDB Driver;
6. atualizar pacotes AWS Lambda e AWS SDK com testes de serializacao, Parameter Store e cold start;
7. rever Swashbuckle, JWT, testes e analyzers sem misturar todas as majors em um unico incremento;
8. manter `dotnet10` no Terraform e nas funcoes ate existir suporte gerenciado e uma decisao arquitetural para uma futura LTS.

## Ondas propostas

| Onda | Escopo | Saida esperada |
|---|---|---|
| 1 | Baseline e toolchains | Node LTS fixado, SDK .NET 10 fixado, matrizes de CI atualizadas |
| 2 | Design System Angular 22 | pacote major publicado e catalogo validado |
| 3 | Shell + MFE piloto | Module Federation e navegacao integrados em Angular 22 |
| 4 | Demais MFEs e template | todos os frontends alinhados e sem Zone.js residual |
| 5 | Patches .NET 10 | APIs, template e testes em dependencias compativeis atuais |
| 6 | Consolidacao | `dev`, `hml`, mobile WebView e producao validados |

## Onda 1 implementada

Em 12 de novembro de 2026, o baseline de toolchains foi aplicado:

- Node.js `24.15.0` foi fixado em `.nvmrc` e em `engines.node` (`>=24.15.0 <25`) no shell, nos MFEs, no Design System, no app mobile e no template Angular;
- as esteiras Angular, mobile e os workflows locais que configuram Node passaram a usar `24.15.0` e `actions/setup-node@v4` onde aplicavel;
- o SDK .NET `10.0.404` foi fixado por `global.json`, com `rollForward: latestPatch`, no template e em todas as APIs;
- as esteiras .NET passaram a instalar explicitamente o SDK `10.0.404`, mantendo `net10.0` e o runtime Lambda `dotnet10`;
- o template Angular deixou de declarar diretamente `@module-federation/enhanced` e `@module-federation/runtime-core`; esses pacotes sao internos da integracao e a declaracao duplicava o Webpack, causando incompatibilidade no build;
- o lockfile do template foi reconciliado com npm `11.12.1` e validado por instalacao limpa.

Validacoes da onda:

- builds aprovados no dashboard, finance, proceedings, profile, user, shell e Design System com Node `24.15.0`;
- testes e bootstrap mobile aprovados;
- instalacao limpa do template Angular aprovada; o build do template bruto continua intencionalmente indisponivel ate a substituicao dos placeholders de geracao;
- testes aprovados nas APIs authentication, client, finance, proceedings, tenancy e appointments com SDK `10.0.404`;
- o template .NET bruto resolve o SDK correto, mas somente compila depois que seus placeholders de nome e recurso forem materializados.

O Node `25` eventualmente instalado na maquina nao define mais o baseline do produto. Desenvolvedores e CI devem selecionar a versao indicada em `.nvmrc`.

## Onda 2 implementada

Em 12 de novembro de 2026, o `vyracare-design-system` foi migrado, em sequencia, de Angular 20 para Angular 21 e Angular 22 por meio das migrations oficiais do Angular CLI.

Baseline entregue:

- Angular, Angular CLI e `ng-packagr` `22.2.6`;
- TypeScript `6.0.3`;
- Storybook `10.6.7`;
- Jest e ambiente JSDOM `30.5.2`, `jest-preset-angular` `17.0.3` e `@types/jest` `30.0.0`;
- peer dependencies publicas do pacote em Angular `^22.0.0`;
- playground e testes configurados para execucao zoneless, sem carregar Zone.js no bootstrap da aplicacao;
- control flow nativo aplicado pelas migrations oficiais;
- configuracao TypeScript atualizada para `moduleResolution: Bundler` e caminhos relativos compativeis com TypeScript 6.

A alteracao de peer dependency de Angular 20 para Angular 22 e breaking change. A major `2.0.0` foi publicada no CodeArtifact ao concluir a onda; consumidores Angular 20 permanecem na major `1.x` ate a respectiva onda de migracao.

Validacoes da onda:

- 43 suites e 153 testes aprovados, com cobertura global de statements em `97,52%`;
- build da biblioteca Angular aprovado;
- build de producao do playground aprovado;
- build estatico do Storybook aprovado;
- arvore de dependencias diretas valida por `npm ls`;
- auditoria das dependencias de producao sem vulnerabilidades conhecidas.

Excecoes temporarias e divida controlada:

- `@angular-devkit/build-angular` e `zone.js` continuam como dependencias de desenvolvimento porque o builder Angular do Storybook ainda os declara como peers; eles nao sao carregados pelo playground nem pela configuracao zoneless dos testes;
- `@angular/platform-browser-dynamic` permanece somente para satisfazer o peer do Storybook;
- a esteira nao pode instalar com `--omit=optional`: Angular 22 e `ng-packagr` dependem dos bindings nativos opcionais do Rolldown para a plataforma do runner;
- o `@storybook/test-runner` legado permanece enquanto os testes de stories forem migrados para a integracao Playwright/Vitest suportada pelo Storybook; `@storybook/testing-library`, que estava sem uso, foi removido;
- os alertas de tamanho de bundle do catalogo Storybook e de arquivos de teste incluidos em sua compilacao sao internos ao catalogo e nao afetam o bundle publicado da biblioteca.

## Onda 3 implementada

Em 12 de novembro de 2026, o `vyracare-app-shell` e o `vyracare-app-profile-mfe` foram migrados, em sequencia, de Angular 20 para Angular 21 e Angular 22 pelas migrations oficiais do Angular CLI. O profile foi escolhido como MFE piloto por exercitar formularios, rotas protegidas, consumo do Design System e carregamento remoto.

Baseline entregue nos dois consumidores:

- Angular e Angular CLI `22.2.6`, Angular Material/CDK `22.2.7` no shell e TypeScript `6.0.3`;
- `@angular-architects/module-federation` `22.0.0` e `@angular-builders/custom-webpack` `22.0.1`;
- `@vyracare/design-system` `2.0.0`, compartilhado pelo shell como singleton;
- Jest e JSDOM `30.5.2` com `jest-preset-angular` `17.0.3`;
- execucao zoneless, sem Zone.js na aplicacao ou nos testes;
- control flow nativo e configuracoes de compilador aplicadas pelas migrations oficiais;
- remocao de dependencias redundantes de Module Federation, Karma, Jasmine, `ngx-build-plus` e `platform-browser-dynamic` sem uso;
- reload da pagina encapsulado por token injetavel, permitindo teste em JSDOM 30 e mantendo seguranca para SSR;
- testes de polling convertidos de `fakeAsync` baseado em Zone.js para timers controlados pelo Jest.

Validacoes da onda:

- instalacao limpa por `npm ci --legacy-peer-deps` aprovada nos dois repositorios;
- build de desenvolvimento e build de producao aprovados no shell e no profile;
- 16 suites e 113 testes aprovados no shell, com `97,44%` de statements e `90,96%` de branches;
- 6 suites e 30 testes aprovados no profile, com `99,49%` de statements e `90,19%` de branches;
- `remoteEntry.js` do profile gerado em producao com `7,82 kB`, expondo `./Routes` e `./App`;
- prova HTTP local aprovada: shell em `4200` e remote em `4203` responderam `200` e o contrato do remote foi encontrado;
- arvore direta aprovada por `npm ls` e auditoria de dependencias de producao sem vulnerabilidades conhecidas nos dois projetos;
- pipeline de feature do shell alinhado ao reusable workflow Angular.

Excecoes temporarias e divida controlada:

- o Module Federation tradicional permanece sobre Webpack e `@angular-builders/custom-webpack`; Angular 22 marca esse builder como depreciado. A migracao para Application Builder deve ser feita junto com uma avaliacao de Native Federation, sem misturar essa troca estrutural com a atualizacao de framework;
- `extractLicenses` permanece desabilitado no shell e no profile porque o plugin de licencas do builder Webpack falha durante o build Angular 22. Dependencias e licencas continuam rastreaveis pelos manifests e lockfiles, mas a geracao de arquivo agregado precisa ser restaurada na migracao para o builder moderno;
- o dev-server Webpack responde a raiz e aos assets, mas nao aplica fallback para uma URL profunda requisitada diretamente, como `/login`. CloudFront deve continuar configurado para fallback SPA; a validacao local de navegacao direta deve ser refeita ao migrar o builder;
- os builds locais registraram aviso porque a maquina estava em Node `25.2.1`; o contrato dos projetos e das esteiras permanece Node `24.15.0`, que e a linha LTS suportada;
- o profile ainda possui alerta de budget no SCSS de cadastro de funcionario (`4,77 kB` contra aviso de `4 kB`) e arquivos SSR/environments incluidos sem uso. Esses alertas nao bloqueiam a onda, mas devem ser tratados antes da consolidacao.

## Onda 4A: Finance

Em 12 de novembro de 2026, o MFE Finance foi migrado de Angular 20 para 22 pelas migrations oficiais, mantendo Module Federation 22 e Design System 2.0. A execucao dos testes e zoneless. A validacao ocorreu em copia isolada fora do OneDrive com Node 24.15.0: 10 suites e 23 testes passaram, o build de producao gerou `remoteEntry.js` e a instalacao limpa pelo lockfile foi aprovada. A auditoria das dependencias de producao, apos atualizacao do lockfile, nao apresentou vulnerabilidades conhecidas.

As excecoes de Webpack e extracao de licencas descritas na onda 3 tambem se aplicam ao Finance. O teste funcional integrado ao shell, permissoes e telas financeiras permanece necessario antes da promocao para dev. A instalacao do lockfile original falhava por uma dependencia ausente; o lockfile foi reconciliado nesta onda.

Uma segunda instalacao limpa do lockfile final foi aprovada com Node 24.15.0. O servidor local do Finance compilou e respondeu `200` em `remoteEntry.js`, com as exposicoes `./Routes` e `./App`. A inspecao das rotas confirmou guards de leitura e de escrita, mas nao substitui o teste funcional autenticado no navegador. O repositorio privado `vyracare/vyracare-app-finance-mfe` foi criado e o commit de migracao enviado na branch de feature; na ocasiao, as Actions permaneciam desativadas ate a configuracao de credenciais e infraestrutura.

## Onda 4B: Dashboard

O MFE Dashboard foi migrado de Angular 20 para Angular 22 e Design System 2 usando as migrations oficiais intermediarias e Module Federation 22. Os testes usam ambiente zoneless e timers do Jest. Em copia isolada com Node 24.15.0, passaram 37 testes em 9 suites, build de producao, instalacao limpa pelo lockfile e auditoria de dependencias de producao. O build gerou `remoteEntry.js`. As excecoes de Webpack e extracao de licencas da onda 3 tambem se aplicam; a validacao funcional autenticada junto ao shell ainda e necessaria antes da promocao.

## Onda 4C: Procedimentos

O MFE de Procedimentos foi migrado para Angular 22 e Design System 2 com as migrations oficiais e Module Federation 22. Em copia isolada com Node 24.15.0 passaram 19 testes em 5 suites, build de producao, instalacao limpa pelo lockfile e auditoria de dependencias de producao. O build gerou `remoteEntry.js`. As excecoes de Webpack e extracao de licencas descritas na onda 3 permanecem, assim como a necessidade de validacao funcional autenticada com o shell antes da promocao.

## Onda 4D: Pacientes

O MFE de Pacientes foi migrado para Angular 22 e Design System 2 com as migrations oficiais e Module Federation 22. Em copia isolada com Node 24.15.0 passaram 38 testes em 10 suites, build de producao, instalacao limpa pelo lockfile e auditoria de dependencias de producao. O build gerou `remoteEntry.js`. O SCSS da listagem atingiu 4,62 kB, acima do limite de aviso de 4 kB, e arquivos legados de funcionario e SSR foram apontados como nao utilizados; sua remocao requer avaliacao separada. As excecoes de Webpack e extracao de licencas da onda 3 e a validacao funcional autenticada com o shell permanecem pendentes antes da promocao.

## Onda 4E: template Angular

O template Angular foi atualizado para Angular 22, Design System 2 e Module Federation 22. O remoto gerado expoe `./App` e `./Routes` como modulos e compartilha Angular e Design System como singletons. A substituicao de placeholders exclui `.git`, dependencias e artefatos. Uma copia gerada pelo proprio script passou em `npm ci`, build de producao e dois testes com Node 24.15.0; a auditoria de dependencias de producao nao apontou vulnerabilidades conhecidas. O CI do template gera um projeto antes de compilar e testar. Permanecem as excecoes de Webpack e licencas da onda 3 e a validacao integrada antes da promocao.

## Onda 5A: API Finance

Em 26 de novembro de 2026, a API Finance permaneceu em .NET 10 e atualizou `Microsoft.AspNetCore.Authentication.JwtBearer` de 10.0.9 para 10.0.15 e `MongoDB.Driver` de 3.12.0 para 3.14.1. Com o SDK 10.0.404 instalado isoladamente, os 11 testes passaram antes e depois da alteracao; a auditoria NuGet, incluindo dependencias transitivas, nao encontrou vulnerabilidades conhecidas. A execucao real em Lambda e a integracao com MongoDB permanecem para validacao em ambiente controlado. Atualizacoes de major de AWS SDK, Lambda e Swagger serao tratadas separadamente.

## Onda 5B: API de agendamentos

A API de agendamentos permanece em .NET 10 e atualizou `Microsoft.AspNetCore.Authentication.JwtBearer` de 10.0.9 para 10.0.15 e `MongoDB.Driver` de 3.12.0 para 3.14.1. Com SDK 10.0.404, os sete testes passaram antes e depois da atualizacao; a auditoria NuGet incluindo dependencias transitivas nao encontrou vulnerabilidades conhecidas. A integracao real com MongoDB e a execucao em Lambda devem ser validadas em ambiente controlado antes da promocao.

## Onda 5C: API de clientes

A API de clientes permanece em .NET 10 e atualizou `Microsoft.AspNetCore.Authentication.JwtBearer` para 10.0.15, `MongoDB.Driver` para 3.14.1 e `System.IdentityModel.Tokens.Jwt` para 8.19.2, minimo exigido pelo JwtBearer atualizado. Com SDK 10.0.404, os 16 testes passaram antes e depois da atualizacao; a auditoria NuGet incluindo transitivos nao encontrou vulnerabilidades conhecidas. A integracao real com MongoDB e a execucao em Lambda permanecem para validacao em ambiente controlado antes da promocao.

## Onda 5D: API de autenticacao

A API de autenticacao permanece em .NET 10 e atualizou `Microsoft.AspNetCore.Authentication.JwtBearer` para 10.0.15, `MongoDB.Driver` para 3.14.1 e `System.IdentityModel.Tokens.Jwt` para 8.19.2. Com SDK 10.0.404, os 20 testes passaram antes e depois da atualizacao; a auditoria NuGet incluindo transitivos nao encontrou vulnerabilidades conhecidas. Login, emissao e validacao de tokens, integracao real com MongoDB e execucao Lambda devem ser validados em ambiente controlado antes da promocao.

## Onda 5E: API de procedimentos

A API de procedimentos permanece em .NET 10 e atualizou `Microsoft.AspNetCore.Authentication.JwtBearer` para 10.0.15, `MongoDB.Driver` para 3.14.1 e `System.IdentityModel.Tokens.Jwt` para 8.19.2. Com SDK 10.0.404, os cinco testes passaram antes e depois da atualizacao; a auditoria NuGet incluindo transitivos nao encontrou vulnerabilidades conhecidas. A branch de feature parte da release local existente, que ja continha commits ainda ausentes de `develop`; o PR deve ser revisado nesse contexto. A integracao real com MongoDB e a execucao em Lambda permanecem para validacao em ambiente controlado.

## Onda 5F: API de tenancy

A API de tenancy permanece em .NET 10 e atualizou `Microsoft.AspNetCore.Authentication.JwtBearer` para 10.0.15, `MongoDB.Driver` para 3.14.1 e `System.IdentityModel.Tokens.Jwt` para 8.19.2. Em copia limpa da branch, com SDK 10.0.404, os cinco testes passaram e a auditoria NuGet incluindo transitivos nao encontrou vulnerabilidades conhecidas. Uma alteracao local preexistente em `MongoIndexInitializer.cs` foi preservada e nao faz parte do commit nem da validacao isolada. Integracao real com MongoDB, isolamento entre tenants e Lambda requerem validacao controlada antes da promocao.

Na verificacao posterior, em 27 de novembro de 2026, o commit anterior de tenancy falhou ao iniciar em Development: o servico hospedado singleton consumia `IMongoDatabase` com escopo. A correcao local preexistente, que cria um escopo no inicializador de indices, foi validada com MongoDB 7 e SDK 10.0.404 em conteineres isolados e acompanhada de teste de regressao com validacao de escopos; os seis testes passaram. Em integracao HTTP real entre autenticacao, tenancy e financeiro, passaram cadastro e login de dois proprietarios, isolamento de lancamentos entre as empresas, criacao de tres parcelas e leitura de notificacao. Tokens locais assinados com chave exclusiva do teste verificaram negacao sem permissao e acesso financeiro apenas para leitura. Nenhum dado ou credencial real foi usado. As outras APIs, Lambda, fluxos completos de interface e permissoes por usuarios reais continuam pendentes de validacao.

Em uma segunda rodada isolada com MongoDB 7, as APIs de agendamentos, pacientes e procedimentos iniciaram em Development. Testes HTTP com identidades sinteticas verificaram negacao sem autenticacao e sem contexto de empresa, criacao, consulta e isolamento de listagem e consulta por identificador entre duas empresas. Antes da correcao, a API de procedimentos retornou a outra empresa um registro criado no teste; seu repositorio passou a registrar e filtrar `tenantId`, e o middleware passou a exigir as tres claims de contexto. Os sete testes automatizados da API de procedimentos passaram. A rodada nao cobre todos os endpoints, permissoes, operacoes concorrentes ou Lambda.

**Bloqueio de promocao de procedimentos:** documentos antigos sem `tenantId` nao sao associados automaticamente a qualquer empresa e deixam de aparecer nas consultas protegidas. Antes de implantar, inventariar os documentos no ambiente alvo, identificar o proprietario de cada registro por fonte confiavel, preparar e validar uma migracao auditavel por empresa, backup e rollback; nao atribuir registros em lote sem evidencia. A alteracao esta em branch e nao foi implantada. A API de procedimentos tem historico adicional na branch de migracao que requer revisao.

O procedimento de inventario somente de leitura esta em [procedimentos-inventario-legado.md](../03-delivery/procedimentos-inventario-legado.md). O script foi validado em MongoDB 7 isolado com registros sinteticos: identificou tenants ausentes e malformados, aceitou proposta parcial, rejeitou IDs duplicados e registros ja associados e deixou os documentos inalterados. A execucao posterior em desenvolvimento encontrou zero documentos em `proceedings`; a consulta deve ser repetida antes da promocao. O inventario nao executa a migracao e nao foi executado em homologacao ou producao.

## Onda 5G: template .NET

O template .NET permanece em `net10.0` e atualizou JwtBearer para 10.0.15, System.IdentityModel.Tokens.Jwt para 8.19.2 e MongoDB.Driver de 2.24.0 para 3.14.1. A validacao identificou que arquivos de feature, persistencia e testes tinham sido sobrescritos por definicoes duplicadas em alteracoes historicas; as implementacoes foram recuperadas do historico e adaptadas para evitar conflito entre o nome do recurso e o namespace. O projeto de testes foi excluido da compilacao da API principal. Uma API gerada pelo script compilou, passou em quatro testes e nao apresentou vulnerabilidades conhecidas na auditoria NuGet incluindo transitivos. O CI gera um projeto antes de testar e publicar o artefato de validacao. O teste com MongoDB real e Lambda permanece pendente antes de usar a atualizacao como baseline de producao.

## Auditoria de promocao das migracoes

Em 27 de novembro de 2026, os `package.json` das branches `develop` do shell e dos MFEs Dashboard, Profile, Procedimentos e Pacientes ainda declaravam Angular `^20.3.0`; suas migracoes Angular 22 permanecem em PRs de feature. A configuracao do Module Federation compartilha Angular como singleton com `strictVersion`, portanto a publicacao isolada de um shell Angular 22 com remotos Angular 20, ou vice-versa, pode impedir o carregamento. Push ou merge em `develop` aciona publicacao automatica em dev; a promocao deve ser coordenada, com ambiente isolado ou janela controlada, validacao dos cinco remotos, rollback por artefato e verificacao da experiencia mobile. Nao se deve considerar um `remoteEntry.js` acessivel por HTTP como prova de navegacao autenticada.

Os PRs de shell e Dashboard apresentavam CI aprovado, mas exigiam revisao no GitHub. Existem PRs de release anteriores com conflitos e historicos diferentes; devem ser revisados individualmente, sem sobrescrever branches nem ignorar protecoes. A API de procedimentos possui uma branch de feature baseada em release com commits anteriores adicionais. Em 30 de novembro, as Actions do MFE Finance foram habilitadas, a role OIDC restrita ao CI foi configurada e a infraestrutura S3/CloudFront de dev foi provisionada. Credencial de deploy, publicacao do artefato e `financeRemoteEntry` em dev ainda precisam ser configurados e validados.

A matriz de PRs, commits verificados, checks e dependencias de publicacao esta em [promocao-modernizacao-dev.md](../03-delivery/promocao-modernizacao-dev.md). O push do shell em `develop` tambem habilita publicacao de atualizacao mobile e deve ser considerado no planejamento.

### Verificacao integrada local Angular 22

Em 27 de novembro de 2026, copias isoladas dos commits locais do shell e dos cinco MFEs foram instaladas com seus lockfiles e Node 24, sem utilizar a base existente. Os seis servidores compilaram; com o shell na porta 4300 e os remotos nas portas 4301 a 4305, as paginas Dashboard, Pacientes, Funcionarios, Procedimentos e Financeiro renderizaram no Chrome headless. O teste usou token sintetico e respostas HTTP simuladas: verifica carregamento e renderizacao inicial, nao login real, autorizacao do backend, operacoes financeiras ou integracao com MongoDB.

Sem configuracao adicional, os dev-servers dos remotos nao enviaram `Access-Control-Allow-Origin`, impedindo o navegador de importar `remoteEntry.js`. A verificacao acima utilizou `--headers 'Access-Control-Allow-Origin=*'` somente nesses servidores locais isolados. A configuracao dos ambientes publicados deve permitir explicitamente as origens apropriadas e ser verificada separadamente; esse teste nao valida o CORS da AWS.

O navegador tambem registrou `Cannot use 'import.meta' outside a module`: o HTML de desenvolvimento do shell carregava `styles.js` como script classico, embora o arquivo gerado contivesse `import.meta`. A correcao na branch de migracao define o caminho dos assets do shell como `/` no servidor local e preserva `publicPath: auto` nas configuracoes de build publicado. Em nova verificacao com os cinco remotos, as cinco paginas renderizaram sem erros de console; passaram tambem 113 testes do shell e o build de producao. O teste continua usando CORS configurado apenas nos remotos locais, token sintetico e APIs simuladas. A promocao coordenada continua condicionada a revisao dos PRs e a validacao funcional real, incluida a experiencia mobile.

## Revisao das versoes em 30 de novembro de 2026

O Angular estavel mais recente identificado no registry era `22.3.0`; os consumidores e o Design System estavam em `22.2.6`, iniciando-se uma nova atualizacao coordenada. Angular e CLI devem permanecer alinhados e o compartilhamento singleton do Module Federation exige teste conjunto antes de qualquer promocao. No Design System, a migracao oficial para 22.3 preservou os peers Angular `^22.0.0` e adicionou `@angular-devkit/core` explicito para o Storybook. Em validacao local passaram 153 testes, build da biblioteca, playground e Storybook; o [PR 1](https://github.com/vyracare/vyracare-design-system/pull/1) obteve CI aprovado. As atualizacoes das aplicacoes e do template ainda precisam ser concluidas e verificadas individualmente.

O .NET 11 e a versao mais recente da [Microsoft](https://dotnet.microsoft.com/en-us/platform/support/policy), mas a [AWS Lambda](https://docs.aws.amazon.com/lambda/latest/dg/lambda-runtimes.html) lista o `dotnet10` como runtime gerenciado .NET mais recente e nao oferece runtime gerenciado .NET 11. As seis APIs continuam em .NET 10 LTS, com JwtBearer 10.0.15 e SDK 10.0.404, evitando alterar o modelo de implantacao para runtime proprio. A possibilidade de .NET 11 com runtime proprio requer decisao e validacao especificas; nao deve ser tratada como uma simples atualizacao de pacote.

Na verificacao inicial de dev, as telas Dashboard, Pacientes, Funcionarios, Procedimentos e Financeiro carregaram em navegador sem erros de console com dados e token sinteticos e chamadas de API interceptadas. Os endpoints de pacientes, procedimentos, agendamentos e financeiro retornaram `401` sem credenciais. Isso nao valida login real, persistencia, isolamento, autorizacao completa nem os fluxos mobile. A promocao da nova versao Angular e a validacao integrada continuam pendentes.

Na continuidade, o Design System 2.0.1 foi publicado no CodeArtifact com Angular 22.3.0. Os seis frontends e o template foram atualizados em branches, com Angular/CLI 22.3.0, Design System 2.0.1 e tipos Node 24; todos passaram em seus testes e builds individuais, incluindo um projeto gerado pelo template. Os CIs das seis branches e do template passaram. A integracao local do shell com os cinco MFEs tambem carregou as cinco areas sem erros de console, usando token e respostas simuladas. Em dev, uma tentativa de login com identidade ficticia inexistente recebeu `401`. Esses testes nao comprovam login valido, operacoes autenticadas com APIs reais nem a nova versao em dev. Os PRs [shell 111](https://github.com/vyracare/vyracare-app-shell/pull/111), [Dashboard 53](https://github.com/vyracare/vyracare-app-dashboard-mfe/pull/53) e [template 22](https://github.com/vyracare/templates-angular/pull/22) exigem revisao; a promocao dos MFEs deve ser coordenada para evitar incompatibilidade de singletons.

Uma nova rodada com APIs e MongoDB isolados nao foi executada porque o Docker Desktop estava parado e seu daemon retornou erro 500 ao criar a rede; nao foi feito restart para nao interferir em outros trabalhos. As validacoes reais de APIs realizadas na rodada anterior continuam registradas acima e devem ser repetidas no ambiente atualizado quando houver infraestrutura de teste disponivel.

A mesma integracao local Angular 22.3 foi verificada em navegador com viewport de 375 x 812: as cinco areas carregaram sem erros de console, pagina de falha ou overflow horizontal, com o componente de navegacao mobile presente. A verificacao usou APIs simuladas e nao cobre todos os formularios, dispositivos ou fluxos autenticados.

Em 01/12/2026, o [PR 22 do template Angular](https://github.com/vyracare/templates-angular/pull/22) foi integrado (commit `85bfe8a`); o Angular estavel no registry seguia em 22.3.0. Os PRs do shell e do dashboard continuam aguardando revisao independente, enquanto os demais MFEs estao prontos para merge. A promocao conjunta permanece pendente para preservar a compatibilidade dos singletons. O Docker Desktop local estava parado, impedindo uma nova rodada integrada com banco isolado; as validacoes anteriores com banco e as verificacoes do frontend com respostas simuladas nao substituem uma verificacao autenticada completa em dev.

Na sequencia, os PRs do shell e dashboard foram integrados e os quatro MFEs restantes tambem foram mesclados em develop. As seis esteiras de publicacao em dev concluiram com sucesso. No navegador, dashboard, pacientes, funcionarios, procedimentos e financeiro carregaram sem erros de console apos os deploys, usando autenticacao e respostas de API simuladas. Durante a janela entre os deploys foi observada incompatibilidade de versao do Angular em funcionarios, resolvida apos a publicacao do respectivo MFE. Login real, operacoes autenticadas e dados reais continuam pendentes de validacao integrada.

Na verificacao seguinte, as seis funcoes Lambda das APIs VyraCare em dev reportaram runtime `dotnet10`. A pagina de login retornou HTTP 200 e abriu sem erro de JavaScript; as consultas sem token aos endpoints de pacientes, procedimentos, agenda e lancamentos financeiros retornaram HTTP 401. Essas verificacoes nao demonstram conectividade autenticada com o banco nem confirmam os fluxos de negocio. A protecao atual de `develop` no shell e no dashboard exige uma aprovacao, mas nao e aplicada a administradores; os PRs 111 e 53 foram mesclados pela conta autora e nao possuem reviews registradas. Merge administrativo nao equivale a revisao independente.

Em nova execucao local com o SDK isolado 10.0.404, as seis suites das APIs passaram: autenticacao 20 testes, tenancy 6, clientes 16, agenda 7, procedimentos 7 e financeiro 11, totalizando 67. O Docker Desktop ainda nao disponibilizou o daemon nesta sessao, portanto nao foi repetida a integracao com banco isolado. Esses testes nao substituem a validacao autenticada em dev.

Na continuidade, o Docker voltou a funcionar apos reinicio: o WSL 2.7.14 ja estava atualizado e nao havia distribuicoes em execucao. Um MongoDB temporario isolado e as seis APIs locais foram usados para validar registro e login de dois tenants, papel owner/admin, permissoes de leitura e escrita, isolamento financeiro, parcelas e notificacoes; pacientes, procedimentos e agendamentos passaram nos testes de criacao, autorizacao e isolamento. Adicionalmente, o frontend publicado em dev fez login real contra as APIs locais por redirecionamento de requisicoes e abriu dashboard, pacientes, funcionarios, procedimentos e financeiro sem erros de JavaScript. Foram usados somente dados sinteticos, e o banco temporario e processos de teste foram encerrados. Essa verificacao nao comprova login ou dados reais nas APIs de dev.

No ambiente dev, o preflight CORS para o endpoint de login retornou 204 e permitiu a origem do shell. Na consulta da ultima hora ao CloudWatch, as metricas Lambda `Errors` de clientes, agenda, procedimentos e financeiro reportaram zero; autenticacao e tenancy nao apresentaram datapoints para o intervalo. A metrica nao inclui necessariamente erros HTTP tratados e nao comprova sucesso dos fluxos de negocio. A validacao autenticada em dev permanece pendente de uma conta de teste apropriada.

Na continuidade, foi criada em dev uma conta sintetica com dominio `example.invalid` e uma empresa identificada como `EMPRESA TESTE - MIGRACAO`. A criacao e o login real passaram; com essa sessao, dashboard, pacientes, funcionarios, procedimentos e financeiro abriram sem erros de JavaScript ou respostas HTTP 4xx/5xx nas chamadas observadas. As credenciais foram geradas para o teste e nao foram documentadas. A conta e a empresa de teste permanecem em dev. A verificacao cobriu acesso e leitura inicial das telas, sem criar pacientes, procedimentos ou lancamentos financeiros e sem validar exaustivamente todas as operacoes.

## Promocao para homologacao e producao - 01/12/2026

A API tenancy e os demais backends foram publicados em homologacao. O shell e os cinco MFEs foram publicados e o cadastro, login e navegacao autenticada nas cinco areas passaram com empresa sintetica e APIs reais; o teste nao cobre todas as operacoes. Foram criadas distribuicoes proprias de dashboard e financeiro para homologacao. A esteira compartilhada foi corrigida para nao importar uma distribuicao de outro ambiente e para permitir bucket isolado. A primeira tentativa do dashboard alterou temporariamente apenas o comentario da distribuicao de producao; a execucao foi cancelada e o comentario restaurado antes de publicar artefato nela. O financeiro passou a usar roles OIDC especificas por ambiente, versionadas no repositorio de infraestrutura Angular.

O inventario somente de leitura de producao identificou sete usuarios sem tenant, um paciente e um procedimento legados. O usuario confirmou a mesma empresa e a correspondencia dos perfis. A migracao foi previamente exercitada com dados sinteticos e copiou os dois documentos em `migration_backup_legacy_tenant_20261201`; outra copia foi cifrada com DPAPI do usuario Windows em `%LOCALAPPDATA%/Vyracare/backups/legacy-prod-20261201.dpapi` e verificada. Na base de producao foram criados uma empresa, um vinculo Owner, cinco Administrator e um Member; paciente e procedimento foram associados a essa empresa. O proprietario era um dos usuarios sem perfil, por isso um dos dois usuarios sem perfil tornou-se Owner e o outro Member. A ferramenta foi integrada em `develop` da API tenancy pelo PR 6. A copia no banco e a copia cifrada local sao especificas desta migracao; sua restauracao deve considerar alteracoes posteriores e a disponibilidade da conta Windows.

A tenancy foi provisionada em producao e as cinco demais APIs foram promovidas apos a validacao em homologacao. As seis esteiras dos frontends em producao tambem concluiram com sucesso. No navegador, as cinco areas abriram sem erros de JavaScript com autenticacao e respostas de API simuladas; um login invalido na API real retornou HTTP 401. A navegacao autenticada com usuario real e a verificacao funcional de seus dados em producao ainda precisam ser feitas. A conciliacao do tenant no usuario ocorre no primeiro login apos a migracao. Algumas integracoes foram feitas com a opcao administrativa autorizada pelo usuario, sem registrar aprovacao independente. As alteracoes de configuracao feitas nas releases foram integradas em `main` e sincronizadas com `develop`; as respectivas esteiras de dev passaram.

O Android distribuido no teste interno, build 2, foi compilado para o canal de atualizacoes `dev`; publicar um pacote no canal `production` nao altera o canal desse binario. A comparacao do codigo nativo entre os builds 1 e 2 identificou mudancas de recursos visuais, sem alteracao da logica nativa; o codigo nativo permaneceu igual na preparacao do build 3. A publicacao assinada de bundles mobile foi ativada e validada para hml e production. O manifesto production aceita Android builds 1 a 3; o manifesto dev observado aceita 1 a 2. Foi gerado o Android 1.0.2, codigo 3, configurado para o canal production; APK e AAB assinados tiveram hashes conferidos. O AAB nao foi enviado a Google Play e a instalacao no dispositivo ainda precisa ser testada. Nenhuma publicacao de aplicativo Apple foi realizada.

## Correcao da listagem de funcionarios

O API Gateway de autenticacao nao tinha rota para `GET /api/auth/employees/manage`, produzindo 404 e erro de CORS no navegador. Antes de expor a rota, a API foi corrigida para filtrar a listagem pela projecao de tenant no MongoDB e rejeitar requisicoes sem tenant. A politica administrativa aceita o papel de proprietario ou administrador do tenant, inclusive usuarios legados. A criacao de empresa tambem passou a exigir autenticacao. A verificacao local incluiu duas empresas separadas, chamadas sem token e um proprietario sem perfil legado; os 21 testes automatizados da API passaram. A listagem foi publicada em dev e validada no navegador e em duas empresas sinteticas. Tambem foram corrigidos e publicados somente em dev o seletor e cadastro de funcionarios, com autenticacao e isolamento por tenant; os testes reais com duas empresas passaram. As alteracoes do gateway estao versionadas em infraestrutura. As operacoes individuais de leitura, edicao, status e exclusao ainda exigem isolamento e publicacao das respectivas rotas; nao se deve liberar um proxy generico antes disso. A promocao destas correcoes para hml e producao continua pendente.

A consulta individual de funcionario tambem foi corrigida para localizar o registro pelo identificador e tenant em uma unica consulta. Foram executados 22 testes automatizados e verificacoes locais e em dev com duas empresas, incluindo bloqueio de acesso cruzado; a API e a rota especifica foram publicadas em dev. Atualizacao, alteracao de status e exclusao continuam indisponiveis no gateway ate serem adaptadas e testadas com isolamento por tenant e consistencia dos vinculos. As rotas de funcionarios e empresa sao importadas pela esteira Terraform nos proximos deploys de dev.

Na correcao de cadastro e edicao, a alteracao do perfil de um funcionario passou a atualizar o vinculo de tenancy usando comparacao do papel anterior; a gravacao do usuario e restrita ao tenant e, se falhar depois da alteracao do vinculo, e tentada compensacao. Nao e permitida a remocao do papel de proprietario. Foram executados 24 testes de autenticacao em container Linux, sete de tenancy e uma integracao com MongoDB isolado cobrindo cadastro, edicao, acesso entre tenants, promocao e reducao de perfil. As duas APIs e a rota PUT foram publicadas em dev; o fluxo real pelo navegador cadastrou um funcionario sintetico, alterou nome e perfil e voltou a listagem com sucesso. Tokens ja emitidos conservam suas permissoes ate expirarem; um novo login emite token atualizado. Uma falha de compensacao requer reconciliacao operacional. A promocao das correcoes a hml e producao nao foi realizada nesta etapa.

## Recuperacao de empresa em dev - 02/12/2026

O cadastro de funcionario retornava 503 para uma empresa existente porque a autenticacao consultava `vyracare_db_dev`, enquanto o registro original da empresa e seus vinculos estavam em `vyracare_tenancy_dev`. A API tenancy atualmente utiliza `vyracare_db_dev`. A empresa T&Y e seus dois vinculos ativos foram copiados dos documentos originais para a base atual, preservando identificadores, papeis e datas; foi verificada previamente a ausencia de registros conflitantes. A base antiga nao foi alterada. Nao houve alteracao em homologacao ou producao.

Um cadastro de administrador em empresa sintetica de dev passou antes da recuperacao, e apos a copia foram confirmados a empresa e os dois vinculos na base atual. O cadastro completo com a sessao da empresa recuperada depende de validacao pelo usuario. Antes de futuras mudancas de base de tenancy, inventariar e conciliar empresas e vinculos existentes; nao presumir que a criacao de uma empresa nova valida empresas legadas.
## Android em homologacao e compatibilidade de dashboard - 02/12/2026

Uma sessao reportou incompatibilidade entre o shell Angular 22 e um dashboard remoto Angular 20 em dev. A navegacao em sessao limpa carregou o dashboard; o cache do remoteEntry de dev foi invalidado. A causa da versao antiga observada no navegador nao foi confirmada. Em homologacao, login e navegacao inicial nas cinco areas passaram com conta sintetica e APIs reais.

As APIs de autenticacao e tenancy foram promovidas para homologacao, e as rotas especificas de empresa e funcionarios foram habilitadas tambem em hml pela infraestrutura versionada, permanecendo indisponiveis em producao. As rotas foram criadas no gateway hml e a esteira Terraform as importa nas proximas execucoes. Cadastro, edicao e alteracao de perfil de funcionario passaram no navegador com empresa sintetica em hml. Os dados de desenvolvimento nao foram copiados para homologacao.

O Android 1.0.3, build 4, foi gerado a partir do artefato do shell publicado em hml, com canal e manifesto hml. Os hashes do APK e AAB foram conferidos e o manifesto hml passou a aceitar builds Android 1 a 4; o codigo nativo usado e o mesmo do build 3. A distribuicao pela Play Store e a validacao no dispositivo continuam pendentes. A instalacao direta de APK assinado com a chave de upload pode exigir remover antes a versao assinada pela Google Play; a remocao apaga dados locais.
## Promocao de funcionarios e adocao BMAD - 02/12/2026

As correcoes de funcionarios foram validadas em dev e, em hml, foram novamente executados cadastro, edicao e alteracao de perfil em navegador com empresa sintetica. As APIs de autenticacao e tenancy foram promovidas a producao por suas esteiras; as rotas especificas de funcionarios e empresa foram habilitadas em producao e versionadas na infraestrutura. A rotina de importacao Terraform foi ajustada para reconhecer essas rotas nos tres ambientes; as rotas criadas diretamente serao importadas na proxima execucao apropriada da esteira. As consultas sem credenciais para empregados e listagem administrativa retornaram 401 em dev, hml e prod. Nao houve cadastro autenticado nem alteracao de dados reais em producao nesta validacao; a validacao com usuario real permanece pendente. O erro especifico relatado em hml nao foi reproduzido com a empresa sintetica e exige detalhes da resposta ou sessao afetada se persistir.

O metodo BMAD 6.12.0 e o modulo BMM foram instalados neste repositorio para Codex; o processo anterior AI-DLC fica registrado como historico. A configuracao operacional e as regras preservadas estao em [BMAD Method](../01-foundation/bmad-method.md).
## Permissao das notificacoes financeiras - 02/12/2026

Um usuario reportou HTTP 403 na consulta de notificacoes financeiras em hml. O shell consultava essa fonte mesmo sem permissao de leitura; agora aplica a mesma regra usada na rota financeira antes de iniciar a chamada. A autorizacao continua obrigatoria na API; para sessoes que ja possuem acesso e ainda recebem 403, investigar os claims e a politica efetiva, sem liberar a API indiscriminadamente.

A correcao foi testada em sete testes unitarios, publicada sequencialmente em dev, hml e prod e validada em dev e hml por navegador com usuario operacional sintetico. Em producao, a verificacao no navegador usou token sintetico e APIs simuladas, portanto nao valida autenticacao real. Os pipelines de web update publicaram os tres canais; a ativacao em dispositivos instalados nao foi observada. O PR do shell exigia revisao independente e foi integrado usando a opcao administrativa previamente autorizada pelo usuario, sem registrar aprovacao independente.

As rotas de funcionarios de producao foram importadas no estado Terraform em uma nova execucao da esteira de autenticacao. Em hml a reexecucao do workflow antigo foi ignorada porque a release ja estava em main; a importacao permanece para o proximo deploy hml apropriado. O cadastro e edicao em hml passaram em teste sintetico; nao foi comprovado que o erro de notificacao seja a causa de eventual falha de cadastro de funcionario na sessao real.
## Vinculo de empresa de teste em homologacao - 02/12/2026

Uma conta existente em hml apresentava 403 na listagem administrativa de funcionarios e nas notificacoes de agenda. A investigacao somente de leitura constatou que a conta estava ativa, mas nao tinha tenant nem membership em hml; os servicos exigem contexto de tenant. A conta da proprietaria da empresa real nao existia em hml. Com autorizacao do usuario, foi criada por endpoint interno a organizacao isolada `VyraCare - Empresa de teste HML`, com um unico vinculo Owner ativo para a conta existente e trial de 30 dias. Nenhum dado de producao foi copiado e nenhum outro vinculo foi criado.

O login de autenticacao reconcilia a projecao quando existe um unico vinculo. A conta precisa encerrar a sessao antiga e autenticar novamente para receber token com o contexto da empresa. A reconciliacao real e os endpoints com a sessao do usuario permanecem pendentes de validacao pelo usuario; nenhum token ou senha foi acessado para essa operacao.
## Criterios de aceite

- nenhum frontend usa uma versao Angular fora de suporte;
- Node, Angular, TypeScript, Jest e Module Federation possuem matriz explicita e reproduzivel;
- shell e remotos compartilham versoes compativeis de Angular e Design System;
- componentes macro novos continuam nascendo no Design System;
- APIs permanecem em runtime oficialmente gerenciado pela AWS;
- SDK e dependencias .NET sao reproduziveis e atualizados sem saltos de major nao auditados;
- documentacao, testes, commits e pushes acompanham cada onda.
