# Plano executável: Native Federation e .NET 11

Data do levantamento inicial: 03/12/2026. Atualização de status e versões: 21/12/2026. Estado: **planejamento com piloto isolado de Native Federation em Dev e promoção .NET 10 concluída**. A migração completa dos frontends e o piloto .NET 11 ainda não foram concluídos. Complementa [o plano geral de modernização e mobile](./plano-native-federation-dotnet-mobile.md); divergências históricas em outros documentos devem ser confrontadas com este inventário e novamente verificadas antes da execução.

## Resultado esperado e princípios

- Shell e cinco microfrontends usando Native Federation com versões compatíveis, navegação autenticada e compartilhamento de bibliotecas validado, inclusive no aplicativo Android.
- Seis APIs avaliadas e preparadas para .NET 11, com decisão explícita de runtime no Lambda; promover a versão alvo somente após o piloto provar viabilidade, manutenção, segurança e reversão.
- Mesma revisão funcional nas três etapas, em ordem **dev → homologação → produção**, com configuração, dados e credenciais próprios; compilações por ambiente podem ser distintas se suas origens forem idênticas e rastreáveis.
- Componentes macro genéricos e reutilizáveis continuam no Design System. Seguir BMAD e registrar especificação, critérios, riscos, resultados, commits e pushes em `vyracare-spec-driven`.
- Não copiar bancos, credenciais ou dados de pacientes entre ambientes para testar; usar dados sintéticos e contas apropriadas. Não substituir o funcionamento existente apenas por uma API mais nova do framework.

## Inventário confirmado

| Área | Repositórios | Baseline observado |
| --- | --- | --- |
| Host | `vyracare-app-shell` | `main`: Angular/CLI 22.3.0, `@angular-architects/module-federation` 22.0.0, Design System `^2.2.0`. |
| Remotos | `vyracare-app-dashboard-mfe`, `vyracare-app-user-mfe`, `vyracare-app-profile-mfe`, `vyracare-app-proceedings-mfe`, `vyracare-app-finance-mfe` | `main`: Angular/CLI 22.3.0, Module Federation 22, Design System `^2.0.1`. Conferir versões efetivas nos lockfiles antes do piloto. |
| Biblioteca | `vyracare-design-system` | `main`: Angular 22.3.0; verificar que o pacote efetivamente distribuído e os lockfiles dos consumidores são compatíveis. |
| Template front | `templates-angular` | Em `main`, Angular 20/Module Federation 20; em `develop`, Angular 22.3.0/Module Federation 22. A discrepância deve ser tratada explicitamente; não presumir template publicado em `main` atualizado. |
| APIs | `vyracare-api-appointments`, `vyracare-api-authentication`, `vyracare-api-client`, `vyracare-api-finance`, `vyracare-api-proceedings`, `vyracare-api-tenancy` | `main`: `net10.0`, SDK fixado `10.0.404`. Consulta AWS identificou 18 Lambdas, três por API, com `dotnet10`, ZIP e x86_64. A consulta não prova a revisão executada pelo alias nem a validade funcional. |
| Infraestrutura e modelos | `vyracare-infra-pipes-angular`, `vyracare-infra-pipes-dot-net`, `template-dot-net-api` | Inventariar workflows, Terraform, versões, caminhos de artefatos, ambiente GitHub e templates antes de editar. |
| Mobile | `vyracare-app-mobile`, `vyracare-infra-pipes-mobile` | App Capacitor com canais próprios; conferir manifesto assinado, versão nativa instalada, política de origem e atualização de remotos reais. Publicação web não comprova atualização no dispositivo. |

As cópias locais de alguns repositórios possuem alterações anteriores. Trabalhar em checkouts isolados a partir das branches remotas apropriadas; não sobrescrever alterações locais. Revalidar o inventário e as fontes no início de cada onda.

## Decisões técnicas iniciais

