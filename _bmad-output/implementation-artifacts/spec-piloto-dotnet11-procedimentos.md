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

Sete testes passaram em cada runtime; auditoria NuGet da API nao reportou vulnerabilidades; o teste de integracao foi executado em cont√™ineres isolados. A primeira imagem falhou por falta de ICU, resolvida na imagem experimental. Evidencias e limites: [relatorio do piloto](../../02-architecture/dotnet11-piloto-procedimentos.md). A branch permanece experimental; nao houve revisao independente automatizada nem deploy nos ambientes existentes.

## Validacao posterior na AWS

O commit experimental `4c0e33e` gerou um ZIP self-contained com ICU app-local, enviado por S3 a uma Lambda temporaria `provided.al2023`. As respostas foram 200 para health, 401 sem token e 403 com token sintetico sem empresa. Quatro testes do empacotador passaram. Recursos temporarios foram removidos e sua ausencia confirmada. Banco, API Gateway e CRUD entre empresas nao foram testados nessa Lambda.

- [ ] Definir runtime e estrategia de patches do .NET e ICU, avaliar seguranca e rastreabilidade, observabilidade e rollback.
- [ ] Validar contratos, banco e isolamento entre tenants, desempenho e custos em ambiente controlado.
- [ ] Promover somente depois dos gates, na ordem dev, homologacao e producao.
## Contratos adicionais locais

O commit `6abb83e` ampliou e executou o smoke do ZIP em emulador com Mongo sintetico: validacao, texto acentuado, um preco decimal, datas UTC e isolamento por ID e listagem. Cont√™ineres e rede temporarios removidos. Permanecem pendentes a matriz de valores e culturas e os testes com banco e API Gateway no Lambda real.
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
Um ensaio AWS isolado alternou o alias de versao 1 para 2 e voltou para 1, confirmado por respostas 403 ‚Üí 401 ‚Üí 403 com JWT sintetico e configuracoes distintas. Recursos removidos e ausencia conferida. Nao valida reversao entre runtimes, Terraform, dados ou ambientes existentes.
A CI `86470c1` gerou e validou um SBOM CycloneDX da imagem experimental, armazenado por sete dias no [run 47187775717](https://github.com/vyracare/vyracare-api-proceedings/actions/runs/47187775717). Nao substitui o inventario do ZIP/runtime ou a revisao de licencas e procedencia.
Em teste AWS temporario, um alias alternou entre versao `dotnet10`, versao `provided.al2023` com .NET 11 e retorno a `dotnet10`; respostas 403 ‚Üí 401 ‚Üí 403 confirmaram a troca com tokens sinteticos. Recursos temporarios removidos e ausencia conferida. Rollback por Terraform, dados e operacao real seguem pendentes.
O smoke local `58efe85` passou para quatro valores decimais e isolamento sequencial. Invocacoes simultaneas causaram panic no proprio emulador Lambda; nao validam concorrencia. O [CI 47191308339](https://github.com/vyracare/vyracare-api-proceedings/actions/runs/47191308339) passou, sem executar esse smoke.
Teste `da8d024` de 20 criacoes simultaneas em Kestrel/Mongo sintetico passou localmente e foi integrado ao CI por `fdf3449`; o [run 47192263345](https://github.com/vyracare/vyracare-api-proceedings/actions/runs/47192263345) passou. Concorrencia Lambda e carga de producao permanecem pendentes.

## Autoriza√ß√£o concorrente no Lambda isolado ‚Äî 06/12/2026

O experimento `b5993c7` registra o ensaio de API Gateway e Lambda `provided.al2023` tempor√°rios, sem VPC e com ZIP e configura√ß√£o sint√©ticos. Ap√≥s uma chamada de health, 20 requisi√ß√µes simult√¢neas receberam os c√≥digos esperados para aus√™ncia de token (401), token inv√°lido (401), aus√™ncia de empresa (403) e payload inv√°lido (400). A m√©trica CloudWatch `ConcurrentExecutions` mostrou m√°ximo de 20 no per√≠odo de um minuto consultado. A fun√ß√£o, API, bucket, role e grupo de logs tempor√°rios foram removidos; consultas independentes confirmaram sua aus√™ncia.

O teste n√£o usa banco e n√£o comprova concorr√™ncia de grava√ß√µes, isolamento de dados no Lambda, carga prolongada ou capacidade de produ√ß√£o. A verifica√ß√£o b√°sica do ZIP sint√©tico foi adicionada ao script ap√≥s o ensaio e validada localmente com um pacote v√°lido e outro rejeitado; ela n√£o prova que todos os arquivos do ZIP estejam livres de dados sens√≠veis. Persistem os gates de seguran√ßa, runtime, reten√ß√£o, rollback e publica√ß√£o gradual.

## AtualizaÁ„o de seguranÁa da imagem ó 06/12/2026

As execuÁıes [47670464085](https://github.com/vyracare/vyracare-api-proceedings/actions/runs/47670464085) e [47670566653](https://github.com/vyracare/vyracare-api-proceedings/actions/runs/47670566653) foram bloqueadas pelo Trivy apÛs novos avisos de seguranÁa na revis„o Amazon Linux anterior. O commit `d788113` fixa a revis„o de pacotes `2023.12.20261204`, publicada pela [AWS](https://docs.aws.amazon.com/linux/al2023/release-notes/relnotes-2023.12.20261204.html), para nova verificaÁ„o sem desativar o bloqueio. A execuÁ„o [47687979379](https://github.com/vyracare/vyracare-api-proceedings/actions/runs/47687979379) avalia a alteraÁ„o; seu resultado deve ser conferido antes de qualquer promoÁ„o. O ensaio AWS anterior usou o pacote anterior e n„o valida a revis„o atualizada.

Resultado: o [run 47687979379](https://github.com/vyracare/vyracare-api-proceedings/actions/runs/47687979379) concluiu com sucesso a auditoria NuGet, testes, varredura Trivy HIGH/CRITICAL, smoke concorrente sintÈtico, verificaÁ„o positiva e negativa do ZIP e geraÁ„o do SBOM. A execuÁ„o n„o publica aplicaÁıes e n„o substitui ensaio da revis„o atualizada no Lambda AWS nem os gates de promoÁ„o entre ambientes.
