# Esteira do shell Native e verificação da retenção

## Publicação e reversão

O workflow **Publicar ou reverter o shell Native**, no repositório `vyracare-infra-pipes-angular`, recebe a operação, o ambiente e o SHA-256 esperado do índice ativo. Para publicar, os campos adicionais identificam a execução, o artefato e o SHA-256 do ZIP do Actions. Para reverter, o workflow recebe o SHA-256 do índice de recuperação. [Implementação](https://github.com/vyracare/vyracare-infra-pipes-angular/pull/31), [ajuste no workflow](https://github.com/vyracare/vyracare-infra-pipes-angular/pull/32).

A publicação verifica a origem padrão e a rota de arquivos versionados no CloudFront, o conteúdo de cada arquivo e os cabeçalhos da CDN. O índice anterior é preservado pelo SHA-256. Arquivos imutáveis exigem `If-None-Match`, e a troca do índice só ocorre com o ETag vigente, via `If-Match`. Antes de concluir, o workflow confirma o índice em `/index.html`, `/login` e `/dashboard`. [Escritas condicionais no S3](https://docs.aws.amazon.com/AmazonS3/latest/userguide/conditional-writes.html).

As três roles OIDC limitam a escrita ao índice e aos prefixos de release e recuperação do ambiente. Cada role exige `main`, o environment correspondente e o workflow reutilizável fixado por SHA. O Terraform criou seis recursos de IAM e depois atualizou somente os três SHA das relações de confiança, após corrigir a referência à saída de um passo do GitHub Actions. O Access Analyzer verificou as seis políticas sem erros ou alertas de segurança. [CI com 11 testes](https://github.com/vyracare/vyracare-infra-pipes-angular/actions/runs/50289031803).

## Execução nos ambientes

| Ambiente | Verificação do índice e dos 39 arquivos pela CDN | Operação adicional |
| --- | --- | --- |
| Dev | [50290098396](https://github.com/vyracare/vyracare-infra-pipes-angular/actions/runs/50290098396) | [Rollback para Webpack](https://github.com/vyracare/vyracare-infra-pipes-angular/actions/runs/50290288025) e [reativação Native](https://github.com/vyracare/vyracare-infra-pipes-angular/actions/runs/50290460469) |
| HML | [50290097833](https://github.com/vyracare/vyracare-infra-pipes-angular/actions/runs/50290097833) | [Republicação idempotente](https://github.com/vyracare/vyracare-infra-pipes-angular/actions/runs/50290747430) |
| Produção | [50290097937](https://github.com/vyracare/vyracare-infra-pipes-angular/actions/runs/50290097937) | [Republicação idempotente](https://github.com/vyracare/vyracare-infra-pipes-angular/actions/runs/50291044948) |

Em Dev, uma consulta independente ao CloudFront confirmou o HTML Webpack durante o rollback e o HTML Native após a republicação. O Chromium abriu novamente as cinco rotas autenticadas de Dev usando os remotos e as APIs reais. As republicações em HML e produção fizeram a conferência de objetos existentes e a invalidação com o mesmo SHA do índice ativo. Os ensaios anteriores de mudança efetiva em HML e produção foram executados diretamente com a mesma estratégia de ETag e recuperação registrada nos respectivos documentos.

## Ensaio da política CSP

Foi exercitada em Chromium uma política candidata aplicada localmente aos documentos carregados dos três CloudFronts. Os arquivos e as APIs permaneceram reais. Em Dev, a primeira política em modo de relatório apontou um script inline. O HTML continha as opções do es-module-shims e o script do Angular que ativa as folhas de estilo. O segundo ensaio autorizou apenas os hashes dos scripts inline de cada índice. Foram permitidos os domínios dos remotos, os gateways e as origens de fontes usados naquele ambiente.

Com a política efetivamente aplicada pelo Chromium, Dashboard, Pacientes, Funcionários, Procedimentos e Financeiro passaram em Dev, HML e produção, com APIs autenticadas e sem eventos de violação observados. Em produção, o acesso anônimo ao Financeiro também foi redirecionado ao login. A evidência cobre o HTML Native atualmente publicado. O cabeçalho foi aplicado depois nos três CloudFronts. A esteira verifica a compatibilidade dos índices com os hashes permitidos, e Dev passou pelo rollback Webpack com a política ativa. [Implantação e testes](native-edge-csp-2026-12-18.md).

## Retenção

A consulta de lifecycle aos 15 buckets privados dos microfrontends e aos dois buckets do shell retornou `NoSuchLifecycleConfiguration`. Assim, os objetos versionados e os índices de recuperação atualmente não expiram por lifecycle. As roles de publicação do shell não excluem objetos, e a limpeza do CD Webpack só considera diretórios de build com timestamp. A política operacional de retenção e a validação de sessões mais antigas continuam no checklist. [Proteção dos prefixos](https://github.com/vyracare/vyracare-infra-pipes-angular/pull/29), [checklist](checklist-fechamento-migracao.md).

