---
title: Migracao Native Federation e .NET 11
type: initiative-plan
created: 2026-12-03
status: planning
---

## Intencao

Migrar o shell e cinco MFEs para Native Federation e evoluir seis APIs para .NET 11 sem perder isolamento por empresa, contratos, compatibilidade mobile ou capacidade de reversao. O plano detalhado, fontes, inventario e criterios estao em [plano executavel](../../02-architecture/plano-executavel-native-federation-dotnet11.md).

## Restricoes

- Promover cada incremento em dev, homologacao e producao nessa ordem, com versoes rastreaveis, configuracoes proprias e evidencias de teste.
- Usar BMAD e o Design System para componentes macro reutilizaveis; preservar alteracoes locais existentes.
- Native Federation e .NET 11 sao alvos de migracao, nao caracteristicas atuais implantadas. A coexistencia de federacoes e o uso de runtime .NET 11 em Lambda precisam de prova.
- Nao copiar dados reais entre ambientes para fins de teste; testes autenticados usam identidades e dados apropriados ao ambiente.

## Epicos e historias planejadas

- [ ] E0: capturar baseline de versoes implantadas, contratos, desempenho, dependencias, mobile, logs e rollback.
- [ ] E1: executar piloto do shell e dashboard com Native Federation; testar coexistencia e registrar ADR de corte e reversao.
- [ ] E2: adaptar esteira Angular, migrar cinco remotos e shell em ondas ou corte coordenado, conforme resultado do piloto.
- [ ] E3: reconciliar `templates-angular` entre main e develop, gerar projeto e validar Design System e template.
- [ ] E4: comparar runtime proprio e imagem .NET 11 para Lambda e registrar ADR incluindo seguranca, patches, custos e rollback.
- [ ] E5: pilotar API de procedimentos com dados sinteticos e migrar as demais APIs por ondas com testes de dominio e seguranca.
- [ ] E6: validar atualizacoes assinadas e compatibilidade do aplicativo Android por ambiente; registrar limites da automacao nativa.
- [ ] E7: atualizar templates, workflows, arquitetura e evidencias; comprovar entrega em cada ambiente e concluir commits e pushes.

## Criterios de conclusao

Todos os repositorios previstos operam com a versao alvo escolhida, testes autenticados e de tenant passam nos tres ambientes, o app Android foi validado com o canal correto e rollback foi demonstrado. Bloqueio de runtime, incompatibilidade de coexistencia, falta de acesso ou teste nao executado deve permanecer registrado, sem marcar a iniciativa como concluida. O fluxo legado de recuperacao de senha permanece risco separado.

## Progresso do piloto

O piloto inicial local foi executado e preservado em branches experimentais; a convivencia foi demonstrada apenas com APIs simuladas. Permanecem pendentes revisao tecnica, CI/CD, ambientes, autenticacao real e dispositivo. Evidencias: [relatorio do piloto](../../02-architecture/native-federation-piloto.md). Nenhuma API foi migrada para .NET 11 nesta etapa.

## Progresso do piloto .NET 11

A API de procedimentos foi testada em net11.0, inclusive no emulador Lambda com MongoDB e empresas sinteticas. A imagem base precisou de ICU. O resultado e local; permanecem pendentes ADR, Lambda real, pipelines, metricas e promocao. Detalhes: [relatorio do piloto .NET](../../02-architecture/dotnet11-piloto-procedimentos.md).

## Proposta revisável da API de procedimentos — 08/12/2026

