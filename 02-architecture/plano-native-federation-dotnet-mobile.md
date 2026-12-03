# Plano: Native Federation, .NET e automacao mobile

Data: 02/12/2026. Estado: planejamento; nenhuma migracao foi realizada por este documento.

O detalhamento executavel, inventario confirmado em 03/12/2026 e criterios por repositorio estao em [plano Native Federation e .NET 11](./plano-executavel-native-federation-dotnet11.md). Para o estado atual, esse detalhamento prevalece sobre este levantamento inicial quando houver divergencia.

## Objetivos e restricoes

- Evoluir shell e cinco MFEs de Webpack Module Federation para Native Federation na versao estavel compativel com o Angular mais recente suportado no inicio da implementacao.
- Avaliar e migrar as seis APIs para a ultima versao estavel suportada do .NET, preservando isolamento de tenants, permissoes e contratos.
- Automatizar a entrega web e nativa do aplicativo com seguranca, rastreabilidade e compatibilidade.
- Promover cada incremento em ordem dev, hml e producao, com evidencias e rollback. Nunca classificar apenas o deploy em dev como entrega nos tres ambientes.
- Reutilizar os componentes macro genericos do Design System e manter as decisoes e evidencias aqui ou em especificacoes vinculadas.

## Baseline a validar no inicio

Shell e MFEs usam Webpack Module Federation com Angular 22; conferir versoes e artefatos ativos em cada ambiente, incluindo templates e Design System. A falha de remoto com Angular 20 e shell 22 demonstra a necessidade de matriz de compatibilidade. Os seis projetos API declaram net10.0 e Lambda usa dotnet10; .NET 11 foi lancado em novembro de 2026. Conferir patches, SDK, bibliotecas, imagens, Terraform e runtime efetivo em cada Lambda, incluindo alias e configuracao de atualizacao automatica. A compatibilidade de .NET 11 com runtime gerenciado Lambda deve ser confirmada antes de escolher a implantacao.

O shell possui disparo de update mobile nos tres ambientes em origin/main. O app usa Capacitor e pacote local, alem de updates web assinados por canal; o Android build 4 usa hml, mas sua disponibilizacao pela Play Store depende de upload e validacao. HML e dev nao compartilham dados nem contas automaticamente. Validar manifests, compatibilidade, webviews, origens e estado real antes de qualquer alteracao.

## Promocao obrigatoria

1. Desenvolver com especificacao e testes, gerar artefato versionado e identificar commits, configuracoes, SBOM quando disponivel e dependencias.
2. Publicar em dev; validar smoke autenticado, fluxos relevantes e erros; registrar versao e evidencias.
3. Promover para hml a mesma revisao e dependencias, usando configuracao propria do ambiente; quando a configuracao for embutida no build, gerar artefato por ambiente com proveniencia comum verificavel. Testar integracao, isolamento, contratos e rollback.
4. Promover para prod somente apos hml; conferir configuracoes, dados, health checks, metricas e rollback, respeitando protecoes e aprovacoes aplicaveis. Registrar evidencia efetiva em cada ambiente, inclusive falhas ou bloqueios.
5. Atualizar documentacao, commits e pushes de todos os repositorios alterados. Excecao emergencial deve ser documentada, aprovada conforme as protecoes existentes e reconciliada posteriormente, sem mascarar ambientes pendentes.

## Etapa 1: descoberta e especificacao

Inventariar repositorios, URLs efetivas, builders, Node/Angular/TypeScript, versoes do Design System, manifestos mobile, dependencias, runtime e estados CI/CD. Escolher versoes oficiais estaveis no momento de executar e registrar matriz compativel, limitacoes e ADR; nao presumir que versao nova esteja disponivel como runtime gerenciado Lambda. Preparar especificacoes, historias, dependencias, criterios de aceite e plano de rollout/rollback em alinhamento com o BMAD Method adotado e instalado no repositorio de especificacoes.

## Etapa 2: Native Federation

