---
title: Piloto isolado .NET 11 na API de procedimentos
type: feature
created: 2026-12-03
status: in-review
route: dispatch
baseline_commit: 'af499580f3be0ca3f70b3b3c30c4e25a4231770a'
---

## Intencao e limites

Investigar o alvo .NET 11 na API de procedimentos sem modificar ambientes ou dados reais. Usar SDK compativel, pacote Linux independente e emulador Lambda/Mongo isolados; preservar a branch de experimento para revisao e nao interpretar sucesso local como aprovacao de deploy.

## Tarefas e aceite

- [x] Comparar testes da baseline .NET 10 e do alvo .NET 11.
- [x] Gerar pacote self-contained linux-x64 e verificar inicializacao no emulador Lambda.
- [x] Verificar health, token ausente, tenant ausente, criacao sintetica e isolamento entre duas empresas em MongoDB isolado.
- [x] Registrar dependencias nativas, riscos e passos para reproducao.
- [x] Validar inicializacao e respostas basicas em Lambda temporaria isolada com pacote ZIP e dados sinteticos; remover e conferir recursos temporarios.

## Verificacao e revisao

Sete testes passaram em cada runtime; auditoria NuGet da API nao reportou vulnerabilidades; o teste de integracao foi executado em contêineres isolados. A primeira imagem falhou por falta de ICU, resolvida na imagem experimental. Evidencias e limites: [relatorio do piloto](../../02-architecture/dotnet11-piloto-procedimentos.md). A branch permanece experimental; nao houve revisao independente automatizada nem deploy nos ambientes existentes.

## Validacao posterior na AWS

O commit experimental `4c0e33e` gerou um ZIP self-contained com ICU app-local, enviado por S3 a uma Lambda temporaria `provided.al2023`. As respostas foram 200 para health, 401 sem token e 403 com token sintetico sem empresa. Quatro testes do empacotador passaram. Recursos temporarios foram removidos e sua ausencia confirmada. Banco, API Gateway e CRUD entre empresas nao foram testados nessa Lambda.

- [ ] Definir runtime e estrategia de patches do .NET e ICU, avaliar seguranca e rastreabilidade, observabilidade e rollback.
- [ ] Validar contratos, banco e isolamento entre tenants, desempenho e custos em ambiente controlado.
- [ ] Promover somente depois dos gates, na ordem dev, homologacao e producao.
## Contratos adicionais locais

O commit `6abb83e` ampliou e executou o smoke do ZIP em emulador com Mongo sintetico: validacao, texto acentuado, um preco decimal, datas UTC e isolamento por ID e listagem. Contêineres e rede temporarios removidos. Permanecem pendentes a matriz de valores e culturas e os testes com banco e API Gateway no Lambda real.
## API Gateway temporaria

Foi validada uma API Gateway HTTP temporaria ligada a Lambda isolada com o ZIP e configuracao sintetica: health 200 e rota protegida sem token 401. API, Lambda, bucket, role e logs removidos e ausencia verificada. Nao foram exercitados banco, CRUD, authorizer, CORS, concorrencia ou rollback; a implantacao nos ambientes existentes continua pendente dos gates.
## Autenticacao HTTP na AWS

A API Gateway temporaria encaminhou token invalido (401), token valido sem empresa (403) e cadastro incompleto com token sintetico valido (400 com erros de campos obrigatorios). A ultima resposta confirma acesso ate a validacao, sem exercitar persistencia ou authorizer do Gateway. Recursos temporarios removidos e ausencia conferida. CRUD e isolamento AWS dependem de banco sintetico isolado e permanecem pendentes.
## Integracao sintetica na AWS

API Gateway, Lambda e MongoDB sintetico temporarios passaram na criacao (201), leitura da empresa proprietaria (200), recusa por ID a outra empresa (404) e listagem vazia da outra empresa (200), incluindo valor decimal 1234,56. Persistem testes de falha, concorrencia, carga, custos, seguranca, rollback e promocao controlada.
- [ ] Concluir limpeza da rede: verificar a liberacao da interface `eni-017b7c140c282096c` e excluir o grupo `sg-03e0285aabc08988c`, que nao possui entradas. Os demais recursos temporarios foram removidos e a instancia foi terminada.
## Decisao de runtime em preparacao

