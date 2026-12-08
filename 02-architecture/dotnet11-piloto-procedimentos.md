# Piloto isolado .NET 11: API de procedimentos

## Estado

Experimento iniciado em 03/12/2026, com teste posterior em Lambda temporária isolada e sem mudança nos ambientes de dev, homologação ou produção. A branch `experiment/dotnet11-lambda` no repositório `vyracare-api-proceedings`, commit `0214126724fbfa771facc61165519d3368a4fe7c`, parte do `develop` `af499580f3be0ca3f70b3b3c30c4e25a4231770a`. **Não mesclar nem publicar a branch como está.**

O protótipo altera o alvo da API e dos testes de `net10.0` para `net11.0`, fixa o SDK 11.0.100 e atualiza JwtBearer para 11.0.0. A prova inicial usou uma imagem experimental `provided:al2023` e o emulador local; a validação posterior em Lambda temporária está registrada abaixo.

## Verificações

- Os sete testes existentes passaram na baseline .NET 10 e no protótipo .NET 11. A auditoria NuGet de dependências transitivas da API não reportou vulnerabilidades nas fontes consultadas no momento do teste.
- `dotnet publish` gerou pacote self-contained `linux-x64`. A API em contêiner SDK 11 respondeu `200` no health check e `401` à rota protegida sem token.
- A primeira inicialização na imagem `provided:al2023` falhou: faltava a biblioteca de internacionalização ICU. A imagem experimental instalou `libicu` sem habilitar modo de globalização invariante; após isso o emulador Lambda retornou `200` para `/health` e `401` sem token.
- Com MongoDB em rede Docker isolada e JWTs gerados para o teste, o emulador retornou `403` para usuário sem tenant; criou um procedimento sintético para uma empresa e confirmou que ele não era listado para outra. Os contêineres e a rede de teste foram removidos. O script limita o destino ao emulador em localhost e não recebe credenciais reais.

## Limites e próximos passos

O emulador não comprova tempo de inicialização no Lambda real, compatibilidade de infraestrutura, API Gateway, SSM, IAM, telemetria, custo ou patching. A imagem não é uma escolha arquitetural definitiva: uma função existente em ZIP pode exigir implantação paralela e roteamento para migrar para imagem. A atualização exige ADR de runtime próprio versus contêiner, estratégia de versão/alias, manutenção de imagens, revisão de dependências e testes com dados sintéticos no Lambda real.

Antes de produção, validar concorrência, erros de Mongo, persistência e isolamento mais amplos, contratos HTTP, dados legados e retorno ao runtime anterior; medir cold start, p95, memória e custo em ambiente controlado. O protótipo não executou testes específicos de formatação de datas ou moedas. Seguir dev → hml → prod após os gates do [plano executável](./plano-executavel-native-federation-dotnet11.md). Scripts e instruções estão em `experiments/dotnet11-lambda/` na branch experimental.

## Lambda temporária com pacote ZIP

O commit `4c0e33e` da branch experimental acrescenta o empacotamento ZIP e quatro testes automatizados aprovados. O pacote self-contained linux-x64 incluiu ICU 67 em modo app-local e configuração exclusivamente sintética. Seu tamanho comprimido foi 67.890.421 bytes, enviado por bucket S3 privado para uma função temporária `provided.al2023`, sem VPC e sem permissão para Parameter Store ou banco. A função respondeu 200 no health, 401 à rota protegida sem token e 403 a um token sintético sem empresa. A função, o objeto e bucket, o papel IAM e o grupo de logs temporários foram removidos e a ausência verificada.

A evidência de CRUD e isolamento entre dois tenants continua limitada ao emulador local. Na primeira execução, a função real não foi testada com banco, API Gateway ou dados reais; a validação posterior com API Gateway está registrada abaixo. O ZIP é uma alternativa técnica a avaliar, não uma decisão de arquitetura ou autorização para implantação. Permanecem os gates de segurança, gestão de patches do .NET e das bibliotecas ICU, rastreabilidade das dependências, observabilidade, desempenho, contratos, isolamento e rollback. O verificador do pacote confere configurações específicas, mas não garante ausência de credenciais em todos os arquivos.
## Contratos adicionais no emulador com ZIP

