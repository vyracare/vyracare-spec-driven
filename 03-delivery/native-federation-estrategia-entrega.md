# Estratégia de entrega: transição para Native Federation

Estado: desenho e testes locais em 03/12/2026. **Não autoriza implantação do protótipo atual**: o empacotamento duplo, URLs, testes integrados e rollback ainda precisam ser implementados e verificados.

## Por que a publicação precisa mudar

O CD Angular atual compila um projeto e troca o caminho de origem do CloudFront para o diretório publicado. Um dashboard que publique somente `remoteEntry.json` pode remover a entrada `remoteEntry.js` ainda necessária ao shell Webpack. O Native Federation também usa o builder interno `esbuild` e coloca os artefatos do browser em `dist/<projeto>/browser`; a esteira anterior consultava apenas `architect.build.options.outputPath`. Publicar a pasta pai ou um diretório vazio não é equivalente.

Na branch experimental `experiment/native-federation-output` do repositório de infraestrutura, um resolvedor identifica a saída Webpack, Application Builder e o target interno do Native Federation; recusa caminhos fora do workspace, configurações ausentes e referências cíclicas. CI e CD foram adaptados em cópia isolada para verificar o diretório e o `index.html`. A alteração não foi mesclada nem executada na infraestrutura real; testes GitHub Actions com workflow reutilizável e revisão permanecem necessários. O checkout da fonte do workflow usa `job.workflow_repository` e `job.workflow_sha` para manter o script na mesma revisão do workflow; o `actionlint` local 1.7.12 não reconhece esses atributos recentes, embora estejam na [documentação do GitHub](https://docs.github.com/en/actions/reference/workflows-and-actions/contexts#job-context).

## Corte proposto para dashboard

1. Gerar **do mesmo commit** dois builds do dashboard com configurações independentes do ambiente: Webpack legado e Native Federation. Não sobrepor suas saídas durante o build.
2. Montar um único diretório de publicação imutável que contenha o artefato legado na raiz (`remoteEntry.js` e seus chunks) e o nativo em um subdiretório próprio (`native/remoteEntry.json` e todas as suas dependências). Preservar o caminho relativo de cada artefato; rejeitar colisões e arquivos ausentes. Validar a integridade e registrar hashes e proveniência de ambos.
3. Publicar o diretório completo antes de alterar a origem CloudFront; confirmar os dois contratos pela distribuição correta e manter versões antigas acessíveis para clientes com cache. Validar cabeçalhos MIME, CORS, CSP e cache: entradas e manifestos devem permitir atualização, enquanto arquivos versionados podem ter cache longo. Não assumir que o `aws s3 sync` atual já configura esses cabeçalhos.
4. Com o shell ainda em Webpack, testar que ele continua carregando `remoteEntry.js`. Só depois apontar o shell Native Federation para a entrada nativa do **mesmo ambiente**, mantendo temporariamente os demais remotos legados. A configuração atual mantém as URLs nativas de dev, hml e prod vazias de propósito; elas só devem ser preenchidas depois que a publicação e a validação existirem.
5. Exercitar autenticação, permissões, fluxos, refresh, erro de remoto, cache e dispositivo móvel. Promover a mesma revisão funcional e a mesma sequência em dev, hml e prod; builds com endpoints embutidos são distintos por ambiente, mas devem ter proveniência comum.

## Reversão

Manter um registro por ambiente das revisões, diretórios imutáveis, distribuições, cabeçalhos, manifestos e versões anteriores. Se a mudança falhar, restaurar primeiro o shell compatível com Webpack, validar a navegação e depois restaurar a origem anterior do dashboard se necessário. Testar também sessões com cache antigo e app instalado; um shell antigo ou novo não pode apontar para um artefato já removido.

A limpeza atual conserva apenas uma quantidade limitada de builds. Antes do corte, definir retenção baseada na janela real de rollback e nos clientes ativos e testar que a limpeza não apague chunks ainda referenciados. Para o app, conferir a compatibilidade do canal OTA e do binário instalado; reverter o site não garante por si só a reversão do pacote no dispositivo.

## Gates ainda abertos

- Implementar e testar o empacotamento duplo e a política de cache, inclusive indisponibilidade e restauração de origem; não basta validar `HTTP 200`.
- Validar o resolvedor em GitHub Actions reutilizável com branches de teste e conferir compatibilidade com todos os builders existentes antes de atualizar a esteira compartilhada.
- Definir URLs nativas verificáveis para cada ambiente e impedir explicitamente deploy quando estiverem ausentes.
- Testar fluxos autenticados com APIs reais em dev/hml, isolamento de empresas, singleton de dependências, desempenho e app Android físico.
- Demonstrar rollback com a versão anterior; só depois usar CI/CD para promover para produção.

## Incremento experimental: pacote duplo

O dashboard na branch `experiment/native-federation-dashboard`, commit `4324864`, adiciona um target Webpack separado e preserva o target Native Federation. A infraestrutura na branch `experiment/native-federation-output`, commit `3907243`, oferece `scripts/package-dual.cjs`: exige os dois pontos de entrada, separa o nativo em `native/`, rejeita colisões e caminhos sobrepostos, e registra SHA-256 dos arquivos, ambiente e SHA de origem informado. O SHA registrado é informado pelo chamador e não constitui, isoladamente, prova de que os builds foram gerados desse commit; a esteira deverá garantir e registrar essa proveniência. Seis testes automatizados do empacotador passaram localmente e foram adicionados ao CI experimental.

O pacote ainda não está integrado ao CD, nem as políticas de cache, retenção e rollback foram implementadas. Permanecem necessários testes de carregamento real dos dois formatos a partir do mesmo pacote, validação de todos os ambientes, execução da esteira no GitHub Actions e revisão do comportamento dos clientes com cache. Não implantar essas branches ou alterar a origem CloudFront até cumprir os gates.
Os builds Webpack e nativo de dev concluíram localmente com o mesmo conteúdo de código do commit indicado. O empacotamento real produziu 64 arquivos, incluindo `remoteEntry.js` e `native/remoteEntry.json`; isso ainda não valida carregamento em navegador, CDN ou publicação. O builder Webpack emitiu aviso de depreciação e o build nativo aviso de orçamento de fontes.

## Validação dos dois consumidores — 03/12/2026

O teste em `experiments/dual-federation/` da infraestrutura experimental, commit `9b9b8bc`, abriu o dashboard no Chromium com um shell Webpack e um shell Native Federation, ambos usando o mesmo pacote de dev. O primeiro carregou `remoteEntry.js`; o segundo, `native/remoteEntry.json`. Não houve erro de execução reportado pelo navegador no cenário testado. Os shells foram compilados em modo development; o pacote do dashboard foi compilado com configuração dev. O teste intercepta as URLs locais e entrega os arquivos do pacote via Playwright, com sessão sintética e respostas de APIs simuladas.

A evidência valida o carregamento local dos dois consumidores, não a entrega via S3/CloudFront, autenticação real, CORS/CSP, cabeçalhos ou clientes móveis. A integração de build e empacotamento ao CI/CD ainda não foi concluída; a inclusão dos testes unitários do empacotador no CI experimental não comprova execução no GitHub Actions. Permanecem os gates de retenção, rollback e promoção sequencial dev → hml → prod.

## CI experimental do pacote duplo — 03/12/2026

A branch experimental da infraestrutura, commit `144d7ad`, inclui uma opção desativada por padrão no CI reutilizável. Quando habilitada, ela confere o SHA do checkout e mudanças de código, verifica se os diretórios não se sobrepõem, executa os builds Webpack e nativo e publica apenas um artefato de CI, sem acessar o CD ou alterar ambientes. A configuração temporária de `.npmrc` e o checkout das próprias ferramentas da esteira são excluídos da verificação de arquivos de código. O build é recusado se o SHA não corresponder, se houver arquivos de código não versionados ou se os diretórios colidirem.

A branch experimental do dashboard, commit `97a4d66`, disparou a [execução 47124496826](https://github.com/vyracare/vyracare-app-dashboard-mfe/actions/runs/47124496826), concluída com sucesso: 16 testes das ferramentas e 37 testes do dashboard. O artefato de dev baixado continha 64 arquivos, com hashes conferidos e SHA do dashboard correspondente à execução. Esse artefato foi aberto em ambos os shells no Chromium, localmente e com APIs simuladas.

A opção não foi incorporada às branches de entrega e não modifica o CD. Continuam necessários testes de distribuição efetiva, CORS/CSP, retenção, clientes com cache, rollback, fluxos autenticados e validação no aplicativo antes de qualquer promoção. Após os gates, seguir dev → hml → prod. Nenhum ambiente foi atualizado neste incremento.

## Validação de integridade e inspeção CloudFront — 03/12/2026

O protótipo da infraestrutura `df42816` verifica o pacote antes de produzir um plano local de publicação: confere SHA e ambiente, hashes e arquivos adicionais, entradas, referências do manifesto Native Federation e tipos MIME reconhecidos. O plano propõe `Cache-Control: no-cache` para todos os arquivos como medida conservadora inicial. Ele não envia arquivos, configura cabeçalhos, altera CloudFront ou garante por si só a coexistência de versões. A verificação foi adicionada ao CI experimental; 22 testes das ferramentas passaram localmente.

Inspeção somente de leitura das três distribuições do dashboard: dev, hml e prod apontam a diretórios de origem diferentes e possuem TTLs padrão, mínimo e máximo iguais a zero na configuração observada. As três convertem erros 403 e 404 para HTTP 200 com `index.html`. Em dev, uma requisição HEAD a `remoteEntry.js` retornou JavaScript e CORS `*`; para um arquivo `.js` inexistente retornou HTTP 200 com `Content-Type: text/html`. Portanto o gate precisa validar conteúdo e MIME, e não apenas status HTTP. O teste não demonstra CORS de todos os recursos nem o comportamento de cache dos clientes.

Ainda falta uma solução testada que mantenha URLs de recursos de versões antigas acessíveis após a mudança de origem. Conservar objetos no S3, isoladamente, não preserva essas URLs quando a distribuição altera `OriginPath`. Também faltam validação da política efetiva de cache/CORS/CSP, rollback e testes autenticados. Não mudar distribuição nem executar limpeza até demonstrar esses requisitos.

A [execução experimental 47127357436](https://github.com/vyracare/vyracare-app-dashboard-mfe/actions/runs/47127357436), usando a revisão fixa da infraestrutura no dashboard, passou no build e nos testes; nenhum deploy foi executado.

## Protótipo de URLs versionadas e reversão — 03/12/2026

A infraestrutura experimental `6883038` produz, sem executar upload ou trocar recursos, um plano cujas chaves seguem `releases/<ambiente>/<commit>/<sha256-da-proveniencia>/`. O plano fornece entradas Webpack e nativa, preserva os caminhos relativos e distingue reconstruções que produzem conteúdo diferente. Ele depende de uma origem HTTPS fornecida pelo chamador e não valida que ela corresponda ao ambiente.

Uma simulação HTTP local confirmou que uma entrada antiga e seu módulo relativo continuam acessíveis depois de uma troca de ponteiro e que o ponteiro pode retornar à versão anterior. Foram executados 25 testes locais das ferramentas. Essa simulação não usa CloudFront, S3, navegador autenticado ou o aplicativo instalado e não demonstra que esses recursos estejam configurados.

Para tornar essas URLs funcionais, ainda é necessário projetar e testar em ambiente isolado um comportamento `/releases/*` que chegue à raiz correta do bucket sem herdar o `OriginPath` mutável; tratar o fallback global que mascara erros de objetos; definir um ponteiro autenticado e transação de promoção/rollback; validar CORS, CSP, MIME e cache; e garantir retenção até o fim da janela de uso dos clientes. O shell legado já publicado continua usando URLs não versionadas, portanto sua transição e os clientes com cache precisam ser testados separadamente. Nenhum desses mecanismos foi implantado ou modifica as distribuições existentes.

O [CI experimental 47128518686](https://github.com/vyracare/vyracare-app-dashboard-mfe/actions/runs/47128518686) passou no build do pacote e nos testes do dashboard usando essa revisão da infraestrutura.

## Ensaio real em infraestrutura AWS isolada — 03/12/2026

A infraestrutura experimental `af6d70c` contém o Terraform e o verificador de um ensaio temporário, sem alterar as distribuições existentes. O piloto usou um bucket privado específico, OAC, distribuição separada com origem na raiz do bucket, cache desabilitado, política CORS `*` para o ensaio e sem conversão global de erros em `index.html`.

Foram publicados dois pacotes experimentais já gerados em CI nos seus prefixos versionados. O verificador confirmou acesso aos dois `remoteEntry.js` e módulos nativos de rotas, MIME JavaScript, CORS, `Cache-Control: no-cache` e hashes dos módulos em relação à proveniência dos pacotes. Um ponteiro sintético `current.json` foi atualizado na sequência antiga → nova → antiga; os recursos antigos continuaram acessíveis depois da troca. Um arquivo ausente retornou HTTP 403, sem o falso HTTP 200 com HTML. O teste usou requisições HTTP automatizadas e um ponteiro exclusivo do piloto; não exercitou aplicação real consumindo o ponteiro, login ou rollback de distribuição existente.

Esse resultado valida o arranjo isolado, não resolve automaticamente a migração da distribuição atual, as URLs não versionadas já usadas pelos clientes, a atomicidade do ponteiro, CSP, observabilidade, janela de retenção, WebView ou fluxos autenticados. O CD compartilhado ainda não publica estes prefixos e nenhum ambiente foi promovido.

Após verificar que o bucket continha apenas os objetos do piloto, os objetos foram removidos e o Terraform concluiu a destruição dos seis recursos criados. A consulta posterior não encontrou o bucket nem a distribuição temporários; o estado Terraform ficou sem recursos.

## Ponteiro com gravação condicional — 03/12/2026

O protótipo `6f435c7` aceita somente bucket isolado de piloto e ambiente dev. Antes de gravar o ponteiro, valida por HTTP todos os arquivos do release contra o pacote local, incluindo hashes, MIME, CORS e cache. Ele exige `If-None-Match: *` para criação e `If-Match` com o ETag observado para alteração ou reversão. Cada atualização gera uma revisão distinta. Um conflito interrompe a operação, exigindo nova leitura e avaliação; não é feito retry cego. A semântica e os possíveis conflitos estão na [documentação oficial do S3](https://docs.aws.amazon.com/AmazonS3/latest/userguide/conditional-writes.html).

Passaram 30 testes locais das ferramentas. Em bucket S3 temporário, a criação duplicada e a escrita com ETag desatualizado foram recusadas; a atualização e a reversão com ETag correto funcionaram e a revisão de retorno ficou distinta. O ensaio real de S3 exercitou a gravação condicional, não a validação HTTP completa do protótipo; esta foi testada com respostas simuladas. O único objeto e o bucket temporário foram removidos e sua ausência foi conferida.

O script não está ligado ao CD. Falta impor permissões IAM e política de bucket para escrita condicional, garantir imutabilidade das releases e procedência autenticada, proteger e auditar o ponteiro, testar integração CDN + escrita em conjunto, retenção, sessões reais e rollback operacional antes da promoção dev → hml → prod. ETags verificam precondição de escrita e não são uma assinatura de segurança.

A [execução experimental 47135233198](https://github.com/vyracare/vyracare-app-dashboard-mfe/actions/runs/47135233198) concluiu com sucesso os jobs de build e testes, incluindo as verificações locais do ponteiro; não executou o ensaio S3 real nem publicou ambientes.

## Políticas S3 do piloto — 03/12/2026

O experimento `828b948` gera uma política restritiva apenas para buckets temporários do piloto. Ela nega escrita incondicional do ponteiro, escrita de release sem `If-None-Match` e exclusões por `DeleteObject` e `DeleteObjectVersion`. Em um bucket S3 recém-criado, foram recusadas escrita incondicional do ponteiro e do release, sobrescrita de release, atualização com ETag antigo e exclusão de ambos; criação condicional e atualização com ETag válido passaram. Depois de verificar os únicos dois objetos de teste, a política e os objetos foram removidos, o bucket foi excluído e sua ausência confirmada. Os 31 testes automatizados locais passaram.

O protótipo não concede permissões nem impede um administrador de alterar a política. A negação de exclusão para todos exige um procedimento controlado de manutenção antes de qualquer adoção. Além disso, [políticas de bucket não impedem expiração por regras S3 Lifecycle](https://docs.aws.amazon.com/AmazonS3/latest/userguide/bucket-policies.html); retenção, lifecycle, versionamento, identidade autorizada, auditoria e tratamento de multipart/cópias ainda precisam ser projetados e validados. A política foi aplicada somente ao bucket descartável e não foi integrada ao CD ou aos ambientes existentes.

O [CI experimental 47136859689](https://github.com/vyracare/vyracare-app-dashboard-mfe/actions/runs/47136859689) concluiu build e testes com sucesso; o ensaio S3 real foi executado separadamente e não integra o CI.

## Upload imutável com retomada — 03/12/2026

A infraestrutura experimental `bfde169` adiciona um uploader restrito a buckets temporários do piloto. Após validar o pacote, grava cada objeto do prefixo versionado com `If-None-Match: *` e não altera o ponteiro. Se o objeto já existir, recupera e compara conteúdo SHA-256, MIME e cache; divergência interrompe o processo. Os testes locais cobrem retomada após interrupção simulada, repetição sem sobrescrita e divergência de arquivo. A promoção deve continuar condicionada à validação completa dos objetos pela CDN.

Em um bucket S3 temporário com as restrições do piloto, sete arquivos sintéticos foram publicados e a repetição confirmou os sete existentes sem substituí-los. Após conferência das sete chaves, a política e os objetos foram removidos, o bucket foi excluído e sua ausência verificada. O ensaio real não simulou uma interrupção nem publicou pacotes dos ambientes. O uploader não prova assinatura ou origem autenticada, não aplica automaticamente as políticas de S3 e não está ligado ao CD.

Persistem revisão de IAM, auditoria, retenção e lifecycle, testes integrados de CDN e ponteiro, consumidores autenticados, WebView e rollback operacional. Nenhum ambiente existente foi alterado.

O [CI experimental 47138116751](https://github.com/vyracare/vyracare-app-dashboard-mfe/actions/runs/47138116751) concluiu build e testes com sucesso; o ensaio real de S3 foi executado separadamente e não integra o CI.

## Ensaio integrado com shell e CDN — 03/12/2026

O experimento `6eeb41e` foi executado em distribuição CloudFront e bucket S3 descartáveis, sem alterar as distribuições existentes. A política de origem OAC foi preservada e os guardrails experimentais foram adicionados somente ao bucket do ensaio. Dois pacotes reais gerados em CI foram enviados a prefixos versionados pelo uploader condicional: 65 objetos cada, sem sobrescrita.

Antes de cada troca, o promotor verificou pela CDN todos os objetos do pacote, incluindo hashes e cabeçalhos. O shell experimental compilado para o domínio temporário abriu o dashboard com a release antiga, depois com a nova e novamente com a antiga após rollback. Uma gravação concorrente usando ETag desatualizado foi recusada, o ponteiro permaneceu na versão nova até a reversão e a entrada antiga permaneceu acessível. O navegador buscou os módulos diretamente no CloudFront do piloto.

A sessão e as APIs foram simuladas; o shell de teste não foi commitado nem publicado. Esse ensaio não demonstra autenticação e autorização reais, CSP, WebView, retenção de longo prazo, implantação nas distribuições existentes ou um procedimento operacional completo para equipes. Persistem revisão de IAM e auditoria, procedência autenticada, política de retenção/lifecycle e a migração dos clientes com URLs antigas antes de promover dev → hml → prod.

Após verificar os 131 objetos esperados, a política temporária e os objetos foram removidos; o Terraform concluiu a exclusão dos cinco recursos restantes. Consultas posteriores não encontraram o bucket nem a distribuição, e o estado ficou vazio. A cópia isolada do shell usada no teste também foi removida.

## Desenho experimental de acesso IAM — 03/12/2026

O experimento `b17ac51` modela papéis distintos para upload de releases e promoção do ponteiro, usando bucket sintético e escopos de ambiente. O primeiro pode ler e criar condicionalmente objetos de `releases/<ambiente>/`; o segundo pode ler e gravar condicionalmente apenas `pointers/<ambiente>/current.json`. O desenho não concede exclusão. A confiança proposta restringe audiência, repositório, ambiente GitHub, branch e `job_workflow_ref` de workflows reutilizáveis distintos fixados por SHA. A AWS descreve essas claims na [referência de chaves OIDC](https://docs.aws.amazon.com/IAM/latest/UserGuide/reference_policies_iam-condition-keys.html).

O IAM Policy Simulator da AWS avaliou dez combinações sintéticas: operações autorizadas por condição foram permitidas e operações sem condição, cruzadas entre ambientes ou atribuídas ao papel errado foram negadas. O simulador não criou recursos e não demonstra o fluxo real de OIDC ou a combinação com outras políticas. Passaram 38 testes locais das ferramentas.

A chamada ao IAM Access Analyzer `ValidatePolicy` retornou AccessDenied porque a identidade AWS disponível não possui `access-analyzer:ValidatePolicy`. Assim, o desenho ainda não passou por essa validação. Nenhuma permissão foi concedida ou alterada. Os nomes de ambientes, branches e workflows são hipóteses e os caminhos propostos para ponteiro diferem do piloto anterior; é necessário adaptar e testar os consumidores, confirmar claims OIDC reais, proteger os ambientes/workflows, rever políticas combinadas e definir auditoria, retenção e acesso de emergência antes de qualquer implantação.

O [CI experimental 47142472357](https://github.com/vyracare/vyracare-app-dashboard-mfe/actions/runs/47142472357) concluiu build e testes com sucesso. Ele executou os testes locais do desenho de IAM, não a validação do Access Analyzer nem um ensaio OIDC real.

## Alinhamento do ponteiro por ambiente — 03/12/2026

Os protótipos da infraestrutura `26aa992` e do shell `86f1404` passaram a usar `pointers/dev/current.json` no piloto. O shell valida o caminho exato da referência conforme o ambiente configurado, além da origem e do caminho da release, e rejeita referência de outro ambiente na mesma origem. O publicador e os guardrails continuam deliberadamente restritos a dev e buckets temporários; hml e production ainda não foram habilitados ou testados operacionalmente.

Passaram 38 testes locais das ferramentas e os 11 testes específicos do resolvedor do shell. O build local de desenvolvimento e o teste em Chromium passaram para release antiga, nova, rollback e referência inválida, com sessão e APIs simuladas. Em bucket S3 temporário, a política atualizada recusou escrita incondicional, sobrescrita de release, atualização com ETag antigo e exclusões; depois os dois objetos e o bucket foram removidos. Isso não comprova a integração real entre shell e CDN usando o novo caminho nem a separação real de credenciais entre ambientes.

Continuam pendentes validação do IAM Access Analyzer, claims OIDC reais, configuração e isolamento operacional de hml/prod, retenção, clientes existentes, autenticação e WebView. Nenhum ambiente foi atualizado.

O [CI experimental 47144238108](https://github.com/vyracare/vyracare-app-dashboard-mfe/actions/runs/47144238108) concluiu build e testes com sucesso; o ensaio S3 foi realizado separadamente e não integra o CI.

## Escopos do piloto para os três ambientes — 03/12/2026

A infraestrutura experimental `d54cdf8` permite exercitar `dev`, `hml` e `production` somente em buckets com nome restrito de piloto. Uploader, promotor e guardrails usam os prefixos e ponteiros do ambiente escolhido; os adaptadores recusam acesso cruzado por chave. O shell experimental `8050735` acrescenta testes do resolvedor para os três caminhos e rejeição de releases de outro ambiente. As configurações das aplicações continuam sem ponteiros ativos.

Passaram 43 testes locais das ferramentas e 14 testes específicos do resolvedor do shell. As políticas de hml e production foram aplicadas a dois buckets temporários com dados sintéticos: em ambos, escrita incondicional, sobrescrita de release, ETag antigo e exclusões foram recusados. Os objetos e buckets foram removidos, e sua ausência confirmada. Isso valida operações S3 isoladas, não permissões reais dos papéis IAM, CDN, publicação ou fluxos autenticados nos três ambientes.

O ensaio completo de shell e CloudFront foi realizado anteriormente apenas com o caminho de dev anterior ao último ajuste. Permanecem necessárias validações integradas com os caminhos atuais, claims OIDC, IAM Access Analyzer, retenção, WebView e promoção dev → hml → prod. Nenhum ambiente existente foi alterado.

O [CI experimental 47147890465](https://github.com/vyracare/vyracare-app-dashboard-mfe/actions/runs/47147890465) concluiu build e testes com sucesso; os ensaios S3 foram executados separadamente em buckets temporários.

## Builds experimentais dos três ambientes — 03/12/2026

A infraestrutura experimental `f8a7e89` verifica no CI se as URLs das APIs compiladas nos formatos Webpack e Native Federation coincidem com o arquivo de ambiente do dashboard. O verificador é específico do formato atual dessas URLs; não valida conectividade, autenticação ou comportamento das APIs. Seus testes locais incluem ausência, endereço divergente e configuração inválida.

Foram executados builds sem deploy em branches experimentais do dashboard. Os commits diferem na configuração do workflow, mas o código da aplicação, dependências e `angular.json` são iguais entre eles. Os artefatos foram baixados, tiveram hashes e procedência conferidos e foram comparados com os quatro endpoints esperados em cada formato:

- Dev: commit `a5c8421`, [execução 47149159798](https://github.com/vyracare/vyracare-app-dashboard-mfe/actions/runs/47149159798).
- Homologação: commit `e713333`, [execução 47149095950](https://github.com/vyracare/vyracare-app-dashboard-mfe/actions/runs/47149095950).
- Produção: commit `04f08cd`, [execução 47149095358](https://github.com/vyracare/vyracare-app-dashboard-mfe/actions/runs/47149095358).

Essas branches não foram mescladas, e nenhum artefato foi publicado nos ambientes. Continuam pendentes IAM Access Analyzer, OIDC real, publicação e rollback integrados com caminhos atuais, autenticação, políticas de retenção e validação do aplicativo instalado. A promoção, quando segura, deve seguir dev → hml → prod.

## Verificação OIDC do workflow experimental — 03/12/2026

O CI experimental do dashboard `37a2bf0`, usando infraestrutura `7288aa5`, solicitou um token OIDC do GitHub sem imprimi-lo ou armazená-lo. A etapa conferiu emissor, audiência `sts.amazonaws.com`, repositório, branch experimental, subject, referência e SHA do workflow reutilizável e prazo das claims. O código compara as claims recebidas do endpoint HTTPS do runner; não verifica a assinatura criptográfica do JWT nem assume um papel na AWS.

O job não usou um GitHub Environment. Portanto o teste não valida o subject com ambiente, as regras de proteção desse ambiente ou as condições exatas propostas para dev, hml e production. A validação no IAM Access Analyzer permanece pendente por falta de `access-analyzer:ValidatePolicy`, assim como um ensaio real de `AssumeRoleWithWebIdentity`, políticas combinadas, auditoria e retenção. Nenhum papel ou permissão AWS foi criado ou alterado. Referências: [GitHub OIDC](https://docs.github.com/en/actions/reference/security/oidc) e [chaves OIDC do IAM](https://docs.aws.amazon.com/IAM/latest/UserGuide/reference_policies_iam-condition-keys.html).

A [execução experimental 47151509019](https://github.com/vyracare/vyracare-app-dashboard-mfe/actions/runs/47151509019) concluiu a verificação OIDC, o build e os testes com sucesso, sem etapa de deploy.

## Claims OIDC com GitHub Environment isolado — 03/12/2026

Foi criado no repositório do dashboard o GitHub Environment `nf-oidc-pilot`, separado dos ambientes de entrega, sem segredos e com política de branch que permite apenas `experiment/native-federation-dashboard`. Não há aprovadores configurados nesse ambiente de teste. A configuração foi mantida para que execuções futuras não recriem um ambiente sem restrição; ela não publica o sistema.

O workflow experimental do dashboard `8e2a17c`, usando infraestrutura `edcbb84`, executou um job com esse ambiente e verificou as claims OIDC esperadas, incluindo subject com ambiente, ref da branch, audiência e workflow reutilizável fixado por SHA. O token não foi impresso ou salvo. A verificação comparou dados recebidos do endpoint HTTPS do GitHub, mas não validou a assinatura do JWT nem assumiu papel AWS.

O teste não comprova regras de revisão ou isolamento de dev/hml/prod, nem autoriza usar o ambiente de teste para deploy. Antes de implantar continuam necessários: IAM Access Analyzer, teste real de `AssumeRoleWithWebIdentity` com política revisada, proteção dos workflows e ambientes reais, auditoria, retenção, validação autenticada e rollback. Nenhum papel AWS ou ambiente da aplicação foi alterado. A semântica do GitHub Environment está na [documentação OIDC do GitHub](https://docs.github.com/en/actions/reference/security/oidc).

A [execução 47152507455](https://github.com/vyracare/vyracare-app-dashboard-mfe/actions/runs/47152507455) concluiu com sucesso o job OIDC do ambiente isolado, o build e os testes. O ambiente GitHub de teste permanece configurado, restrito à branch experimental, para as próximas execuções.

## Assinatura OIDC e papel AWS temporário — 03/12/2026

O CI experimental na revisão da infraestrutura `ddd4359` passou a validar a assinatura RS256 do JWT com a chave pública identificada por `kid` no [JWKS oficial do GitHub](https://token.actions.githubusercontent.com/.well-known/openid-configuration), além das claims, validade temporal e ambiente. Os testes locais incluem assinatura alterada, algoritmo indevido, chave ausente ou ambígua e prazo inválido. O token não é impresso nem salvo.

Para o ensaio real foi criado um papel IAM temporário sem políticas anexadas ou inline, com confiança limitada ao provedor GitHub existente, audiência STS, repositório e branch experimentais, GitHub Environment `nf-oidc-pilot` e SHA exato do workflow reutilizável. Na [execução 47155105071](https://github.com/vyracare/vyracare-app-dashboard-mfe/actions/runs/47155105071), o job assumiu o papel por OIDC e confirmou a identidade via STS; a sessão solicitada tinha duração de 15 minutos. Após o job, a variável temporária do repositório e o papel foram excluídos e sua ausência conferida. O GitHub Environment de teste existente permanece restrito à branch experimental.

O ensaio comprova a assinatura e a suposição de um papel sem permissões no cenário isolado, não as políticas finais de acesso, restrições efetivas de todos os ambientes, IAM Access Analyzer ou os fluxos de publicação e rollback. O Access Analyzer continua pendente porque a identidade local não possui `access-analyzer:ValidatePolicy`. Nenhum ambiente da aplicação foi atualizado.

## Ensaio IAM/OIDC com responsabilidades separadas — 03/12/2026

A infraestrutura experimental `d297673` adiciona dois workflows reutilizáveis distintos, cada um associado a um papel temporário via GitHub Environment `nf-oidc-pilot` e OIDC. No [CI experimental 47156659179](https://github.com/vyracare/vyracare-app-dashboard-mfe/actions/runs/47156659179), o papel de upload publicou e leu um objeto de release e recebeu `AccessDenied` ao tentar alterar o ponteiro, escrever no prefixo de hml e gravar sem condição. O papel de promoção criou e atualizou condicionalmente o ponteiro, teve ETag antigo recusado e recebeu `AccessDenied` ao tentar escrever release ou ponteiro de hml.

O bucket privado de piloto, os dois papéis IAM, suas políticas inline e as três variáveis temporárias do repositório foram removidos ao final; consultas posteriores confirmaram sua ausência. As sessões OIDC solicitaram duração de 15 minutos. O ensaio usou dados sintéticos e o ambiente GitHub de teste, não os papéis ou dados de dev/hml/prod.

Os testes confirmam esses cenários específicos com papéis e políticas temporários. Ainda faltam IAM Access Analyzer, revisão de políticas combinadas reais, proteção dos ambientes e workflows de entrega, auditoria, retenção/lifecycle, validação de usuários reais e rollback operacional. Nenhum ambiente da aplicação foi atualizado.

## Linha de base real de CDN — 11/12/2026

Consulta somente de leitura às configurações CloudFront identificou que os 15 remotos e as três distribuições do shell usam o comportamento padrão legado com TTL mínimo, padrão e máximo iguais a zero, sem política de cache associada e sem comportamentos adicionais por caminho. Isso descreve a configuração no momento da consulta; não demonstra retenção dos arquivos na origem, cache do navegador ou rollback.

Com as origens do shell em dev, hml e produção, os 15 endereços `remoteEntry.js` retornaram em HEAD HTTP 200, `text/javascript` e `Access-Control-Allow-Origin: *`. Nenhum deles incluiu `Cache-Control` na resposta consultada. Nos mesmos 15 remotos, a tentativa de HEAD de `/remoteEntry.json` retornou HTTP 200 com `text/html` e `X-Cache: Error from cloudfront`: o fallback HTML não deve ser tratado como manifesto nativo válido. O caminho consultado é não versionado e não comprova existência ou ausência de releases nativas em outros prefixos. Essas respostas não testam carga de módulos, CORS de todos os arquivos, CSP, autenticação ou aplicativo.

O script de leitura [audit-native-cdn-snapshot.cjs](../../05-operations/scripts/audit-native-cdn-snapshot.cjs) repete as consultas HEAD para o snapshot de endereços do shell `main` em `e5549d7c` e das distribuições em 11/12/2026. Executar `node 05-operations/scripts/audit-native-cdn-snapshot.cjs`; antes de reutilizar, conferir se os domínios continuam correspondendo aos ambientes. Seu código de saída avalia a resposta Webpack, não declara que Native Federation está pronto. Ele não altera a AWS. As políticas de ponteiro e releases imutáveis ainda precisam de desenho e validação operacional antes da ativação.

## Topologia atual do dashboard e proteção do piloto — 11/12/2026

Consulta somente de leitura confirmou que o dashboard dev usa o bucket `vyracare-app-dashboard-mfe-dev` e um prefixo de origem próprio. Homologação e produção usam o mesmo bucket `vyracare-app-dashboard-mfe`, com caminhos de origem `blue` e `green` e a mesma identidade legada de acesso CloudFront. As três distribuições convertem erros 403 e 404 para HTTP 200 em `/index.html`; seus caminhos de origem atuais incluem também o identificador da publicação. Portanto, acrescentar apenas um comportamento que reutilize a origem existente pode procurar as releases sob o prefixo de publicação, e o compartilhamento de bucket/identidade exige atenção explícita ao isolamento entre ambientes. Nenhuma conclusão de acesso indevido foi estabelecida pela inspeção.

`GetBucketVersioning` não retornou `Status` para nenhum dos dois buckets, e a consulta de lifecycle retornou `NoSuchLifecycleConfiguration` em ambos. Essas consultas não comprovam retenção, histórico dos objetos ou permissões efetivas. A proposta experimental existente usa bucket versionado e distribuição com OAC por ambiente, sem reescrita global de erro; essa separação ainda exige plano revisado, IAM, custos, proteção e validação operacional antes de implantação.

## Proteção dos buckets atuais no piloto — 11/12/2026

O [PR experimental 9 de infraestrutura Angular](https://github.com/vyracare/vyracare-infra-pipes-angular/pull/9) adiciona testes Terraform com provedor simulado que recusam os nomes reais dos buckets atuais do dashboard para dev, hml e produção. Também verifica no desenho isolado de produção OAC com assinatura, recursos limitados aos prefixos do ambiente, condição do ARN da distribuição e ausência de reescrita de erro para HTML. `terraform validate` e dez testes passaram localmente, sem backend e sem aplicar recursos reais; a [execução 48840680499](https://github.com/vyracare/vyracare-infra-pipes-angular/actions/runs/48840680499) registra a validação Linux.

Esses testes demonstram as restrições do protótipo, não permissões combinadas, custos, isolamento real ou capacidade de implantação. A proposta segue restrita a nomes de buckets de piloto e não está conectada ao CD real.

A execução 48840680499 passou em Linux, e o PR 9 foi integrado exclusivamente à branch experimental em `c17579c1`. A [execução pós-merge 48840826596](https://github.com/vyracare/vyracare-infra-pipes-angular/actions/runs/48840826596) registra a validação do destino. Não houve alteração nos buckets ou distribuições existentes.

A execução pós-merge 48840826596 também passou na branch experimental.

## Referência de release em homologação — 11/12/2026

O desenho experimental IAM usava `refs/heads/release` para hml, enquanto as branches observadas são versionadas, como `refs/heads/release/v2026.12.09.13`. Isso impediria a correspondência exata proposta. O [PR experimental 10](https://github.com/vyracare/vyracare-infra-pipes-angular/pull/10) passou a exigir explicitamente uma referência versionada completa para hml e mantém `StringEquals`; ausência, curingas e referências fora do padrão são recusadas. Dev e produção continuam usando suas referências próprias e rejeitam o parâmetro de release. Os testes locais e a [esteira 48841606169](https://github.com/vyracare/vyracare-infra-pipes-angular/actions/runs/48841606169) passaram; o PR foi integrado apenas à branch experimental em `b660953e`.

Uma referência exata exige um procedimento seguro para atualizar a confiança a cada release. O desenho não cria papéis, não valida a política combinada no IAM Access Analyzer nem comprova OIDC de homologação real. A [execução pós-merge 48841744222](https://github.com/vyracare/vyracare-infra-pipes-angular/actions/runs/48841744222) registra a validação do destino; IAM e ambientes AWS não foram alterados.

A execução pós-merge 48841744222 também passou na branch experimental.

## Planejamento offline da confiança HML — 11/12/2026

O [PR experimental 11](https://github.com/vyracare/vyracare-infra-pipes-angular/pull/11) adiciona um planejador que recebe duas políticas de confiança observadas, referências atual e seguinte e os parâmetros fixos do piloto. Ele exige que ambas correspondam exatamente ao desenho esperado para as roles de upload e promoção e produz somente as políticas propostas com a nova referência exata; não consulta nem altera IAM. Entradas inesperadas, declarações extras, principais ou claims modificados, referência anterior divergente, curingas e bucket fora do piloto são recusados. Os 19 testes Node locais passaram; a [execução 48842486570](https://github.com/vyracare/vyracare-infra-pipes-angular/actions/runs/48842486570) registra a validação Linux.

A comparação estrita pode recusar documentos IAM semanticamente equivalentes e exige análise manual. O plano não demonstra permissões combinadas, não verifica concorrência com mudanças externas e não implementa revisão, aplicação ou rollback da confiança real. A validação de IAM Access Analyzer e o procedimento operacional continuam pendentes; nenhuma permissão ou ambiente AWS foi alterado.

A execução 48842486570 passou. O PR 11 foi integrado somente à branch experimental em `73b81e2b`; a [execução pós-merge 48842670669](https://github.com/vyracare/vyracare-infra-pipes-angular/actions/runs/48842670669) registra a validação no destino. O planejador continua offline e não implementa aplicação de IAM.

A execução pós-merge 48842670669 também passou.