O [ADR preliminar](../../02-architecture/adr-preliminar-dotnet11-lambda.md) compara ZIP e imagem, recomenda continuar investigando ZIP e lista gates de seguranca, esteira e rollback. Nao autoriza implantacao. A limpeza da ENI depende do ciclo de vida Lambda e de permissoes; o papel nao deve ser removido antes da ENI em futuros testes.
## CI experimental

Commit `4c91b4e`, [run 47182662183](https://github.com/vyracare/vyracare-api-proceedings/actions/runs/47182662183): testes e pacote sintetico aprovados, sem deploy. Ha aviso de actions Node 20 e falta fixar origem e versoes da imagem e ICU. A ENI temporaria agora esta orfa e disponivel; a identidade local nao tem permissao para exclui-la. O monitor local foi encerrado e a limpeza permanece pendente de identidade autorizada.
O commit `22b4ca4` atualizou e fixou as actions por SHA; o [run 47183356341](https://github.com/vyracare/vyracare-api-proceedings/actions/runs/47183356341) passou. Permanecem o pinning e a manutencao da imagem/ICU, os gates de migracao e a limpeza autorizada da ENI orfa.
O commit `7864ec2` fixou o digest da imagem base e a versao ICU; a construcao local e o [run 47184153263](https://github.com/vyracare/vyracare-api-proceedings/actions/runs/47184153263) passaram. Permanecem manutencao, auditoria de seguranca, rastreabilidade dos demais insumos e limpeza autorizada da ENI orfa.
O commit `5de97d4` acrescentou auditoria NuGet direta e transitiva com erros para NU1900 a NU1905 no workflow experimental. O [run 47184837481](https://github.com/vyracare/vyracare-api-proceedings/actions/runs/47184837481) passou. Auditoria de imagem e ICU, manutencao e limpeza autorizada da ENI continuam pendentes.
Varredura pontual Trivy encontrou oito ocorrencias altas na imagem anterior; apos atualizacao dos pacotes na imagem experimental (`3174afe`), nao houve achados altos ou criticos na base consultada. Health no emulador e [CI 47186349540](https://github.com/vyracare/vyracare-api-proceedings/actions/runs/47186349540) passaram. O resultado nao cobre todos os riscos; faltam varredura recorrente, SBOM, atualizacao dos pins e limpeza autorizada da ENI.
A CI experimental `e656d4d` inclui varredura automatica da imagem com Trivy; o [run 47186781711](https://github.com/vyracare/vyracare-api-proceedings/actions/runs/47186781711) passou. Permanecem SBOM, manutencao de versoes, testes de carga e rollback, e limpeza autorizada da ENI.
Um ensaio AWS isolado alternou o alias de versao 1 para 2 e voltou para 1, confirmado por respostas 403 → 401 → 403 com JWT sintetico e configuracoes distintas. Recursos removidos e ausencia conferida. Nao valida reversao entre runtimes, Terraform, dados ou ambientes existentes.
A CI `86470c1` gerou e validou um SBOM CycloneDX da imagem experimental, armazenado por sete dias no [run 47187775717](https://github.com/vyracare/vyracare-api-proceedings/actions/runs/47187775717). Nao substitui o inventario do ZIP/runtime ou a revisao de licencas e procedencia.
Em teste AWS temporario, um alias alternou entre versao `dotnet10`, versao `provided.al2023` com .NET 11 e retorno a `dotnet10`; respostas 403 → 401 → 403 confirmaram a troca com tokens sinteticos. Recursos temporarios removidos e ausencia conferida. Rollback por Terraform, dados e operacao real seguem pendentes.
O smoke local `58efe85` passou para quatro valores decimais e isolamento sequencial. Invocacoes simultaneas causaram panic no proprio emulador Lambda; nao validam concorrencia. O [CI 47191308339](https://github.com/vyracare/vyracare-api-proceedings/actions/runs/47191308339) passou, sem executar esse smoke.
Teste `da8d024` de 20 criacoes simultaneas em Kestrel/Mongo sintetico passou localmente e foi integrado ao CI por `fdf3449`; o [run 47192263345](https://github.com/vyracare/vyracare-api-proceedings/actions/runs/47192263345) passou. Concorrencia Lambda e carga de producao permanecem pendentes.

## Autorização concorrente no Lambda isolado — 06/12/2026

O experimento `b5993c7` registra o ensaio de API Gateway e Lambda `provided.al2023` temporários, sem VPC e com ZIP e configuração sintéticos. Após uma chamada de health, 20 requisições simultâneas receberam os códigos esperados para ausência de token (401), token inválido (401), ausência de empresa (403) e payload inválido (400). A métrica CloudWatch `ConcurrentExecutions` mostrou máximo de 20 no período de um minuto consultado. A função, API, bucket, role e grupo de logs temporários foram removidos; consultas independentes confirmaram sua ausência.

O teste não usa banco e não comprova concorrência de gravações, isolamento de dados no Lambda, carga prolongada ou capacidade de produção. A verificação básica do ZIP sintético foi adicionada ao script após o ensaio e validada localmente com um pacote válido e outro rejeitado; ela não prova que todos os arquivos do ZIP estejam livres de dados sensíveis. Persistem os gates de segurança, runtime, retenção, rollback e publicação gradual.

## Atualização de segurança da imagem — 06/12/2026

As execuções [47670464085](https://github.com/vyracare/vyracare-api-proceedings/actions/runs/47670464085) e [47670566653](https://github.com/vyracare/vyracare-api-proceedings/actions/runs/47670566653) foram bloqueadas pelo Trivy após novos avisos de segurança na revisão Amazon Linux anterior. O commit `d788113` fixa a revisão de pacotes `2023.12.20261204`, publicada pela [AWS](https://docs.aws.amazon.com/linux/al2023/release-notes/relnotes-2023.12.20261204.html), para nova verificação sem desativar o bloqueio. A execução [47687979379](https://github.com/vyracare/vyracare-api-proceedings/actions/runs/47687979379) avalia a alteração; seu resultado deve ser conferido antes de qualquer promoção. O ensaio AWS anterior usou o pacote anterior e não valida a revisão atualizada.

Resultado: o [run 47687979379](https://github.com/vyracare/vyracare-api-proceedings/actions/runs/47687979379) concluiu com sucesso a auditoria NuGet, testes, varredura Trivy HIGH/CRITICAL, smoke concorrente sintético, verificação positiva e negativa do ZIP e geração do SBOM. A execução não publica aplicações e não substitui ensaio da revisão atualizada no Lambda AWS nem os gates de promoção entre ambientes.

## Novo ensaio AWS com pacote da revisão de segurança — 06/12/2026

Após o CI `47687979379`, foi montado outro ZIP sintético a partir da imagem que usa pacotes AL2023 `2023.12.20261204` e ICU 67; o binário publicado localmente foi reutilizado, sem alegação de compilação idêntica ao artefato do CI. O SHA-256 do ZIP foi `252ef71a1d5bc410712de484303d3e8611be1e53e22539ac843b4d70ebdbbb88`. A conferência do ZIP passou antes da criação de recursos. Uma função Lambda `provided.al2023` e API Gateway temporários, sem VPC ou banco, passaram no health e em 20 requisições simultâneas de autenticação e validação sintéticas. A limpeza foi executada e consultas independentes confirmaram ausência da função, API, bucket, role e grupo de logs. O ZIP contém apenas as bibliotecas extraídas para o experimento; a atualização dos pacotes da imagem de construção não determina a versão da plataforma Lambda gerenciada.

O resultado não valida operações com banco, isolamento de dados, carga prolongada, nem o comportamento em dev, homologação ou produção. Os gates de implantação permanecem pendentes.

## Consistência do empacotador sintético — 06/12/2026

O commit experimental `135edf2` alinhou verificações do gerador de ZIP com o pré-teste AWS: exige audience sintética e rejeita connection string Mongo e arquivos adicionais `appsettings.*.json`. Seis testes do empacotador passaram localmente em contêiner. A [esteira 47688852620](https://github.com/vyracare/vyracare-api-proceedings/actions/runs/47688852620) precisa ser conferida antes de promover a alteração. Essas verificações são limitadas à configuração e não garantem ausência de segredos em todos os demais arquivos.

A [esteira 47688852620](https://github.com/vyracare/vyracare-api-proceedings/actions/runs/47688852620) concluiu com sucesso os testes, a varredura de segurança, a validação do ZIP e a retenção do SBOM, sem implantação.

## Repetibilidade do empacotamento — 06/12/2026

O commit experimental `838db6f` fixa os timestamps das entradas do ZIP e mantém ordenação e permissões explícitas. Um teste cria dois pacotes com os mesmos arquivos após alterar seus timestamps e compara os bytes; os sete testes do empacotador passaram localmente. Essa evidência cobre somente o empacotamento com o mesmo conteúdo e ambiente de compressão: não demonstra build .NET reproduzível nem equivalência entre versões de ferramentas, sistemas ou bibliotecas de compressão. A esteira do commit deve ser conferida antes de sua promoção.

A [esteira 47689317808](https://github.com/vyracare/vyracare-api-proceedings/actions/runs/47689317808) passou nos testes, auditoria de dependências, varredura da imagem, validação do ZIP e retenção de SBOM. Não há implantação nessa esteira.

## Inventário do ZIP sintético — 06/12/2026

O commit experimental `cf0c853` adiciona inventário JSON de caminhos, tamanhos e SHA-256 dos arquivos internos e do próprio ZIP, com conferência do pacote antes de reter o inventário por sete dias na esteira. Dez testes locais passaram, incluindo alteração do pacote e nomes duplicados. A [esteira 47689861221](https://github.com/vyracare/vyracare-api-proceedings/actions/runs/47689861221) deve ser conferida. O ZIP não é retido pela esteira: o inventário não oferece assinatura, atestação de origem, SBOM de licenças ou verificação futura do pacote sem uma cópia do mesmo ZIP. A validação de segredos e procedência dos binários permanece necessária.

A [esteira 47689861221](https://github.com/vyracare/vyracare-api-proceedings/actions/runs/47689861221) passou; foram confirmados os artefatos separados dotnet11-pilot-zip-inventory e dotnet11-pilot-image-sbom. Não houve implantação.

## Inventário de componentes do ZIP — 06/12/2026

O commit experimental `36b7236` acrescenta à esteira a extração do ZIP sintético recém-gerado e um SBOM CycloneDX Trivy do conteúdo extraído, retido separadamente do SBOM da imagem e do inventário de hashes. O resultado local preliminar detectou componentes NuGet, incluindo MongoDB.Driver, mas não detectou as bibliotecas ICU copiadas; não é inventário completo do runtime nem comprova licenças, vulnerabilidades ou procedência. A [esteira 47690621513](https://github.com/vyracare/vyracare-api-proceedings/actions/runs/47690621513) deve ser conferida. A validação nativa do ICU e a retenção/verificação do próprio artefato permanecem pendentes.

A [esteira 47690621513](https://github.com/vyracare/vyracare-api-proceedings/actions/runs/47690621513) passou e reteve o SBOM do ZIP; o artefato baixado contém 32 componentes detectados, incluindo MongoDB.Driver e nenhum identificado como ICU. Não houve implantação.

## Evidência dos arquivos ICU — 06/12/2026

O commit experimental `8a999e8` compara os hashes das três bibliotecas ICU incluídas no inventário do ZIP com os arquivos da imagem e registra os metadados RPM da imagem associados ao hash do ZIP; treze testes locais passaram. A [esteira 47691497872](https://github.com/vyracare/vyracare-api-proceedings/actions/runs/47691497872) deve ser conferida. A correspondência prova igualdade com os arquivos da imagem examinada, não autenticidade da origem, assinatura, integridade do RPM instalado, revisão de licença ou ausência de vulnerabilidades. As licenças são apenas metadados informados pelo RPM; o ICU segue ausente do SBOM gerado automaticamente do ZIP.

A [esteira 47691497872](https://github.com/vyracare/vyracare-api-proceedings/actions/runs/47691497872) passou. O artefato conferido registra libicu 67.1-7.amzn2023.0.4 e a correspondência dos três arquivos ICU com a imagem. Não houve implantação.

## Indisponibilidade e recuperação de Mongo sintético — 06/12/2026

O commit experimental `8204e45` acrescenta ao CI um teste de leitura autenticada com Mongo sintético em contêiner: resposta 200 antes da parada, resposta 5xx durante indisponibilidade e nova resposta 200 após reiniciar o mesmo banco. O timeout de seleção é configurado em cinco segundos somente no ensaio. O teste não escreve registros e executa no runner isolado; não mede o Lambda, a rede real ou o tempo de recuperação em produção. A [esteira 47691997327](https://github.com/vyracare/vyracare-api-proceedings/actions/runs/47691997327) deve ser conferida para conhecer o resultado.

A [esteira 47691997327](https://github.com/vyracare/vyracare-api-proceedings/actions/runs/47691997327) passou: a leitura retornou 200 antes da parada, 500 durante a indisponibilidade e 200 após o reinício do Mongo sintético. O comportamento foi observado no Kestrel em contêiner, não no Lambda AWS. Não houve implantação.