1. **Front-end:** avaliar `@angular-architects/native-federation` v4 na linha **22.3.x**, correspondente ao Angular/CLI 22.3, com `@angular/build:application` e ESM. A documentação do mantenedor indica o mesmo major e minor e o uso de `federation.config.mjs`; confirmar release exata, peer dependencies e licença no momento do piloto. A versão 22.3.0 foi consultada no registry público em 03/12. `remoteEntry.json`, import maps e bootstrap diferem do `remoteEntry.js` Webpack atual.
2. **Coexistência:** o carregamento de Webpack e Native Federation no mesmo host é uma hipótese, não capacidade presumida. Provar bootstrap, compartilhamento e navegação com o piloto. Se falhar, preparar um conjunto de shell e cinco remotos e efetuar corte coordenado por ambiente, com caminho de rollback do conjunto; não instalar hosts incompatíveis parcialmente.
3. **Back-end:** a política Microsoft consultada em 21/12/2026 lista .NET 11.0.1 STS e .NET 10.0.16 LTS como ativos, ambos com suporte até 14/11/2028. A AWS lista `dotnet10`, mas não `dotnet11`, como runtime gerenciado. O alvo de modernização solicitado é **.NET 11**, condicionado à prova de runtime próprio `provided.al2023`/self-contained ou imagem compatível, ou à disponibilização de runtime gerenciado. As seis APIs foram implantadas nas três etapas em .NET 10; isso não conclui a atualização para .NET 11. Manter .NET 10 corrigido durante uma eventual transição é contingência, não conclusão da migração.
4. **ADR obrigatório antes do corte .NET:** comparar runtime próprio e imagem quanto a compatibilidade com Lambda/API Gateway, inicialização, arquitetura e biblioteca nativa, patches do sistema e .NET, vulnerabilidades, artefatos, permissões, custo, observabilidade e reversão. Documentar responsáveis pela manutenção contínua. Testar também se o modelo de implantação escolhido preserva alias e tráfego, pois mudar ZIP para imagem pode exigir nova função e roteamento.