O [PR de rascunho 32](https://github.com/vyracare/vyracare-api-proceedings/pull/32) reúne a branch experimental `8204e45`, que altera o SDK e o framework da API para .NET 11 e inclui a validação do pacote sintético. A [segunda tentativa do CI 47691997327](https://github.com/vyracare/vyracare-api-proceedings/actions/runs/47691997327/attempts/2) passou nos testes .NET, testes do empacotador, auditoria NuGet, construção e análise da imagem, pacote e inventários do piloto.

O PR permanece em rascunho: o CD existente e o runtime gerenciado implantado usam .NET 10. A adaptação operacional para .NET 11, manutenção das dependências nativas, rollback e validação autenticada e de isolamento nos ambientes ainda são necessários antes de integrá-lo. A execução não fez deploy nem demonstra funcionamento dos ambientes reais.

## Seleção de SDK no CI genérico — 08/12/2026

O [PR 18 da infraestrutura .NET](https://github.com/vyracare/vyracare-infra-pipes-dot-net/pull/18), integrado em `7aa0ba5`, adiciona ao CI genérico a opção explícita de versão do SDK, mantendo `10.0.404` como padrão. O [CI 48140835660](https://github.com/vyracare/vyracare-api-proceedings/actions/runs/48140835660) chamou a revisão proposta com a API de procedimentos em .NET 10 pelo padrão e .NET 11 pela opção, concluindo build e testes de ambos. O workflow continua gerando publicação dependente do runtime; esta alteração não adapta o CD ou instala o runtime nas Lambdas.

O rascunho da API recebeu o teste de integração do CI no commit `940103e`; o [piloto completo 48140834504](https://github.com/vyracare/vyracare-api-proceedings/actions/runs/48140834504) também passou. Nenhuma API foi publicada nesta etapa; permanecem os gates de runtime, empacotamento, segurança, observabilidade e rollback.

## Preparação do runtime Lambda genérico — 08/12/2026

O [PR de rascunho 19](https://github.com/vyracare/vyracare-infra-pipes-dot-net/pull/19) prepara uma opção explícita de runtime próprio .NET 11 em `provided.al2023` na infraestrutura genérica, mantendo `dotnet10` como padrão. O modo opcional exige a presença de bootstrap, três arquivos ICU 67 e a configuração app-local correspondente. Cinco testes Terraform com providers simulados passaram localmente e no [CI 48143446188](https://github.com/vyracare/vyracare-infra-pipes-dot-net/actions/runs/48143446188). A primeira execução do CI revelou hashes Linux ausentes no lockfile; eles foram adicionados sem mudar as versões dos providers.

Os arquivos dos testes são marcadores sintéticos. As verificações de Terraform conferem somente nomes e configuração, não conteúdo, arquitetura, permissão executável, procedência ou segurança do pacote. O CD existente ainda não prepara nem seleciona esse modo; o PR permanece em rascunho até a adaptação e validação do empacotamento real, manutenção, observabilidade, rollback e integração. Nenhum recurso AWS ou ambiente foi alterado nesta etapa.

## Verificação estrutural do ZIP do piloto — 08/12/2026

O commit `2d0d4f1` do [rascunho da API de procedimentos](https://github.com/vyracare/vyracare-api-proceedings/pull/32) adiciona verificação do ZIP para caminhos inseguros e duplicados, limite descompactado, bootstrap executável, cabeçalhos ELF x86-64, bibliotecas de runtime e ICU, configuração self-contained .NET 11 e CRC. Os 19 testes Python do empacotamento passaram localmente; a verificação também passou no ZIP sintético anterior de 371 entradas. O [CI 48145748544](https://github.com/vyracare/vyracare-api-proceedings/actions/runs/48145748544) passou com a nova etapa.

Essas verificações não comprovam autenticidade, ausência de segredos, integridade completa dos binários ou funcionamento em produção. O empacotador permanece restrito a configuração sintética e ainda não integra o CD. Nenhum ambiente foi alterado.

## Variáveis de ambiente da API piloto — 08/12/2026

Na revisão do CD genérico e da API de procedimentos, observou-se que a esteira exporta nomes como `JWT_ISSUER`, `JWT_AUDIENCE` e `CORS_ALLOWED_ORIGINS`, enquanto a API lê seções hierárquicas do ASP.NET; os nomes legados não eram traduzidos para essas seções. O bootstrap também verificava a presença de `JWT_KEY` e `MONGO_URI` sem mapeá-los às respectivas chaves de configuração. Isso pode levar ao uso de valores padrão ou à falha de inicialização quando esses nomes são usados; esta análise não comprova os valores efetivos dos ambientes.

No rascunho [PR 32](https://github.com/vyracare/vyracare-api-proceedings/pull/32), o commit `71b779d` mapeia esses nomes legados para as seções esperadas, preserva a precedência de variáveis hierárquicas explícitas e rejeita variantes ambíguas. Passaram 11 testes .NET e o [CI 48147549727](https://github.com/vyracare/vyracare-api-proceedings/actions/runs/48147549727), incluindo inicialização e 20 criações simultâneas em Mongo sintético com os nomes legados e valores padrão divergentes. A alteração permanece no piloto e não corrige ou modifica as APIs implantadas; as demais APIs e o contrato final de configuração ainda exigem revisão.

Uma consulta somente aos nomes das variáveis das três funções de procedimentos em 08/12/2026 mostrou `JWT_PARAMETER_NAME`, `MONGO_PARAMETER_NAME`, `Mongo__Database` e `TENANCY_INTERNAL_API_KEY_PARAMETER_NAME`; os nomes legados tratados pela correção não estavam presentes. A consulta não expôs ou validou valores, nem comprova os fluxos autenticados dos ambientes.

O [PR 33](https://github.com/vyracare/vyracare-api-proceedings/pull/33), commit `20f4008`, prepara a mesma correção para a versão .NET 10 existente. Passaram 11 testes locais, um ensaio isolado de JWT, Mongo e CORS sintéticos com 20 criações e isolamento de duas empresas, e o [CI 48149635628](https://github.com/vyracare/vyracare-api-proceedings/actions/runs/48149635628). O PR aguarda revisão independente exigida pelo GitHub; nenhum deploy da correção ocorreu. Após integração, validar e promover dev → homologação → produção.

Em 08/12/2026, foi feita uma revisão estática das branches `develop` das demais APIs: atendimentos (`02df6ca`), autenticação (`bc1731f`), clientes (`9597109`), financeiro (`eef2d4b`) e tenancy (`01f5925`). Seus bootstrappers tratam explicitamente `MONGO_URI` e `JWT_KEY`, mas não foi encontrado código C# para os aliases `JWT_ISSUER`, `JWT_AUDIENCE` e `CORS_ALLOWED_ORIGINS`. É necessário confirmar o contrato de configuração efetivo e testar cada serviço antes de aplicar uma solução; a inspeção não demonstra falha nos ambientes nem altera serviços implantados.

Na mesma data, uma consulta apenas aos nomes de variáveis das 15 funções Lambda dessas cinco APIs em dev, homologação e produção não identificou `JWT_ISSUER`, `JWT_AUDIENCE`, `CORS_ALLOWED_ORIGINS`, nem os equivalentes hierárquicos `Jwt__Issuer`, `Jwt__Audience` e `Cors__AllowedOrigins`. As funções consultadas usam runtime `dotnet10`. Não foram consultados valores, parâmetros SSM ou outras fontes de configuração; isso não valida os fluxos autenticados ou CORS dos ambientes. A correção das demais APIs depende de confirmar o contrato e realizar testes por serviço.

Em 08/12/2026, os endpoints públicos `/health` das APIs de atendimentos, clientes, financeiro e procedimentos responderam HTTP 200 em dev, homologação e produção (12 respostas). As implementações consultadas retornam um estado estático: a checagem não valida banco de dados, autenticação, isolamento entre empresas ou operações de negócio. Autenticação e tenancy não foram incluídas nessa verificação. Nenhuma alteração foi implantada.

Em 08/12/2026, requisições sem credenciais a `GET /api/auth/me` e `GET /api/tenancy/internal/users/nonexistent-smoke-test/memberships` retornaram HTTP 401 nos três ambientes. O identificador usado na rota interna é fictício e os corpos das respostas não foram coletados. A evidência demonstra apenas a recusa dessas requisições específicas; não verifica credenciais válidas, conectividade com banco, outras rotas ou isolamento de tenants.

O commit `05653cd` do [piloto .NET 11](https://github.com/vyracare/vyracare-api-proceedings/pull/32) exige também a DLL e o arquivo `.deps.json` da aplicação na validação estrutural do ZIP. Os 20 testes Python passaram localmente e o verificador aceitou o pacote sintético existente com 371 entradas. A presença dos arquivos não comprova sua integridade ou execução; o piloto continua sem implantação e sujeito aos gates já descritos.

O [CI 48158458923](https://github.com/vyracare/vyracare-api-proceedings/actions/runs/48158458923) passou para o commit `05653cd` do piloto, sem deploy.

O template Angular 22 de `develop` passou pelo [CI 46540155443](https://github.com/vyracare/templates-angular/actions/runs/46540155443), que gera um projeto e executa build e testes. O [PR 23](https://github.com/vyracare/templates-angular/pull/23) foi integrado à branch de release em `0d97ac8`; a [esteira 48163549637](https://github.com/vyracare/templates-angular/actions/runs/48163549637) passou e abriu o [PR 24](https://github.com/vyracare/templates-angular/pull/24) para `main`, que exige revisão independente. Este template usa Module Federation e não conclui a migração para Native Federation; não houve deploy AWS.

Na revisão do [PR 17 do template .NET](https://github.com/vyracare/template-dot-net-api/pull/17), commit `435087d`, o projeto gerado exige autenticação nas rotas de controller, mas o repositório de exemplo consulta por identificador ou lista toda a coleção sem filtro de tenant. O CI existente passou, porém isso não valida isolamento entre empresas. Antes de integrar ou usar esse template para serviços multi-tenant, definir e implementar o contexto de tenant confiável e o escopo das consultas, com testes de acesso entre empresas. O template permanece em .NET 10; essa constatação não demonstra uma falha nas APIs implantadas.

O [PR 18](https://github.com/vyracare/template-dot-net-api/pull/18), commit `35fb612`, propõe exigir claims de tenant, vínculo e papel e limitar gravações e leituras ao tenant do JWT autenticado. O projeto gerado passou em sete testes locais; um teste adicional temporário com MongoDB descartável validou escrita e isolamento de listagem e consulta por ID para duas empresas (oito testes no total). Naquele momento, o teste com Mongo não integrava a CI. Nenhuma aplicação foi implantada.

O commit `4196313` acrescenta o teste de isolamento Mongo ao projeto gerado e configura um serviço Mongo descartável no CI proposto; localmente passaram oito testes, incluindo a integração. Sem `TEST_MONGO_URI`, o teste de integração é explicitamente marcado como ignorado. Um ensaio HTTP local separado com tokens sintéticos confirmou 401 sem credenciais, 403 com claims incompletas, criação e leitura pela empresa dona e 404 e listagem vazia para outra empresa. Esse ensaio HTTP ainda não integra o CI. O PR continua sujeito a revisão e nenhum ambiente foi alterado.

O [CI 48204941823](https://github.com/vyracare/template-dot-net-api/actions/runs/48204941823) passou com a integração Mongo. O commit `fe3cc84` propõe automatizar o ensaio HTTP na esteira e remove do gerador os nomes de parâmetros SSM de produção que eram definidos por padrão: `MONGO_PARAMETER_NAME` e `JWT_PARAMETER_NAME` devem ser fornecidos para o ambiente adequado. O teste HTTP e a geração sem parâmetros padrão passaram localmente; o CI do novo commit permanece necessário para validar a integração da esteira. Não houve deploy.

O [CI 48207199933](https://github.com/vyracare/template-dot-net-api/actions/runs/48207199933) passou incluindo Mongo, teste HTTP e publicação local do projeto gerado. O [PR 18](https://github.com/vyracare/template-dot-net-api/pull/18) foi integrado à branch de modernização pelo commit `12e5f63`, validado no [CI 48214844069](https://github.com/vyracare/template-dot-net-api/actions/runs/48214844069) e integrado a `develop` pelo [PR 17](https://github.com/vyracare/template-dot-net-api/pull/17), commit `04318da`. O [PR 22](https://github.com/vyracare/template-dot-net-api/pull/22) integrou a revisão à branch de release no commit `b1f8d92`; o [PR 23](https://github.com/vyracare/template-dot-net-api/pull/23) integrou-a a `main` em `00a72cc`. As actions usadas no CI emitiram aviso de Node 20 legado e devem ser atualizadas. O template permanece em .NET 10; nenhum ambiente de aplicação foi alterado.

Em 09/12/2026, o [PR 24](https://github.com/vyracare/template-dot-net-api/pull/24) fixou revisões de `actions/checkout` e `actions/setup-dotnet` compatíveis com Node 24 nos workflows do template e nos workflows gerados. O [CI 48217198365](https://github.com/vyracare/template-dot-net-api/actions/runs/48217198365) passou com os testes de geração, Mongo e HTTP; uma geração local também confirmou a substituição nos workflows gerados. A revisão foi integrada a `develop` em `a5821c1`, à release pelo [PR 25](https://github.com/vyracare/template-dot-net-api/pull/25) e a `main` pelo [PR 26](https://github.com/vyracare/template-dot-net-api/pull/26), commit `304ac4f`. Isso não valida nem atualiza as actions de outros repositórios; não houve deploy AWS.

## Situação e caminho para conclusão — 09/12/2026

- **Revisões bloqueadas:** [template Angular 24](https://github.com/vyracare/templates-angular/pull/24), [procedimentos 33](https://github.com/vyracare/vyracare-api-proceedings/pull/33), [dashboard 57](https://github.com/vyracare/vyracare-app-dashboard-mfe/pull/57) e [shell 132](https://github.com/vyracare/vyracare-app-shell/pull/132) aguardam revisão independente no GitHub. Após aprovação, verificar novamente checks e conteúdo, integrar e acompanhar o pipeline de cada repositório.
- **Native Federation:** concluir a revisão e o contrato operacional do shell e dos cinco remotos, publicação versionada, controles de origem, permissões, CSP/CORS, cache e rollback. Validar com autenticação, permissões e isolamento reais usando dados apropriados em dev; promover a mesma revisão para homologação e produção nessa ordem; testar também o Android instalado. Os testes locais com mocks e os builds opcionais não provam que Native Federation esteja ativo nos ambientes.
- **.NET 11:** a consulta de 09/12/2026 listou 18 funções das seis APIs com runtime configurado `dotnet10`; isso não identifica o runtime de cada versão publicada ou alias. O [piloto de procedimentos 32](https://github.com/vyracare/vyracare-api-proceedings/pull/32) e a [infraestrutura 19](https://github.com/vyracare/vyracare-infra-pipes-dot-net/pull/19) permanecem em rascunho. Concluir estratégia de runtime e CD, atualização de dependências nativas, observabilidade e rollback; provar o piloto em Lambda com dados sintéticos e depois migrar as seis APIs por ondas em dev → homologação → produção.
- **Fechamento:** confirmar a versão realmente servida em cada ambiente e alias, executar fluxos autenticados e isolamento multi-tenant, conferir permissões e integrações, validar o aplicativo Android e demonstrar reversão. Atualizar templates e documentação e registrar commits, pipelines e evidências. Não marcar a iniciativa concluída apenas com builds, respostas de saúde ou testes simulados.

A esteira de `main` do template .NET no commit `304ac4f` também passou no [run 48217669596](https://github.com/vyracare/template-dot-net-api/actions/runs/48217669596); o template permanece em .NET 10 e essa esteira não implanta APIs.

No [rascunho de infraestrutura .NET 19](https://github.com/vyracare/vyracare-infra-pipes-dot-net/pull/19), o commit `d0bd9d3` acrescenta ao modo experimental a verificação de nome seguro do assembly e presença da DLL, arquivos `.deps.json` e `.runtimeconfig.json` e bibliotecas do runtime. A validação e sete testes Terraform passaram localmente com providers simulados e marcadores sintéticos. As verificações não validam o conteúdo, proveniência, arquitetura ou execução dos arquivos e não substituem o validador de ZIP ou os demais gates; nenhum recurso AWS foi criado ou alterado.

Em 09/12/2026, o pacote sintético de procedimentos já produzido pelo piloto foi extraído em diretório temporário e submetido às regras do Terraform `d0bd9d3`, usando o assembly `Vyracare.Api.Proceedings` e providers simulados. O teste adicional e os sete testes existentes passaram (oito no total), confirmando compatibilidade de nomes e presença dos arquivos naquele pacote. O teste não executou o pacote, não integra a CI nem utilizou credenciais ou recursos AWS. O CD genérico continua publicando pacotes dependentes do runtime .NET 10; a adaptação para entrega .NET 11, seus testes e demais gates continuam pendentes.

O commit `5ed8057` do [piloto de procedimentos](https://github.com/vyracare/vyracare-api-proceedings/pull/32) repete essa compatibilidade no CI: constrói e valida o ZIP sintético, extrai o conteúdo e executa testes Terraform com providers simulados sobre a revisão de infraestrutura `d0bd9d3`, incluindo rejeição de assembly ausente. Os dois testes adicionais e os sete testes anteriores passaram localmente e no [CI 48307511415](https://github.com/vyracare/vyracare-api-proceedings/actions/runs/48307511415). A execução alertou que `hashicorp/setup-terraform` usa Node 20 e é executada pelo runner com Node 24; a atualização dessa action permanece pendente. A proposta não faz deploy nem substitui testes de runtime, segurança ou rollback.

O commit `91f2c88` atualiza a action de instalação do Terraform no piloto para `hashicorp/setup-terraform` v4.0.1, fixada por SHA e declarando Node 24. O CI desse commit deve ser concluído para validar a troca; isso não atualiza os workflows dos demais repositórios.

O [CI 48308315336](https://github.com/vyracare/vyracare-api-proceedings/actions/runs/48308315336) passou com a action atualizada no piloto. A mesma revisão da action foi aplicada à infraestrutura experimental no commit `ec74c44` e validada no [CI 48308926419](https://github.com/vyracare/vyracare-infra-pipes-dot-net/actions/runs/48308926419). O commit `57dc871` do piloto fixa essa nova revisão da infraestrutura; sua execução de CI deve ser conferida. As alterações permanecem em rascunho, sem deploy.

O [CI 48309095560](https://github.com/vyracare/vyracare-api-proceedings/actions/runs/48309095560) passou com a infraestrutura `ec74c44`. O commit `f5a421a` acrescenta ao piloto um teste com o provider `archive` real e AWS simulada, seguido da validação estrutural do ZIP produzido por Terraform, incluindo permissão do bootstrap no runner Linux. Dez testes Terraform passaram localmente em Windows com o pacote sintético; a verificação Linux do ZIP depende do novo CI. O teste não aplica Terraform nem publica o pacote.

O [CI 48309971700](https://github.com/vyracare/vyracare-api-proceedings/actions/runs/48309971700) passou os dez testes e a validação do ZIP gerado em Linux. O commit `548fcfa` adiciona comparação dos nomes, tamanhos e SHA-256 dos arquivos internos entre o ZIP do piloto e o gerado por Terraform, independentemente da compressão ou do hash global do ZIP; a comparação e seus quatro testes passaram localmente, e o novo CI permanece pendente. Uma execução local da suíte Python completa em Windows apresentou falha ao criar symlink sem privilégio e outra no fixture de barra invertida normalizada pelo `zipfile` do Windows; esses cenários precisam de ajuste portátil. A suíte anterior passou no CI Linux. Nenhuma aplicação foi implantada.

O [CI 48311078892](https://github.com/vyracare/vyracare-api-proceedings/actions/runs/48311078892) passou com a comparação dos conteúdos. O commit `927a9e5` preserva o nome com barra invertida no fixture e valida o nome original da entrada antes da normalização do Windows; o teste de symlink é ignorado somente quando o Windows nega o privilégio de criação. Localmente, 20 testes Python passaram e um foi explicitamente ignorado por essa restrição. A execução Linux do novo commit, onde o teste de symlink deve ocorrer, permanece necessária. Não houve deploy.

O [CI 48312015617](https://github.com/vyracare/vyracare-api-proceedings/actions/runs/48312015617) passou em Linux após a correção de caminhos. O commit `ca7800f` da [infraestrutura experimental](https://github.com/vyracare/vyracare-infra-pipes-dot-net/pull/19) acrescenta ao CI genérico a opção `self-contained`, desativada por padrão, e verifica a biblioteca `libcoreclr.so` quando ativada. O commit `7551da5` do piloto chama essa revisão; o [CI 48312709217](https://github.com/vyracare/vyracare-api-proceedings/actions/runs/48312709217) passou para o padrão .NET 10 e o opt-in .NET 11. O CI alertou que checkout e setup-dotnet ainda usam Node 20. A opção não prepara ICU ou bootstrap, não altera o CD e não autoriza deploy.

O commit `15b8c6f` atualiza checkout e setup-dotnet no CI genérico experimental para revisões fixadas compatíveis com Node 24. O commit `683ce0d` do piloto chama essa revisão nos dois modos; o [CI 48313196541](https://github.com/vyracare/vyracare-api-proceedings/actions/runs/48313196541) passou nos testes e builds padrão .NET 10 e autossuficiente .NET 11. Nenhum ambiente foi alterado.

O commit `4f24841` da infraestrutura experimental acrescenta um verificador estrutural da pasta de publicação .NET 11: arquivos obrigatórios, caminhos de arquivos exigidos sem symlink, bootstrap executável em Linux, cabeçalhos ELF x86-64 e runtimeconfig. O pacote sintético existente passou localmente; três testes passaram e um teste de permissões Unix foi ignorado em Windows. O [CI Linux 48314628518](https://github.com/vyracare/vyracare-infra-pipes-dot-net/actions/runs/48314628518) passou com os quatro testes. O commit `42993c6` do piloto incorpora essa verificação antes do teste Terraform; o [CI 48314798228](https://github.com/vyracare/vyracare-api-proceedings/actions/runs/48314798228) deve concluir. O verificador não analisa todos os arquivos, autenticidade ou vulnerabilidades, nem está integrado ao CD. Nenhuma implantação ocorreu.

O [CI integrado 48314798228](https://github.com/vyracare/vyracare-api-proceedings/actions/runs/48314798228) passou com o pré-teste e o pacote sintético. O commit `ff76297` da infraestrutura experimental amplia a varredura da pasta para recusar symlinks e arquivos especiais em qualquer caminho e limitar o tamanho total a 250 MiB. O pacote sintético passou localmente; quatro testes passaram no Windows e dois foram ignorados por limitações de permissão e semântica Unix. O [CI Linux 48315501259](https://github.com/vyracare/vyracare-infra-pipes-dot-net/actions/runs/48315501259) passou com a nova revisão. A verificação permanece fora do CD e não comprova ausência de segredos, vulnerabilidades ou segurança do pacote.

O piloto de procedimentos `1fa5c88` usa a revisão `ff76297` no [CI 48316005395](https://github.com/vyracare/vyracare-api-proceedings/actions/runs/48316005395), que precisa concluir. O commit `60bbd06` da infraestrutura adiciona um teste específico de recusa de arquivo especial; no Windows quatro testes passaram e três foram ignorados por dependerem de recursos ou permissões Unix. O [CI Linux 48316077102](https://github.com/vyracare/vyracare-infra-pipes-dot-net/actions/runs/48316077102) passou. Nenhuma alteração foi implantada.

O [CI 48316005395](https://github.com/vyracare/vyracare-api-proceedings/actions/runs/48316005395) passou. O commit `1a56b65` da infraestrutura experimental introduz montagem reutilizável **apenas para testes sintéticos**, substituindo appsettings por configuração sintética e validando estruturalmente a pasta resultante; o [CI 48316850845](https://github.com/vyracare/vyracare-infra-pipes-dot-net/actions/runs/48316850845) passou. O commit `0be71c7` do piloto propõe comparar, no CI, o conteúdo do pacote dessa montagem com o pacote existente da mesma execução. Em teste local, o montador aceitou o publish sintético; a comparação com um pacote antigo divergiu em appsettings, que usa outra configuração sintética. O novo CI deve comprovar ou refutar equivalência na mesma execução. O montador não comprova ausência de segredos em outros arquivos e não está autorizado para produção ou integrado ao CD.

O [CI 48316939602](https://github.com/vyracare/vyracare-api-proceedings/actions/runs/48316939602) passou: os arquivos do pacote criado pelo montador reutilizável coincidiram com os do pacote sintético produzido pelo piloto na mesma execução; a comparação com o ZIP do provider Terraform também passou. O Terraform usou provider AWS simulado. Isso não valida publicação, segurança de todos os arquivos ou configuração de ambientes reais; o CD de produção ainda não utiliza o montador.
