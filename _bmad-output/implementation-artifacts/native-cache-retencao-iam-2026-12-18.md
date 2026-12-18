# Cache, retenção e acesso da entrega Native Federation

## Cache dos remotos

O CloudFront usa um comportamento próprio para `/releases/<ambiente>/*` nas cinco distribuições Native de cada ambiente. O TTL mínimo na CDN é de uma hora. O navegador recebe `Cache-Control: public, max-age=86400, immutable` nos caminhos versionados validados. O ponteiro `/pointers/<ambiente>/current.json` continua com `no-cache`. A origem privada e a política CORS existente são preservadas. A configuração aproveita o TTL mínimo do CloudFront para arquivos que chegaram ao S3 com `no-cache`. [Implementação](https://github.com/vyracare/vyracare-infra-pipes-angular/pull/34), [TTL e cabeçalhos no CloudFront](https://docs.aws.amazon.com/AmazonCloudFront/latest/DeveloperGuide/Expiration.html#expiration-individual-objects).

Antes da implantação, as amostras nos 15 remotos retornavam `no-cache` no manifesto e nos JavaScripts versionados. Depois, as consultas dos 15 remotos confirmaram o ponteiro revalidado, o manifesto versionado, cache hit em leituras repetidas de JavaScript e os mesmos bytes SHA-256 nas consultas repetidas. O navegador abriu Dashboard, Pacientes, Funcionários, Procedimentos e Financeiro com sessão real e respostas HTTP 200 nos três ambientes após a aplicação em Dev → homologação → produção.

No Dashboard de Dev, a operação de reversão removeu o comportamento versionado. Após propagação, a CDN voltou a servir `no-cache` e o comportamento foi reativado. A operação de alteração usa o ETag da distribuição. A recusa por taxa da atualização do Dashboard de produção foi recuperada com uma tentativa isolada, após conferir a distribuição. Clientes podem conservar os arquivos já baixados até o TTL de navegador. Use novos caminhos versionados para conteúdo modificado.

## Retenção

Os 15 buckets privados dos remotos têm versionamento e bloqueio público ativos. O acesso de leitura do CloudFront está associado à distribuição do próprio ambiente. As políticas exigem escrita condicional nos arquivos e ponteiros e reservam exclusão às identidades de manutenção. A consulta de lifecycle confirmou ausência de regras ativas nos buckets dos remotos. A [consulta anterior](native-esteira-shell-e-retencao-2026-12-18.md#retenção) documenta também os dois buckets do shell.

Preserve os caminhos imutáveis e as cópias de rollback enquanto os releases forem usados por ponteiros ativos, índices de recuperação ou clientes suportados. A política operacional atual conserva os objetos versionados sem expiração automática. Restaure o ponteiro ou índice com o ETag vigente em uma reversão. [Reversão dos remotos](native-dev-dashboard-rollback-aws-2026-12-17.md), [reversão do shell](native-esteira-shell-e-retencao-2026-12-18.md#publicação-e-reversão).

No Chromium de Dev, uma aba autenticada recebeu o valor histórico do ponteiro do Dashboard e carregou os arquivos retidos do CloudFront. Outra aba carregou o ponteiro público atual. A primeira navegou para Pacientes e voltou ao Dashboard sem misturar arquivos das duas versões. Os dois conjuntos continuaram disponíveis e o ponteiro público manteve a revisão ativa. O ensaio substituiu apenas a resposta do ponteiro na primeira aba e usou as APIs reais nas duas.

## Acesso da esteira

O simulador do IAM conferiu 33 roles implantadas, 11 por ambiente. Foram 264 decisões por ambiente e 792 no total. Foram verificadas leitura e escrita no escopo correto, ausência de escrita sem precondição, criação com `If-None-Match`, promoção com `If-Match`, bloqueio de exclusão, acesso a outros ambientes e invalidação da distribuição. As relações de confiança fixam audiência STS, repositório, environment, branch e SHA do workflow. A verificação das políticas dos buckets complementa a simulação das permissões de identidade.

Os uploads e promoções autenticados já passaram no GitHub Actions. Os environments consultados têm regras de branch. A revisão independente de promoção permanece no checklist. A identidade local recebeu `AccessDenied` em `cloudtrail:DescribeTrails`, `cloudtrail:ListEventDataStores` e `cloudtrail:LookupEvents`. O estado da trilha e a auditoria de eventos da AWS continuam sem comprovação por essa identidade. [Entregas reais](native-promocao-producao-2026-12-18.md).