Fontes: [compatibilidade Angular](https://angular.dev/reference/versions), [adaptador Native Federation v4](https://native-federation.com/docs/v4/angular-adapter/), [arquitetura Native Federation](https://native-federation.com/docs/v4/architecture/), [política .NET](https://dotnet.microsoft.com/en-us/platform/support/policy/dotnet-core), [runtimes Lambda](https://docs.aws.amazon.com/lambda/latest/dg/lambda-runtimes.html). Revalidar fontes e versões ao executar.

## Status confirmado em 21/12/2026

- A versão Angular estável mais recente consultada é `22.3.4`. Os projetos inventariados ainda estão em `22.2.6` ou `22.3.0`; alinhar Angular, CLI, builder, TypeScript, peers e lockfiles continua pendente. A linha 22 é suportada e requer TypeScript `>=6.0.0 <6.1.0` e Node `^22.22.3 || ^24.15.0 || ^26.0.0` conforme a tabela oficial.
- O piloto Native isolado do Dashboard em Dev passou build, testes, promoção do artefato versionado e rollback de ponteiro. A evidência fica em [`fechamento-evidencias-dev-hml-prod-2026-12-21.md`](../_bmad-output/implementation-artifacts/fechamento-evidencias-dev-hml-prod-2026-12-21.md). Isto não promove os cinco remotes nem valida login/Android.
- As seis APIs foram publicadas em Dev, HML e produção com runtime gerenciado `dotnet10`. Health, Swagger e CORS passaram; fluxos autenticados/tenant e migração para runtime .NET 11 continuam pendentes.
- O smoke Android requer o secret `NATIVE_HML_TEST_JWT` no environment `native-hml-webview` e uma nova origem de artefato para o shell com loader corrigido. O valor JWT não deve ser armazenado nesta especificação.
- A proteção de PR com uma aprovação obrigatória permanece bloqueada pelo plano atual do GitHub para as repos privadas.

## Ondas front-end

| Onda | Trabalho e dependências | Saída e critério para avançar |
| --- | --- | --- |
| F0 | Criar especificação BMAD do piloto, capturar hashes, versões, lockfiles, contratos `./Routes`/`./App`, tela de erro, latência, CSP, cache, aliases e versões mobile; verificar estados reais de dev/hml/prod. | Baseline reproduzível, observabilidade e rollback documentados; sem alterações em produção. |
| F1 | Em isolamento, migrar host e `vyracare-app-dashboard-mfe`; configurar Application Builder, adapter 22.3.x, bootstrap, manifestos e compartilhamento Angular, RxJS e Design System. Reproduzir carregamento dos outros quatro remotos Webpack. | Piloto com rotas, refresh/deep link, autenticação e erros testados em navegador e WebView; decisão comprovada sobre coexistência. |
| F2 | Adequar `vyracare-infra-pipes-angular`: build, armazenamento imutável, metadados por ambiente, CORS/CSP/MIME, cache do manifesto e invalidação. O mecanismo de lançamento deve evitar manifesto novo apontando para arquivos ausentes. | Testar deploy, cache antigo, MFE indisponível, restauração do conjunto anterior e compatibilidade de versões. |
| F3 | Se coexistência validada, promover host + dashboard por ambiente, depois `user`, `profile`, `proceedings` e `finance` em ondas; se não, preparar e validar os seis juntos para corte coordenado por ambiente. | Cada onda passa local, dev, hml e prod, com autenticação, permissões, isolamento, formulários e retorno ao sistema; manter rollback do conjunto compatível. |
| F4 | Atualizar `templates-angular`, reconciliando primeiro a diferença entre `main` e `develop`; gerar um projeto novo e exercitar host/remoto, build e teste. Atualizar Design System somente quando necessário, com macrocomponentes reutilizáveis e versão explícita. | Template aprovado, pacote disponível e compatibilidade testada; documentar descontinuação dos artefatos Webpack apenas após conclusão. |

**Gate técnico:** conferir imports secundários, singleton e resolução de versão de Angular/RxJS/Design System sem presumir semântica idêntica à do Webpack; testar início frio, atualização com cache, erros de chunk, CSP/CORS, fallback de remoto, observabilidade e bundle/licenças. O aviso de desativação da extração de licenças no builder atual deve ser resolvido ou ter alternativa rastreável. Não validar apenas HTTP 200 de manifesto.

## Ondas back-end

| Onda | Repositórios / ações | Critério de aceite |
| --- | --- | --- |
| B0 | `vyracare-infra-pipes-dot-net` e `template-dot-net-api`: inventário de SDK, NuGet, arquitetura, imagens nativas, CI, Terraform, IAM, API Gateway, Lambda version/alias, rollback e patching. Medir baseline real de cold start, p95, erro e memória por serviço. | ADR de runtime aprovado, riscos e custo comparados; rollback testável e mecanismos de atualização de segurança definidos. |
| B1 | Piloto isolado de `vyracare-api-proceedings`, por ser candidato de escopo limitado; revisar dados legados/tenant antes do teste. Preparar `net11.0`, SDK e dependências compatíveis, runtime escolhido e infraestrutura paralela. | Testes automatizados, integração Mongo com dados sintéticos, serialização e Lambda real; comparar com baseline e demonstrar rollback sem modificar dados reais. Se não passar, corrigir ou escolher outra API, não promover em massa. |
| B2 | Após piloto, migrar `vyracare-api-client` e `vyracare-api-appointments` em mudanças independentes e compatíveis com a versão anterior. | Isolamento multi-tenant, permissões, contratos, datas e integração autenticada aprovados em cada ambiente. |
| B3 | Migrar `vyracare-api-finance`, exercitando valores monetários, concorrência, notificações, permissões e integridade. | Testes de contrato e regressão financeira, dados sintéticos, observabilidade e rollback sem perda comprovados. |
| B4 | Migrar `vyracare-api-tenancy` e `vyracare-api-authentication`, coordenando dependências e preservando compatibilidade entre versões durante a transição. Exercitar tokens, hash legado e PBKDF2, vínculos e foto com SkiaSharp x86_64. | Login, troca de senha, cadastro, perfis, autorização e isolamento comprovados; planejar runtime nativo de imagens e rollback que continue verificando hashes novos. |
| B5 | Atualizar `template-dot-net-api`, build reproduzível, auditoria de dependências, pipeline reutilizável e documentação. | API gerada pelo template compila e passa em testes; não tratar template ou workflow como implantados até CI e promoção reais. |

Cada API segue dev → hml → prod individualmente, exceto dependências que exijam uma janela coordenada. Nunca reverter o esquema ou hashes de senha para uma versão incompatível. Nenhuma migração de dados é implícita na atualização de runtime.

## Gate transversal e entrega mobile

1. **Antes de promover:** instalação limpa, testes unitários e de integração, contratos, análise de dependências/licenças, tenant/permissões, teste em browser e viewport mobile, e smoke autenticado com contas sintéticas. Comparar p95, erro e recursos ao baseline medido; definir limites numéricos antes do piloto, sem inventar SLOs retroativos.
2. **Dev:** publicar os artefatos e configurações compatíveis, testar fluxos de cada domínio e registrá-los. Caso haja falha, reverter o conjunto e interromper a promoção.
3. **Homologação:** promover a mesma revisão, executar smoke autenticado, regressão integrada, teste de cache e simulação de rollback, inclusive no app Android compatível com o canal hml. Confirmar que dados e credenciais são do ambiente correto.
4. **Produção:** após hml, promover, verificar saúde, erros e versões ativas, executar smoke autenticado controlado sem dados sintéticos permanentes e observar métricas comparadas ao baseline. Registrar qualquer validação que não seja possível em vez de declarar sucesso funcional completo.
5. **Mobile:** conferir que atualizações assinadas do shell e manifestos/remotos apontem para o mesmo ambiente e conjunto compatível; testar instalação existente, reabertura, falta de rede, pacote antigo, ativação e reversão. Mudanças do contêiner, permissões ou configuração nativa podem exigir novo binário e distribuição pela loja; publicação do site, por si só, não prova o funcionamento no aparelho. iOS permanece fora de implementação até infraestrutura e conta estarem disponíveis.
6. **Rollback:** guardar hashes, destinos CloudFront, manifestos anteriores e versões/aliases Lambda; praticar restauração conjunta de host/remotos e restauração de tráfego da API. Exigir confirmação pós-reversão e reconciliação de dados caso qualquer operação de escrita tenha ocorrido.
7. **Rastreabilidade:** para cada onda manter especificação BMAD e ADR, matriz de versões, PR/commit, origem dos artefatos, runs CI/CD, resultados, limitações, owner e plano de reversão; finalizar com commits/pushes e atualização dos três ambientes.

## Pendências e riscos conhecidos

- O fluxo público de recuperação de senha foi mantido temporariamente por decisão do usuário, mesmo sem validar identidade; a mudança de runtime não corrige o risco. Tratar o fluxo seguro em iniciativa separada prioritária.
- Tokens já emitidos podem permanecer válidos após troca de senha; limitação distribuída de tentativas e migração automática de hashes legados também são pendências separadas.
- Atualizar o template Angular de `main` sem apagar alterações de `develop` e registrar o resultado real de CI e promoção.
- A existência de uma versão publicada do Design System não prova que todos os MFEs carreguem o mesmo pacote em runtime; verificar lockfiles e negociação no host.
- Sem validação do piloto, coexistência Webpack/Native Federation e adoção de .NET 11 no Lambda continuam hipóteses.
