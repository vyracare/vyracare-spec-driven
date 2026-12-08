---
title: Piloto Native Federation no MFE de perfil
status: in-progress
created: 2026-12-03
---

## Objetivo

Avaliar em branch isolada a conversão do MFE de perfil para Native Federation, preservando uma opção Webpack para comparação e sem publicar ambientes. Baseline `origin/develop` do repositório de perfil: `f9d0aa21ffa9090d8a8e711b87e557f395ce07e7`.

## Critérios

- [ ] Preparar build nativo compatível com a linha Angular do shell e preservar o contrato `./App` e `./Routes`.
- [ ] Executar testes existentes e builds nativo e Webpack com configurações de ambiente verificadas.
- [ ] Validar carregamento pelo shell experimental, dependências compartilhadas, falhas controladas e fluxos com sessão sintética sem dados reais.
- [ ] Registrar limitações, diferenças de entrega, riscos, commits e evidências antes de propor promoção.

Autenticação real, permissões, tenant, CSP, CDN, rollback e Android exigem validação integrada posterior. Não mesclar ou implantar o protótipo antes dos gates e da sequência dev → hml → produção.

## Evidências do piloto local

- Perfil `d6d6f74`: builds nativos development, dev, hml e production e build Webpack development passaram; os três builds otimizados contêm a URL esperada para seu ambiente. Não foi verificada a ausência de todas as URLs de outros ambientes. Os builds otimizados emitiram aviso de CSS 4,77 kB acima do orçamento de 4 kB; o builder Webpack está descontinuado.
- Perfil: 30 testes unitários passaram. Shell experimental `1ec5d3a` passou em 151 testes e registrou o remoto nativo separadamente para isolar falhas; dev/hml/prod mantêm a URL nativa vazia. O build local do shell passou.
- Chromium mobile com sessão sintética e APIs interceptadas: listagem e cadastro do perfil nativo, envio e retorno à listagem; perfil indisponível não impediu dashboard e login, e dashboard indisponível apresentou erro controlado. Os testes `0185dd3` bloqueiam chamadas externas não simuladas. Outro smoke carregou dashboard, perfil e os demais remotos Webpack, com APIs simuladas.

Esses resultados não comprovam autenticação, persistência, permissões ou tenant reais, CSP/CORS, CI, publicação dual, cache, rollback, nem dispositivo Android. O registro independente do perfil ocorre na inicialização e ainda requer revisão de segurança, política de URL versionada, testes de falhas e possibilidade de nova tentativa sem recarregar. Nenhum ambiente foi alterado.
## Pacote duplo de dev no CI — 04/12/2026