No commit experimental `6abb83e`, o teste de integração foi ampliado e executado contra o conteúdo do ZIP com ICU app-local e MongoDB sintético em rede Docker isolada. Passaram criação e validação de entrada, texto acentuado, preservação do preço 1234.56 e datas UTC, leitura por ID e recusa de leitura do ID por outra empresa, além dos testes anteriores. Os contêineres e a rede foram removidos. O teste cobre um valor e datas geradas pelo serviço, não uma matriz completa de valores, culturas ou fusos; continuava sem testar banco ou API Gateway no Lambda real nessa etapa.
## API Gateway temporária e Lambda real

Uma segunda função isolada `provided.al2023`, com o ZIP do piloto e configuração sintética, foi ligada a uma API Gateway HTTP temporária usando integração proxy. Pela URL HTTPS da API, `/health` retornou 200 e `/api/proceedings`, sem token, retornou 401. Foram removidos API, função, bucket e objeto, role e logs; a ausência foi verificada. A primeira tentativa foi encerrada por falha do processo AWS CLI e a seguinte por upload interrompido; recursos dessas tentativas foram limpos. O teste bem-sucedido usou upload multipart via S3.

A validação cobre somente transporte HTTP e resposta sem autenticação; não cobre autenticação por Gateway authorizer, CORS, CRUD, banco, concorrência, rollback ou métricas de desempenho e custo. Nenhuma API ou ambiente existente foi alterado. O teste com MongoDB continua restrito ao emulador local.
## Autenticação através da API Gateway temporária

Uma nova API HTTP e Lambda isoladas receberam somente configurações e tokens sintéticos. Além do health 200 e da rota protegida 401 sem token, o token inválido recebeu 401 e o token válido sem empresa recebeu 403. Com token sintético contendo empresa, uma requisição de cadastro incompleta chegou à validação ASP.NET e recebeu 400 com erros de campos obrigatórios. A verificação confirma passagem pela autenticação da aplicação até a validação, não criação ou persistência. Não foi configurado authorizer na API Gateway.

A API, Lambda, bucket, role e logs temporários foram removidos e a ausência verificada. Não havia banco conectado: uma prova AWS de CRUD e isolamento exige banco sintético acessível apenas à função temporária, com controle de rede, credenciais descartáveis, limpeza e custo delimitados. Não utilizar bancos de dev, homologação ou produção para preencher essa lacuna.
## Integração com MongoDB sintético na AWS

O pacote experimental foi executado em uma Lambda `provided.al2023` temporária, conectada a uma API Gateway HTTP temporária e a um MongoDB 7 descartável em EC2 na VPC padrão. O grupo de segurança do banco aceitou a porta 27017 apenas do grupo dedicado à Lambda; dados, credenciais e JWTs foram sintéticos. Foram comprovados cadastro (201), preservação do preço 1234,56, consulta pela empresa proprietária (200), recusa de consulta por ID para outra empresa (404) e listagem vazia da outra empresa (200). Os testes não usaram banco ou dados dos ambientes existentes.

Este teste é uma prova pontual e não substitui matriz de valores, concorrência, falhas de banco, segurança de imagem, testes de carga, medições de custos e desempenho, nem um rollback de tráfego. A implantação nos ambientes segue condicionada aos demais gates e à decisão de arquitetura e manutenção.
Limpeza: API Gateway, Lambda, instância EC2, bucket, role, grupo de logs e grupo de segurança do banco foram removidos. A instância ficou em estado `terminated`. Permaneceu o grupo de segurança da Lambda `sg-03e0285aabc08988c`, sem regras de entrada, associado à interface de rede `eni-017b7c140c282096c`, ainda `in-use` pela infraestrutura Lambda. A tentativa de exclusão aguardou aproximadamente quatro minutos e retornou dependência em uso. É necessário confirmar a remoção automática da interface e então excluir o grupo; não declarar a limpeza completa até verificar ambos. O papel da função foi removido pela rotina de limpeza, aspecto a avaliar caso a interface não seja liberada.
Um monitor local temporário verifica por até 45 minutos se a interface foi liberada e tenta excluir somente esse grupo, após conferir o nome. O resultado fica em cleanup-eni.log na pasta temporária vyracare-dotnet11-pilot/aws-isolated; sua execução não comprova, por si só, que a limpeza terminou.

