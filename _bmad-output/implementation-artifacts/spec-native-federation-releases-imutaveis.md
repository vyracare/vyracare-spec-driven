---
title: Planejar releases imutáveis e reversão do dashboard federado
type: infrastructure
created: 2026-12-03
status: in-review
route: dispatch
---

## Intenção

Manter recursos de releases anteriores acessíveis a clientes que ainda os utilizem, preparando uma reversão verificável antes de habilitar a migração.

## Evidências e pendências

- [x] Planejar chaves com ambiente, commit e hash do artefato após validar integridade.
- [x] Simular troca e retorno do ponteiro, inclusive acesso ao módulo relativo antigo, em servidor HTTP local.
- [x] Testar comportamento de origem, tratamento de erros, cache e URLs em CloudFront isolado.
- [ ] Definir e validar publicação imutável, ponteiro, retenção e rollback real para clientes web e móveis.
- [ ] Validar em dev, hml e prod, nessa ordem, antes de ativar a entrega.

Veja [estratégia e limites](../../03-delivery/native-federation-estrategia-entrega.md). O protótipo não publica nem altera recursos de nuvem.

A [execução experimental no GitHub Actions](https://github.com/vyracare/vyracare-app-dashboard-mfe/actions/runs/47128518686) concluiu com sucesso o build e os testes.

O teste AWS isolado verificou dois pacotes, headers, hashes, resposta de arquivo ausente e troca/reversão do ponteiro sintético; detalhes e limites estão na estratégia de entrega.

## Ciclo local nas três configurações — 06/12/2026

A infraestrutura experimental `37c47de` adiciona um ensaio inteiramente em memória, sem chamadas de rede ou AWS. Com dois artefatos de CI do financeiro por ambiente, o teste simulou o upload de 63 arquivos por release e verificou, para dev, hml e production: recusa de promoção com upload incompleto, rejeição de conteúdo corrompido, promoção condicional, rejeição de ETag antigo, rollback e manutenção da entrada anterior. Os artefatos usados vieram dos runs `47652309065`, `47652309071`, `47652309079`, `47663294436`, `47663294373` e `47663294375`.

O ensaio usa implementações simuladas de S3, CDN e ponteiro. Não comprova concorrência real, cache do CloudFront, autorização, imutabilidade efetiva, clientes em execução ou publicação nos ambientes. Os pilotos continuam restritos a buckets temporários e não estão ligados ao CD oficial.

## Cache em CloudFront isolado — 06/12/2026

A infraestrutura experimental `ca39dec` registra um ensaio em bucket e distribuição temporários: a rota padrão do ponteiro usou `Managed-CachingDisabled`, enquanto `/releases/*` usou `Managed-CachingOptimized`. Um objeto sintético versionado com `Cache-Control: public, max-age=600` produziu um acerto de cache do CloudFront. Um ponteiro sintético com cache desativado foi atualizado por ETag e retornou o novo conteúdo sem invalidação. O plano Terraform foi revisado antes da criação e continha seis criações, sem mudanças em recursos existentes.

A política otimizada consultada tem TTL mínimo de um segundo. O ensaio não usou os artefatos reais, que atualmente recebem `no-cache`; não comprova o cache desses artefatos, todos os pontos de presença, autenticação, retenção, rollback operacional ou app instalado. A configuração não é uma decisão de produção nem está conectada ao CD. Após conferir e apagar somente os dois objetos sintéticos, o Terraform removeu os seis recursos temporários; estado vazio e consultas independentes confirmaram a ausência da distribuição, bucket, controle de origem e política de resposta.

## Cache com pacote real de CI — 06/12/2026

Em bucket e distribuição CloudFront isolados, o pacote dual dev do dashboard do [CI 47149159798](https://github.com/vyracare/vyracare-app-dashboard-mfe/actions/runs/47149159798), commit `a5c842107308a868d6bc3a30a65f5cb4b69353c1`, teve seus 65 arquivos e hashes verificados e publicados no prefixo versionado com `Cache-Control: no-cache`. O plano revisado continha seis criações e nenhuma alteração em recursos existentes. O comportamento `/releases/*` usou `Managed-CachingOptimized` (TTL mínimo de um segundo); o padrão do ponteiro usou `Managed-CachingDisabled`.

Seis leituras sucessivas da entrada nativa retornaram o hash esperado e o cabeçalho `no-cache`; as respostas observadas foram duas `Miss`, uma `RefreshHit` e três `Hit`, com `Age: 0` nas duas últimas. O resultado é uma observação pontual nesse ponto de presença, não uma prova de que todo conteúdo permaneça em cache ou de que uma atualização/rollback esteja correta. Ele evidencia que não se pode assumir ausência de cache apenas pelo cabeçalho quando a política tem TTL mínimo positivo. Não valida autenticação, app instalado, nem as distribuições reais. Antes da promoção, definir e testar política de cache compatível, sessões abertas e rollback nos ambientes.

Os 65 objetos foram comparados à lista do pacote e removidos do bucket temporário. O plano revisado de remoção continha apenas os seis recursos do piloto; após sua execução, estado Terraform vazio e consultas independentes confirmaram ausência da distribuição, bucket, controle de origem e política de cabeçalhos.

## Verificação offline de política de cache — 06/12/2026

A infraestrutura experimental `0c5e8bd` adiciona um verificador que recebe configuração CloudFront e plano de release previamente verificado. Para cada arquivo e o ponteiro do ambiente, ele resolve o primeiro comportamento correspondente e exige a origem esperada e a política gerenciada `CachingDisabled`. Ela é uma opção conservadora para o plano atual `no-cache`; políticas customizadas são recusadas para revisão. A AWS documenta o [TTL zero da política](https://docs.aws.amazon.com/AmazonCloudFront/latest/DeveloperGuide/using-managed-cache-policies.html) e a [ordem de correspondência](https://docs.aws.amazon.com/cloudfront/latest/APIReference/API_CacheBehavior.html). Cinquenta e oito testes locais passaram; actionlint passou com exclusão dos avisos já conhecidos relativos a `job.workflow_repository` e `job.workflow_sha`.

O dashboard experimental `859464d` aponta ao workflow por SHA para executar os testes no [CI 47696392811](https://github.com/vyracare/vyracare-app-dashboard-mfe/actions/runs/47696392811). Este verificador não consulta AWS por conta própria, não examina funções de borda, CORS, cache de erro ou comportamento efetivo, e não está conectado ao CD ou às distribuições reais. Executar testes unitários não autoriza promoção. Devem ser validados a configuração real, os controles de acesso e o comportamento completo antes de habilitar qualquer gate de deploy.

A [execução 47696392811](https://github.com/vyracare/vyracare-app-dashboard-mfe/actions/runs/47696392811) passou, incluindo 58 testes das ferramentas. Os jobs opcionais de papéis IAM foram ignorados porque o ensaio não configurou os recursos temporários; não houve implantação.

## Diagnóstico das origens atuais e validação — 06/12/2026

Consulta somente leitura das distribuições do dashboard em dev, hml e production mostrou que cada origem padrão usa um `OriginPath` não vazio apontando para a release atual, sem comportamentos ordenados. Assim, as URLs propostas `releases/<ambiente>/...` e `pointers/<ambiente>/...` seriam resolvidas sob esse diretório, em vez da raiz pretendida. Os três comportamentos usam configuração legada com `MinTTL`, `DefaultTTL` e `MaxTTL` iguais a zero: não se deve interpretar o bloqueio como TTL positivo. Os caminhos de origem ativos não foram modificados.

O verificador experimental `d1b564b` recusa origem ausente, duplicada ou com caminho diferente da raiz, além de exigir a política gerenciada conservadora. Aplicado localmente aos três planos de CI previamente verificados e às configurações atuais obtidas da AWS, rejeitou os três pelo `OriginPath`. Isso confirma incompatibilidade com o desenho da raiz, não valida conectividade, políticas do bucket ou a viabilidade da configuração final. Uma origem e comportamentos adequados para releases e ponteiros precisam ser projetados e testados preservando o fluxo atual e rollback antes de qualquer atualização. Cinquenta e nove testes locais passaram; o dashboard experimental `9e55254` executa a alteração no [CI 47700934953](https://github.com/vyracare/vyracare-app-dashboard-mfe/actions/runs/47700934953), a conferir. Nenhuma distribuição foi alterada.

A [execução 47700934953](https://github.com/vyracare/vyracare-app-dashboard-mfe/actions/runs/47700934953) passou, incluindo o teste de origem única na raiz. Os jobs IAM opcionais foram ignorados e a execução não implantou alterações.

## Entrega nativa isolada por ambiente — 07/12/2026

A proposta experimental `621af4e` cria bucket privado versionado e distribuição CloudFront próprios por ambiente, preservando a distribuição e o CD existentes. OAC assina as solicitações e a política do bucket concede à distribuição leitura apenas dos prefixos de release e ponteiro daquele ambiente. A distribuição não reescreve 403/404 para HTML e usa `CachingDisabled`. O commit `e8c4693` acrescentou o hash Linux do provedor após a [primeira execução 47805627449](https://github.com/vyracare/vyracare-infra-pipes-angular/actions/runs/47805627449) ter falhado por lock incompleto; o [CI 47805902920](https://github.com/vyracare/vyracare-infra-pipes-angular/actions/runs/47805902920) passou. Quatro testes Terraform usam provedor simulado e não implantam recursos.

O plano AWS do teste sintético continha sete criações e nenhuma modificação de recursos existentes. No bucket temporário de dev, a distribuição serviu release e ponteiro de dev com HTTP 200, retornou 403 para um arquivo existente sob prefixo hml e também para um arquivo inexistente; CORS para a release e verificador de origem/cache passaram. Foram removidas as três versões sintéticas, confirmando bucket sem versões ou delete markers. O plano de remoção revisado continha somente os sete recursos de teste; a execução concluiu e o estado Terraform vazio e consultas independentes confirmaram a ausência da distribuição, bucket, controle de origem e política de cabeçalhos. O ensaio não prova controle das políticas IAM adicionais, isolamento de tenants, segurança completa, sessão autenticada, CD, retenção, rollback operacional ou acesso no aplicativo instalado. Nenhum ambiente da aplicação foi modificado.

## Publicação e reversão na infraestrutura isolada — 07/12/2026

O commit experimental `8dc15ee` permite aos scripts de upload e promoção usar buckets descartáveis com nome explícito de ambiente e sufixo de piloto, recusando combinações entre ambientes. O dashboard `27786aa` validou a alteração no [CI 47814034666](https://github.com/vyracare/vyracare-app-dashboard-mfe/actions/runs/47814034666); 61 testes passaram localmente. Esses scripts continuam restritos a buckets de piloto e não estão conectados ao CD dos ambientes.

Em infraestrutura temporária separada com bucket versionado e CloudFront, foram publicados dois pacotes dev reais de CI, de commits `a5c8421` e `27786aa`, com 65 arquivos cada. A promoção verificou os arquivos via CloudFront antes de alterar o ponteiro e testou primeira → segunda → primeira versão. Uma tentativa com ETag antigo foi rejeitada e o ponteiro foi conferido após cada troca. O plano de criação revisado continha sete recursos novos sem mudanças existentes. Foram conferidos e removidos exatamente os 131 objetos esperados e suas 133 versões; o plano de remoção revisado continha apenas sete recursos do piloto. Após a execução, estado Terraform vazio e consultas independentes confirmaram a ausência do bucket, distribuição, controle de origem e política de cabeçalhos.

O teste cobre um cenário sintético em dev, não sessão autenticada, app instalado, papéis de entrega reais, CD, retenção ou rollback operacional dos ambientes. Os scripts não protegem por si só contra outras permissões IAM e políticas de bucket. Antes da promoção real, integrar e revisar autenticação OIDC e permissões, controle do ponteiro, observabilidade, retenção e validações de dev → hml → produção.

## Papéis OIDC com bucket isolado por ambiente — 07/12/2026

A infraestrutura experimental `8267a84` adapta o desenho IAM e os workflows de ensaio ao nome de bucket temporário específico de dev, preservando a separação dos papéis de upload e promoção. Sessenta e dois testes locais passaram. O simulador IAM avaliou dez casos em cada ambiente: operações condicionais permitidas dentro do escopo e recusas de gravação sem condição, exclusão e acesso cruzado. Isso avalia políticas sintéticas isoladas, não o conjunto de permissões das contas e ambientes reais.

No [CI experimental 47818043754](https://github.com/vyracare/vyracare-app-dashboard-mfe/actions/runs/47818043754), chamado pelo dashboard `05783d8`, dois papéis temporários foram assumidos por OIDC com confiança limitada ao ambiente GitHub de teste, branch experimental e SHA exato de cada workflow. O uploader gravou e leu uma release sintética e recebeu AccessDenied nas operações indevidas; o promoter criou e atualizou o ponteiro condicionalmente, teve ETag antigo recusado e recebeu AccessDenied ao gravar release ou ponteiro de outro ambiente. O bucket era versionado e possuía guardrails temporários. A execução passou; seus avisos sobre actions Node 20 permanecem para atualização.

Após comparar os três objetos versionados esperados, foram removidas as variáveis GitHub, políticas e papéis temporários, política do bucket, versões e bucket. Consultas independentes confirmaram ausência do bucket, papéis e variáveis. O ambiente GitHub de teste existente permanece restrito à branch experimental. O ensaio não comprova políticas combinadas reais, IAM Access Analyzer, retenção, CD integrado, autenticação da aplicação, app instalado ou rollback operacional. Nenhum ambiente da aplicação foi alterado.

## Build, upload e promoção integrados via OIDC — 07/12/2026

A infraestrutura experimental `d8bd27d` acrescenta workflows reutilizáveis de piloto para upload e criação inicial do ponteiro, com papéis OIDC separados. Antes de escrever, o preflight verifica a distribuição implantada, a associação à raiz do bucket descartável dev, OAC, ausência de funções de borda e respostas de erro customizadas, política de cache e proveniência/hashes do pacote relativos ao commit do CI. O fluxo aceita somente nomes de bucket e papéis temporários de piloto, e ainda não atualiza nem reverte ponteiros existentes. Sessenta e cinco testes locais passaram.

O [CI experimental 47824881943](https://github.com/vyracare/vyracare-app-dashboard-mfe/actions/runs/47824881943), commit `299b0b1`, gerou o pacote dual, assumiu o papel temporário de upload por OIDC e criou 65 arquivos em bucket versionado descartável. O papel separado de promoção conferiu os arquivos servidos pelo CloudFront antes de criar o ponteiro condicionalmente. Uma leitura independente confirmou o ponteiro para o commit do CI e a entrada nativa com HTTP 200. O plano revisado tinha sete criações sem alterações de recursos existentes. As quatro variáveis GitHub, papéis e 66 versões de objetos esperadas foram removidos. Após revisão do plano de exclusão dos sete recursos do piloto, a remoção concluiu; estado Terraform vazio e consultas independentes confirmaram ausência da distribuição, bucket, controle de origem e política de cabeçalhos.

Esse resultado comprova somente o fluxo inicial em dev sintético, não atualização/rollback integrado ao CI, sessão autenticada, app instalado, IAM combinado dos ambientes, retenção, integração ao CD real ou promoção entre ambientes. A política do bucket de teste e os papéis foram isolados; permissões adicionais e controles dos ambientes reais exigem revisão. Nenhum ambiente da aplicação foi alterado.

## Promoção condicional e rollback via CI — 07/12/2026

A infraestrutura experimental `bbaa714` permite que o workflow de promoção use um ETag esperado ou crie o ponteiro, valide a distribuição e a integridade do pacote, e recupere um artefato anterior do mesmo repositório para o ensaio de rollback. Após escrever, o workflow lê o objeto e compara revisão e entrada retornadas para obter o ETag da escrita observada; se houver alteração concorrente a etapa falha. A validação local passou em 17 testes pertinentes e actionlint, com exclusão dos avisos conhecidos para os campos `job.workflow_repository` e `job.workflow_sha`.

Em bucket e distribuição temporários de dev, a versão anterior do [CI 47824881943](https://github.com/vyracare/vyracare-app-dashboard-mfe/actions/runs/47824881943) foi preparada como ponto de partida. O [CI 47974030631](https://github.com/vyracare/vyracare-app-dashboard-mfe/actions/runs/47974030631), commit `4598c99`, construiu e publicou a nova versão por OIDC, atualizou o ponteiro usando o ETag anterior e executou rollback para o artefato anterior usando o ETag retornado pela promoção. Consulta independente confirmou que o ponteiro final indicava a entrada anterior, com HTTP 200. O plano revisado de criação incluía apenas sete recursos temporários. As sete variáveis GitHub, os dois papéis e 133 versões de objetos esperadas foram removidos. Após revisão e execução do plano de remoção dos sete recursos do piloto, estado Terraform vazio e consultas independentes confirmaram ausência da distribuição, bucket, controle de origem e política de cabeçalhos.

O fluxo é exclusivo para recursos de piloto dev. O ensaio não prova operação, revisão de permissões combinadas, retenção ou rollback dos ambientes reais, nem sessão autenticada ou aplicativo instalado. Não houve alteração em dev, homologação ou produção.

## Escritas condicionais no bucket isolado — 08/12/2026

A infraestrutura experimental `7338cfa` inclui recusa explícita de gravações sem `If-None-Match` no prefixo de releases e sem `If-None-Match` ou `If-Match` no ponteiro, com a condição de criação de objeto para compatibilidade com multipart. O [CI 47975608486](https://github.com/vyracare/vyracare-infra-pipes-angular/actions/runs/47975608486) e quatro testes Terraform com provedor simulado passaram. A [AWS documenta as condições e a restrição sobre operações de cópia](https://docs.aws.amazon.com/AmazonS3/latest/userguide/conditional-writes-enforce.html).

Um plano AWS revisado criou somente sete recursos descartáveis. No bucket sintético, gravações incondicionais de release e ponteiro foram recusadas, criações condicionais e atualização com ETag correto foram aceitas, e uma gravação duplicada e um ETag antigo foram rejeitados. As três versões sintéticas esperadas foram conferidas e removidas. Após revisão e execução do plano de remoção dos sete recursos, o estado Terraform vazio e consultas independentes confirmaram a ausência do bucket, distribuição, controle de origem e política de cabeçalhos.

A política não impede deleção ou delete markers e não garante imutabilidade contra atores que tenham essas permissões. Não substitui revisão das políticas IAM combinadas, retenção, custos, integração ao CD ou testes nos ambientes reais. Nenhum ambiente da aplicação foi alterado.

## Proteção contra exclusão e manutenção isolada — 08/12/2026

A proposta experimental `bf1b4bf` recusa `DeleteObject` e `DeleteObjectVersion` nos prefixos de release e ponteiro, exceto para um papel de manutenção explicitamente informado para o mesmo ambiente. Essa exceção não concede permissões ao papel. Os cinco testes Terraform com provedor simulado passaram no [CI 48053684088](https://github.com/vyracare/vyracare-infra-pipes-angular/actions/runs/48053684088). A [AWS esclarece que `aws:PrincipalArn` contém o ARN do papel assumido](https://docs.aws.amazon.com/IAM/latest/UserGuide/reference_policies_condition-keys.html) e que [políticas de bucket não impedem exclusões por S3 Lifecycle](https://docs.aws.amazon.com/AmazonS3/latest/userguide/bucket-policies.html).

A identidade AWS local não tinha permissão `sts:AssumeRole` para o papel temporário. O ensaio usou então o workflow OIDC de manutenção `69d24da`, limitado ao bucket e papel descartáveis e às duas versões sintéticas especificadas. Após plano revisado com sete criações, a identidade local recebeu AccessDenied ao tentar criar delete markers e excluir versões em ambos os objetos; no [CI 48054790678](https://github.com/vyracare/vyracare-app-dashboard-mfe/actions/runs/48054790678), o job OIDC de manutenção removeu as duas versões e o bucket ficou vazio. A execução completa do CI passou. Após a remoção das variáveis temporárias, foi revisado e executado o plano de exclusão dos sete recursos do piloto; o papel foi removido em seguida. Estado Terraform vazio e consultas independentes confirmaram ausência da distribuição, bucket, controle de origem, política de cabeçalhos, papel e variáveis.

A regra não impede alteração da política de bucket nem exclusão por Lifecycle e não substitui revisão de acesso administrativo, retenção, custos, recuperação do papel ou permissões combinadas. O teste usa dados sintéticos; não valida o CD ou os ambientes reais.

## Conta do papel e auditoria de retenção — 08/12/2026

O experimento de infraestrutura `7628fe8` verifica que o ARN do papel de manutenção pertence à conta AWS corrente e mantém a restrição ao ambiente. A verificação não confirma que o papel existe ou tem confiança e permissões adequadas. Foi acrescentada uma auditoria offline conservadora da configuração de S3 Lifecycle: regras ativas com expiração, transição ou ação desconhecida são rejeitadas independentemente do prefixo; regras desativadas são ignoradas e devem ser reavaliadas se ativadas. É aceita a limpeza de uploads multipart incompletos.

A observação de ausência de lifecycle só é válida após resposta `NoSuchLifecycleConfiguration` da AWS; erros de acesso ou de consulta não provam ausência. A auditoria ainda não consulta a AWS nem integra o fluxo de entrega, portanto não impede alterações posteriores nem comprova a retenção efetiva. Permanecem necessárias a integração e validação da retenção e recuperação, a revisão das permissões e a implantação progressiva dev → homologação → produção.

Os seis testes Terraform com provedor simulado e cinco testes da auditoria passaram localmente e no [CI 48060267060](https://github.com/vyracare/vyracare-infra-pipes-angular/actions/runs/48060267060). O CI emitiu aviso de compatibilidade da action `setup-terraform`, executada pelo runner em Node 24. Nenhum ambiente da aplicação foi alterado nesta etapa.

## Consulta de retenção antes da entrega experimental — 08/12/2026

No experimento `74a502a`, o preflight utilizado pelos workflows de upload e promoção do piloto dev consulta o lifecycle do bucket isolado antes de prosseguir. Resposta `NoSuchLifecycleConfiguration` é aceita; falhas de consulta ou acesso, respostas inválidas e regras ativas de expiração, transição ou ação desconhecida bloqueiam a entrega. Os papéis do piloto precisam de `s3:GetLifecycleConfiguration` no bucket específico; essa permissão ainda deve ser provisionada e validada para os papéis OIDC em um ensaio completo.

Um bucket sintético temporário foi criado na AWS: a ausência de lifecycle e uma regra de limpeza multipart foram aceitas, e uma regra de expiração foi recusada. A consulta foi executada com a identidade local, sem dados da aplicação. O bucket foi verificado vazio e removido. Dez testes Node passaram localmente; os testes Node e Terraform também passaram no [CI 48061387588](https://github.com/vyracare/vyracare-infra-pipes-angular/actions/runs/48061387588).

A verificação acontece antes da operação e não impede mudanças posteriores no lifecycle. O ensaio não comprova permissões OIDC, entrega completa, retenção contínua ou funcionamento nos ambientes reais; nenhuma publicação em dev, homologação ou produção ocorreu nesta etapa.

## Ensaio OIDC da leitura de lifecycle — 08/12/2026

O desenho experimental `a27417e` acrescenta `s3:GetLifecycleConfiguration` restrito ao bucket do piloto aos dois papéis propostos e testa que não recebem permissão de alteração do lifecycle. O workflow de ensaio `1a1fac1` usa um papel temporário distinto, com confiança OIDC restrita ao repositório e à branch experimental e somente leitura do lifecycle do bucket sintético. O [CI 48067022429](https://github.com/vyracare/vyracare-infra-pipes-angular/actions/runs/48067022429) passou.

O primeiro ensaio identificou uma diferença do AWS CLI instalado no GitHub: sua mensagem de ausência contém o prefixo `aws: [ERROR]:`. O commit `73da408` aceita esse formato e o anterior, mantendo a recusa de erros de acesso e respostas inválidas. Na [primeira tentativa do ensaio 48067476682](https://github.com/vyracare/vyracare-infra-pipes-angular/actions/runs/48067476682/attempts/1), o papel OIDC consultou com sucesso a ausência de lifecycle. Na segunda tentativa, uma regra sintética de expiração foi corretamente recusada e o job falhou como esperado. Os 15 testes Node passaram localmente e o [CI 48067477025](https://github.com/vyracare/vyracare-infra-pipes-angular/actions/runs/48067477025) passou.

O bucket sintético foi conferido vazio e removido junto do papel, da política e das variáveis temporárias; consultas independentes confirmaram sua ausência. Este ensaio comprova a consulta pelo papel temporário, não os papéis finais de upload e promoção ou a entrega completa. Continuam pendentes a validação integrada desses papéis, a revisão operacional e a promoção por dev, homologação e produção. Nenhum ambiente da aplicação foi alterado.

## Upload e promoção OIDC com verificação de retenção — 08/12/2026

O piloto do dashboard `59ce907` passou a chamar os workflows experimentais de upload e promoção na revisão `73da408` da infraestrutura. Um plano Terraform isolado criou sete recursos descartáveis; dois papéis OIDC temporários foram vinculados ao repositório, branch, ambiente GitHub e workflow exatos. Cada papel recebeu leitura de lifecycle somente no bucket do piloto; upload de releases e gravação condicional do ponteiro permaneceram separados.

No [CI 48075505329](https://github.com/vyracare/vyracare-app-dashboard-mfe/actions/runs/48075505329), o pacote dual foi compilado e testado, o uploader consultou o lifecycle e enviou a release, e o promotor também consultou o lifecycle, verificou os arquivos pela CDN e criou o ponteiro. O rollback não foi executado neste ensaio. Os dados e a distribuição são de teste; isso não comprova o funcionamento autenticado da aplicação nem autoriza considerar os ambientes reais migrados.

Após verificar que as 66 versões pertenciam ao pacote e ao ponteiro sintéticos, a política do bucket temporário foi retirada para limpeza e as versões removidas. Os papéis e variáveis temporários foram removidos. A limpeza não representa o procedimento operacional de retenção de um ambiente real.

O plano de remoção foi revisado e executado após a limpeza do bucket. O estado Terraform ficou vazio, e consultas independentes confirmaram a ausência do bucket, da distribuição, do controle de origem e da política de cabeçalhos temporários. Nenhum ambiente dev, homologação ou produção foi alterado.

## Rollback integrado com OIDC e retenção — 08/12/2026

Em um novo bucket e distribuição descartáveis, a segunda tentativa do [CI 48075505329](https://github.com/vyracare/vyracare-app-dashboard-mfe/actions/runs/48075505329/attempts/2) publicou a release anterior `59ce907` e criou o ponteiro. Em seguida, o commit experimental vazio `1a6942d` iniciou o [CI 48085730206](https://github.com/vyracare/vyracare-app-dashboard-mfe/actions/runs/48085730206), que gerou uma segunda release, atualizou o ponteiro usando o ETag observado e executou o rollback com o ETag produzido na promoção. Os jobs de build, testes, upload, promoção e rollback passaram, usando papéis OIDC distintos e o preflight de lifecycle.

Uma leitura independente confirmou que o ponteiro voltou à release anterior; as duas releases permaneciam no bucket. O inventário apresentou 65 versões de cada release e três do ponteiro, sem chaves inesperadas ou marcadores. Após a conferência, as 133 versões sintéticas foram removidas, assim como os papéis e variáveis temporários. A política do bucket foi retirada para permitir essa limpeza isolada; isso não define o procedimento de retenção em ambientes reais.

O ensaio valida o ciclo de entrega e rollback da infraestrutura experimental, sem testar uma sessão autenticada real nem publicar alterações em dev, homologação ou produção. Continuam pendentes a integração operacional e a implantação progressiva nesses ambientes.

O plano de remoção dos seis recursos restantes foi revisado e executado. O estado Terraform ficou vazio; consultas independentes confirmaram a ausência do bucket, distribuição, controle de origem, política de cabeçalhos, papéis e variáveis temporários.