A infraestrutura experimental `6ecfb1f` ampliou o verificador para ambientes com uma propriedade `apiUrl` e passou em cinco testes, inclusive rejeição de endpoint extra. O perfil `9aa19e8` alinhou o target `build-webpack` e adicionou CI experimental. A [execução 47397214250](https://github.com/vyracare/vyracare-app-profile-mfe/actions/runs/47397214250) passou na preparação do pacote duplo, verificação das URLs da configuração dev e testes unitários. O artefato baixado contém `remoteEntry.js` e `native/remoteEntry.json`; não foi publicado em ambientes. O workflow usou credenciais AWS configuradas para acesso ao CodeArtifact, não validou OIDC para implantação.

Persistem CI dual e validação das URLs de hml e produção, CI de testes de navegador, entrega segura, CSP/CORS, cache, rollback, autenticação e permissões reais e aplicativo instalado. Não mesclar nem implantar antes dos gates.
## Pacotes duplos das três configurações — 04/12/2026

O perfil `25719411eb9629448bd884401918f3092803dab3` executou CI sem deploy com o mesmo commit para [dev](https://github.com/vyracare/vyracare-app-profile-mfe/actions/runs/47397736629), [hml](https://github.com/vyracare/vyracare-app-profile-mfe/actions/runs/47397736757) e [produção](https://github.com/vyracare/vyracare-app-profile-mfe/actions/runs/47397736783). Todos os builds e testes passaram. Os artefatos baixados tiveram proveniência e hashes conferidos e o verificador confirmou que os dois formatos contêm exclusivamente a API esperada de cada ambiente, dentro da regra específica de detecção do script.

O shell experimental `b97d593` testou localmente o conteúdo nativo de cada pacote no Chromium mobile: cadastro sintético, navegação e host de POST esperado passaram. Todas as APIs AWS foram interceptadas com respostas simuladas e a rede externa restante foi bloqueada; não houve autenticação ou persistência real nem implantação. O teste não cobre todos os formatos possíveis de URL ou outras fontes de configuração. Entrega versionada do perfil, CDN, CSP, cache, rollback e validação integrada real continuam pendentes.
## Próximo experimento: referência versionada isolada

O ponteiro experimental `pointers/<ambiente>/current.json` identifica uma release por origem e não distingue MFE. Para evitar que perfil e dashboard disputem o mesmo ponteiro, avaliar origem/bucket separado para cada remoto no piloto; essa é uma hipótese de teste, não uma decisão definitiva de infraestrutura. Validar origem, caminho, ambiente, timeout e falhas isoladas antes de qualquer promoção. O teste deve bloquear chamadas reais, preservar login/dashboard e registrar o limite de sessões já abertas.
## Ponteiro versionado local e carregamento sob demanda — 04/12/2026

O shell experimental `41b1b8c` reutiliza um resolvedor genérico para validar o ponteiro do perfil com origem separada, mesmo ambiente e caminho versionado. A consulta e o registro do remoto acontecem somente ao acessar funcionários; as configurações dev, hml e produção mantêm ponteiro e entrada nativa vazios. No Chromium mobile, o pacote dev de CI abriu e o cadastro simulado passou; ponteiro indisponível e origem inválida levaram a erro controlado no perfil, sem consulta ao perfil ao abrir dashboard e sem bloquear login/dashboard. APIs e rede externa permaneceram interceptadas ou bloqueadas.

O build experimental development e o build production passaram, assim como 152 testes unitários. O ensaio usou servidor e ponteiros locais; ainda não comprova buckets ou origens reais separados, CDN, autenticação, cache, atualização e rollback operacional. Na falha da rota carregada, a recuperação sem recarregar continua a ser avaliada. O commit intermediário `39f22dd` contém apenas a renomeação do resolvedor; usar o conjunto no commit final `41b1b8c`, não aplicar esse commit isoladamente.
## Troca local de releases do perfil — 04/12/2026

O shell experimental `5b83dd3` serviu localmente duas releases distintas de dev produzidas pelos runs `47397214250` e `47397736629`. Em Chromium mobile, novas páginas carregaram a release antiga, a nova e novamente a antiga, confirmando a URL versionada solicitada; um ponteiro de origem não confiável foi rejeitado. APIs e rede externa foram simuladas ou bloqueadas. Os servidores locais foram encerrados. Isso não comprova troca condicional de ponteiro S3, CDN, sessão existente, autenticação real ou implantação.
## Entrega isolada via CloudFront e sessão existente — 04/12/2026

O experimento de infraestrutura `9849cf8` publicou em bucket e distribuição temporários os pacotes dev dos runs `47397214250` e `47397736629`. Um shell experimental apontado exclusivamente para essa distribuição carregou em Chromium mobile a release antiga, a nova e novamente a antiga; o ponteiro S3 foi alterado condicionalmente e uma atualização com ETag obsoleto foi rejeitada. A release antiga permaneceu acessível. O teste usou JWT sintético, respostas GET simuladas e bloqueio das demais chamadas externas.

O teste local do shell `6e24884` manteve aberta a página antiga durante a mudança do ponteiro: após navegar para dashboard e voltar ao perfil, ela continuou na release anterior. Novas páginas carregaram a nova release e, após rollback, a antiga; origem não confiável foi rejeitada. Esse ensaio de sessão existente usou servidores locais, não a distribuição AWS.

A distribuição isolada foi configurada sem cache, portanto o ensaio não prova invalidação, TTL ou comportamento de cache da CDN dos ambientes. Também não comprova autenticação, autorização, persistência, permissões IAM de deploy por OIDC ou aplicativo instalado. Recursos temporários entram em remoção após o ensaio; não houve alteração em dev, hml ou produção. Permanecem os gates de segurança e integração antes de qualquer promoção.

A remoção terminou: Terraform informou seis recursos destruídos e estado vazio; consultas independentes confirmaram ausência da distribuição, do controle de origem, da política de resposta e do bucket temporários.

## Integração do build nativo opcional — 08/12/2026

O [PR 50](https://github.com/vyracare/vyracare-app-profile-mfe/pull/50), commit `6661c8e`, acrescentou um target nativo opcional e validação de instalação limpa e build, sem substituir o build Webpack padrão nem configurar o shell. Em Linux, os builds nativo e Webpack dev e 30 testes passaram; o [CI nativo 48123882513](https://github.com/vyracare/vyracare-app-profile-mfe/actions/runs/48123882513) e o [CI padrão 48123882906](https://github.com/vyracare/vyracare-app-profile-mfe/actions/runs/48123882906) passaram. O build apresentou aviso de orçamento CSS do formulário de cadastro.

O incremento foi integrado e publicado em ordem: [dev 48124428799](https://github.com/vyracare/vyracare-app-profile-mfe/actions/runs/48124428799), [homologação 48124869800](https://github.com/vyracare/vyracare-app-profile-mfe/actions/runs/48124869800) e [produção 48125602067](https://github.com/vyracare/vyracare-app-profile-mfe/actions/runs/48125602067). Os remotos `remoteEntry.js` Webpack dos três ambientes responderam HTTP 200 após as respectivas publicações. Essa verificação não comprova os fluxos autenticados, permissões, persistência ou funcionamento no app instalado. Os artefatos nativos não foram publicados nem ativados; a migração Native Federation continua pendente.

## Recuperação após falha temporária — 06/12/2026

O teste Chromium local do shell `de04e5b` confirmou que, após rejeitar um ponteiro com origem inválida, o botão “Tentar novamente” recarrega a página e o perfil abre quando o ponteiro volta a ser válido. O teste usa sessão sintética e APIs simuladas; a recuperação ocorre com recarregamento completo, e não comprova funcionamento dos ambientes nem recuperação sem recarregar. A revisão `1cf1cc4` corrigiu a codificação dos seletores do teste; a suíte foi executada novamente após essa correção.

O teste local `10ea8f8` acrescentou `Cache-Control: public, max-age=3600` à resposta do ponteiro e verificou que cada página nova voltou ao servidor para obtê-lo, incluindo após rollback. As demais verificações de sessão, origem e recuperação passaram no Chromium mobile. O ensaio não comprova comportamento de cache do CloudFront ou de outros navegadores e não substitui a validação integrada.

## Artefatos reais com cache CloudFront isolado — 06/12/2026

O experimento `70e0a52` usou dois pacotes dev do perfil produzidos pelos runs `47397214250` e `47397736629`, enviados condicionalmente a um bucket temporário. Uma distribuição própria usou `Managed-CachingOptimized` para `/releases/*` e `Managed-CachingDisabled` para o ponteiro. Com shell experimental e Chromium mobile, passaram abertura da release antiga, promoção da nova, navegação de uma sessão sintética já aberta mantendo a release anterior, rejeição de ETag obsoleto e rollback. A entrada anterior continuou acessível. JWT e APIs foram simulados ou bloqueados.

Em seis leituras da entrada nativa com cabeçalho `no-cache`, o CloudFront retornou uma combinação de `Miss`, `Hit` e `RefreshHit`; o hash correspondeu ao pacote em todas. A política otimizada possui TTL mínimo de um segundo, portanto a observação reforça que o comportamento real não deve ser inferido apenas do cabeçalho da origem. A amostra é limitada a uma localização e momento e não valida a política final.

Nenhum ambiente existente foi alterado. Após o ensaio, foram identificados e removidos os 128 objetos dos dois pacotes e o ponteiro do bucket temporário. O Terraform removeu os seis recursos do piloto; estado vazio e consultas independentes confirmaram a ausência da distribuição, bucket, controle de origem e política de resposta. Permanecem pendentes políticas finais de cache e retenção, IAM, autenticação, app instalado e implantação gradual.