Atualização da limpeza: conforme a [documentação AWS sobre ENIs de Lambda em VPC](https://docs.aws.amazon.com/lambda/latest/dg/configuration-vpc.html), apagar o papel de execução antes da ENI pode impedir sua remoção automática. Em nova verificação, `eni-017b7c140c282096c` permanecia `lambda` e `in-use`; a identidade local não tem `ec2:DeleteNetworkInterface`. A exclusão manual somente deve ser considerada quando a interface for identificada pela AWS como órfã (`interface`) e não estiver em uso. Em pilotos futuros, manter o papel com as permissões de rede até confirmar a remoção da ENI, e só depois apagar o papel e grupo de segurança.
## CI experimental e situação da limpeza

O commit `4c91b4ebae8860357d96f89f2dc993021c7f48f9` adicionou workflow restrito à branch experimental, sem credenciais AWS, upload de artefatos ou implantação. O [run 47182662183](https://github.com/vyracare/vyracare-api-proceedings/actions/runs/47182662183) passou nos testes .NET, nos quatro testes do empacotador e na geração e integridade do ZIP sintético. O runner alertou que `actions/checkout@v4` e `actions/setup-dotnet@v4` usam Node 20 e estão sendo executadas com Node 24; atualizar e validar as actions é pendência. A imagem e o ICU ainda não estão fixados por digest ou versão, e a CI não prova reprodutibilidade ou segurança de supply chain.

A ENI `eni-017b7c140c282096c` passou a `interface` e `available`, correspondendo aos critérios documentados pela AWS para interface órfã; o grupo `sg-03e0285aabc08988c` continua presente. A identidade `local_aws_user` tem `implicitDeny` para `ec2:DeleteNetworkInterface`, portanto não é possível executar a remoção manual com essa identidade. O monitor local foi encerrado, pois não remove ENIs órfãs. Após a exclusão autorizada da interface e conferência de ausência, excluir o grupo dedicado e conferir a ausência de ambos. Para próximos testes, manter a role até a ENI ser excluída.
## Atualização das actions

O commit `22b4ca4a1b39c510ec4e082498aaba4342ffb1d4` fixou `actions/checkout` v7.0.1 e `actions/setup-dotnet` v6.1.0 por SHA completo no workflow experimental. O [run 47183356341](https://github.com/vyracare/vyracare-api-proceedings/actions/runs/47183356341) passou sem o aviso anterior de Node 20. Imagem base e ICU continuam sem fixação rastreável e precisam de estratégia de atualização antes de promover. A identidade local permanece sem `ec2:DeleteNetworkInterface`; a ENI órfã continua disponível e o grupo de segurança continua pendente de limpeza autorizada.
## Fixação inicial de imagem e ICU

O commit `7864ec24e451a422117d6c42a6b35cb8d1b4fd74` fixou no Dockerfile experimental o digest da base `provided.al2023` e o pacote `libicu-67.1-7.amzn2023.0.4`. A imagem foi construída localmente e o [run 47184153263](https://github.com/vyracare/vyracare-api-proceedings/actions/runs/47184153263) passou em testes e empacotamento. Esses pins não fixam todos os insumos nem garantem builds idênticos ou ausência de vulnerabilidades: faltam processo de atualização, auditoria de segurança, inventário de dependências e verificação de disponibilidade do pacote. A identidade local continuava sem `ec2:DeleteNetworkInterface` no momento desta verificação; a ENI órfã permanecia disponível e pendente de limpeza autorizada.
## Auditoria NuGet no piloto

O commit `5de97d480d2564e951646251a6321b0b15834969` adicionou auditoria NuGet ao workflow experimental para os projetos da aplicação e testes, incluindo dependências transitivas. A etapa trata NU1900 a NU1905 como erros, incluindo falhas de obtenção dos dados de auditoria e vulnerabilidades conhecidas de qualquer severidade. As restaurações passaram localmente e no [run 47184837481](https://github.com/vyracare/vyracare-api-proceedings/actions/runs/47184837481), seguido pelos testes e verificação do ZIP. A cobertura depende das fontes NuGet configuradas e não abrange imagem base, ICU, componentes nativos ou vulnerabilidades desconhecidas. Esses componentes e a manutenção dos pins seguem pendentes antes da promoção.
## Varredura pontual da imagem de construção

Em 03/12/2026, Trivy 0.68.2, com base de vulnerabilidades atualizada em 03/12/2026, apontou oito ocorrências altas em `rpm`, `rpm-libs` e `sqlite-libs` na imagem local anterior. O commit `3174afe96141d12a7279492b4d245c8a82e76632` atualizou os pacotes da imagem experimental usando a release fixada do Amazon Linux `2023.12.20261127`. Uma nova varredura da imagem resultante não encontrou ocorrências altas ou críticas na base consultada; o health sintético no emulador retornou 200. O [run 47186349540](https://github.com/vyracare/vyracare-api-proceedings/actions/runs/47186349540) passou na auditoria NuGet, testes e empacotamento.

A imagem local serve para construir e extrair ICU; os pacotes de sistema identificados não são todos incluídos no ZIP. O resultado não comprova a segurança da plataforma Lambda, de todos os insumos ou de vulnerabilidades desconhecidas. Ainda são necessários varredura automatizada, SBOM e um processo recorrente para atualizar versões fixadas. A ENI órfã segue pendente: a identidade local continua sem `ec2:DeleteNetworkInterface`.
## Varredura automática experimental

O commit `e656d4d9e7f78e6a619401bcf8df04328230df0d` acrescentou à CI experimental a varredura da imagem com Trivy fixado por digest, falhando para vulnerabilidades altas ou críticas e erros da ferramenta. O [run 47186781711](https://github.com/vyracare/vyracare-api-proceedings/actions/runs/47186781711) passou, incluindo auditoria NuGet, testes e empacotamento. A verificação depende de uma base externa mutável e não prova ausência de vulnerabilidades desconhecidas, segurança da plataforma Lambda ou do ZIP implantado. Continuam necessários SBOM, atualização recorrente de pins, rollback, carga e demais gates.
## Ensaio isolado de reversão por alias

Uma Lambda temporária ZIP `provided.al2023` foi publicada em duas versões imutáveis com o mesmo código e chaves JWT sintéticas diferentes. Uma API Gateway HTTP apontou para o alias temporário. Um mesmo token sintético sem empresa recebeu 403 na versão 1, 401 após mudar o alias para a versão 2 e 403 após voltar à versão 1. Isso comprovou o caminho de tráfego via API Gateway e reversão do alias nesse cenário isolado. API, função, alias, bucket, role e logs foram removidos, com ausência dos recursos conferida.

As versões diferiam em configuração, não em código ou runtime; o ensaio não comprova reversão entre .NET 10 e .NET 11, funcionamento do Terraform, provisioned concurrency, contratos, dados gravados ou recuperação dos ambientes reais. O ZIP era o artefato sintético do piloto anterior, não uma implantação dos commits mais recentes. Persistem os demais gates do plano.
## Inventário de componentes experimental

O commit `86470c1401ee29166e7145a54ffb6f3220935760` acrescentou à CI a geração e validação de um SBOM CycloneDX da imagem de construção. O [run 47187775717](https://github.com/vyracare/vyracare-api-proceedings/actions/runs/47187775717) passou e armazenou o artefato `dotnet11-pilot-image-sbom` por sete dias. O inventário cobre a imagem experimental de construção, não representa necessariamente o ZIP, o runtime da AWS ou ambientes existentes. A conferência de licenças, a procedência de todos os insumos, a atualização recorrente e os demais gates continuam pendentes.
## Reversão isolada entre .NET 10 e .NET 11

Foi criada uma função ZIP temporária com uma versão publicada no runtime gerenciado `dotnet10`, compilada a partir da baseline de procedimentos `af499580f3be0ca3f70b3b3c30c4e25a4231770a`, e outra versão `provided.al2023` com o ZIP self-contained do piloto .NET 11. A API Gateway apontou para um alias; usando chaves JWT sintéticas distintas, a mesma requisição recebeu 403 na versão .NET 10, 401 na .NET 11 e 403 ao retornar à .NET 10. O alias permaneceu na versão publicada durante a atualização de configuração e código da versão não publicada. A API, função, bucket, role e logs temporários foram removidos e suas ausências conferidas.

Esse ensaio demonstra alternância de tráfego entre as duas configurações de runtime numa função temporária. Não valida rollback por Terraform, comportamento com dados gravados, concorrência, provisioned concurrency, contratos completos ou a revisão atual dos ambientes. O ZIP .NET 11 usado é o pacote sintético produzido anteriormente, não comprova implantação do commit mais recente.
## Valores adicionais e limite do emulador

O smoke local no commit `58efe85` verificou sequencialmente persistência de 0,01; 99,99; 1.234,56; e 999.999,99 e a ausência desses registros para outra empresa. Uma tentativa de invocações simultâneas encerrou o Lambda Runtime Interface Emulator com panic interno (`nil pointer`); não é evidência de falha ou sucesso de concorrência da aplicação. Os contêineres e a rede local foram removidos. O [run 47191308339](https://github.com/vyracare/vyracare-api-proceedings/actions/runs/47191308339) passou na CI experimental, que não executa esse smoke com Mongo. Concorrência ainda exige ensaio apropriado.
## Concorrência em Kestrel e CI

O teste `da8d024` executou 20 cadastros HTTP simultâneos, dez por empresa sintética, com Kestrel .NET 11 e MongoDB em rede Docker local. Verificou sucesso, identificadores distintos, valores e isolamento dos resultados; os recursos locais foram removidos. O commit `fdf3449` integrou o teste à CI experimental com imagens fixadas e limpeza dos contêineres. O [run 47192263345](https://github.com/vyracare/vyracare-api-proceedings/actions/runs/47192263345) passou, e seu log registra as 20 criações; auditoria, scan da imagem, SBOM e pacote também passaram.

Isso cobre concorrência limitada do servidor e banco em ambiente de teste. Não comprova concorrência de instâncias Lambda, capacidade sob carga, transações financeiras nem comportamento em dev, hml ou produção.

## Limpeza da rede do piloto — 08/12/2026

A interface `eni-017b7c140c282096c` ainda estava disponível, sem anexo, identificada com a descrição do piloto e vinculada somente ao grupo `sg-03e0285aabc08988c`. A identidade local continuava sem permissão de exclusão. Foi criado um papel OIDC temporário limitado à leitura dos recursos de rede e à exclusão desses dois identificadores. O [run 48118858095](https://github.com/vyracare/vyracare-infra-pipes-angular/actions/runs/48118858095) conferiu descrição, tipo, estado, vínculo e ausência de outras interfaces no grupo, removendo ambos com sucesso.

O papel, sua política e a variável temporária de ativação foram removidos; consultas independentes confirmaram a ausência da interface, do grupo e do papel. O workflow de uso único foi removido da branch experimental no commit `d180180`. A limpeza não altera as conclusões funcionais ou os gates pendentes da migração .NET 11.