1. Prototipo isolado de shell mais um remoto de baixo risco; investigar mecanismo de coexistencia com os remotos Webpack existentes. A coexistencia e uma hipotese a validar, nao uma garantia.
2. Validar adaptador Native Federation compativel com a versao real do Angular, builder, bootstrap, compartilhamento de Angular/RxJS/Design System, subpaths, resolucao de versoes, rotas, guardas, erros e acessibilidade.
3. Testar assets, CORS, CSP, cache, invalidacao, publicPath, deploy independente, mobile Capacitor e acesso autenticado; comparar build, carregamento, logs e estrategia de rollback ao baseline.
4. Se coexistencia funcionar, migrar remotos em ondas pequenas, incluindo dashboard, pacientes, perfil, procedimentos e financeiro; caso contrario, coordenar corte atomico do shell e dos remotos por ambiente, com artefatos compativeis ja preparados e rollback conjunto.
5. Atualizar template Angular e Design System quando necessario; testar localmente e promover cada onda dev -> hml -> prod. Bloquear promocao se dependencias compartilhadas ou manifestos de versoes nao forem compativeis.

## Etapa 3: .NET

1. Atualizar SDK e patches suportados do .NET 10 durante a transicao e auditar dependencias e testes; nao substituir codigo apenas por novidades de framework.
2. Conferir suporte AWS Lambda ao runtime gerenciado da versao alvo. Se nao houver, comparar aguardar suporte gerenciado com custom runtime ou imagem container, incluindo manutencao de patches, CI, IAM, custos e rollback. Decidir por ADR antes de mudar o deploy.
3. Migrar primeiro uma API de menor risco, testes, serializacao, drivers Mongo e integracoes. Verificar inicializacao, latencia, memoria, health, autorizacao, dados e compatibilidade de contrato.
4. Migrar as demais APIs em ondas e atualizar template, workflows e Terraform. Manter compatibilidade retroativa de endpoints e migracoes reversiveis sempre que possivel.
5. Validar em dev, hml e prod, observando metricas e erros, com rollback para versao anterior e protecao dos dados.

## Etapa 4: automacao mobile

- Atualizacao web: automatizar a publicacao por ambiente somente apos verificar o shell, remotos, APIs e compatibilidade do build instalado; preservar assinatura, SHA-256, manifestos por canal e rollback. Testar especificamente atualizacao em dispositivo, ativacao na reabertura, falha de rede e rollback.
- Aplicacao instalada no canal dev nao muda para hml automaticamente so porque outro canal foi publicado. Gerar novo binario ou implementar mecanismo de selecao de ambiente seguro e previamente especificado; nao redirecionar usuarios de producao para hml.
- Atualizacoes nativas: automatizar build, testes, incremento monotono de versao e envio para testes internos Google Play via identidade de servico com permissoes minimas, apos preparar o acesso e a primeira publicacao; monitorar processamento e validar instalacao/upgrade. Implementar entrega iOS e TestFlight quando houver conta e infraestrutura Apple; nao presumir publicacao nas lojas nem ignorar revisao e politicas.
- Testar atualizacoes de remotos independentemente do shell e nao pressupor que atualizar pacote OTA garante compatibilidade com MFEs publicados separadamente.

## Criterios de aceite

- Shell e cinco MFEs operam na arquitetura escolhida, com versoes compativeis e sem erros de compartilhamento em web e Android; evidencias por ambiente.
- Seis APIs executam versao alvo e patch suportado, com testes, tenant, permissoes, monitoramento e rollback validados; se a versao mais recente estiver bloqueada, registrar motivo, alternativa e proxima revisao sem declarar migracao concluida.
- Para cada incremento, dev, hml e prod apresentam a mesma revisao funcional aprovada, configuracao isolada e evidencia de smoke; excecoes e bloqueios permanecem explicitos.
- Updates web e releases nativas possuem proveniencia, assinatura, canal correto, testes e roteiro de reversao; publicacao em loja so e considerada concluida apos confirmacao.

## Referencias

- Native Federation: https://github.com/native-federation/angular-adapter
- Politica .NET: https://dotnet.microsoft.com/pt-br/platform/support/policy
- AWS Lambda runtimes: https://docs.aws.amazon.com/lambda/latest/dg/lambda-runtimes.html
- BMAD Method: https://github.com/bmad-code-org/BMAD-METHOD
