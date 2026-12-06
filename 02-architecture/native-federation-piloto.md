# Piloto isolado: Native Federation e remotos Webpack

## Estado

Experimento local realizado em 03/12/2026. Nenhum ambiente foi atualizado; as branches abaixo são protótipos e **não devem ser mescladas ou implantadas como estão**. O objetivo foi investigar a coexistência prevista no [plano](./plano-executavel-native-federation-dotnet11.md), não concluir a migração.

| Repositório | Baseline `develop` do experimento | Branch experimental / commit |
| --- | --- | --- |
| Shell | `5c0f8bd96ce2c44783a35ed47afba44ab863a14b` | `experiment/native-federation-dashboard` / `5fd045904a45d57851aee1ce3b7d474cf41afef9` |
| Dashboard | `8ba6be6b9aa7efaf5f8a247fe04f8812f6417da5` | `experiment/native-federation-dashboard` / `52780dcdc356b0f0d8a2bc58c9e395cc1c552d56` |

## Descobertas

- O host e o dashboard foram convertidos em cópias isoladas com Node 24, Angular 22.3 e adaptador Native Federation 22.3.0. O dashboard expõe `./Routes` e `./App` e o host consulta `remoteEntry.json`.
- O gerador recusou inicialmente os projetos porque já havia `bootstrap.ts`; o bootstrap foi preservado e reorganizado somente nas cópias. O gerador também deixou `customWebpackConfig` em opções do Application Builder, removidas no experimento.
- Importar diretamente o carregador Webpack atual no host esbuild produziu erro de exportação e uma tela vazia. A ponte experimental usa o orquestrador Native Federation com Module Federation Enhanced e `createGetShared`. Inicialmente o remoto selecionou sua própria instância de `@angular/core`, causando `NG0203`.
- No protótipo, o pré-carregamento explícito dos compartilhados e a estratégia `loaded-first` fizeram o runtime legado reutilizar o Angular do host. Essa implementação ainda exige revisão técnica e de segurança; marcar uma dependência como carregada e antecipar imports não deve ser aceito em produção sem análise e testes adicionais. A API de carregamento usada para o dashboard no protótipo também está depreciada pelo adaptador e deve ser substituída pela instância retornada por `initFederation` na implementação definitiva.
- Ausência do manifesto impedia o login; o protótipo tenta inicializar o host com lista vazia se o manifesto falhar. A indisponibilidade do dashboard apresenta a tela de erro existente sem impedir o login. A falta do próprio `remoteEntry.json` do host ainda não foi testada nem tratada.

## Evidências e limites

- Builds Angular em modo desenvolvimento e produção concluídos em ambos os projetos com Node 24. O build de produção do dashboard emitiu aviso de tamanho de CSS de fontes. O build de produção **não foi implantado nem testado com usuários**; o manifesto experimental aponta para localhost.
- Testes unitários: 129 no shell e 37 no dashboard passaram. Para isolar o Jest do runtime ESM, o experimento adiciona mocks; esses testes não exercitam a ponte real.
- Navegador Chromium headless, viewport 375 × 812: dashboard nativo e os quatro remotos Webpack de dev abriram sem erro de console ou overflow, com `@angular/core` fornecido pelo host. As chamadas às APIs foram simuladas e a sessão usou JWT sintético; isso não comprova login real, operações, isolamento de tenant, permissões ou integridade de dados. Os remotos foram acessados usando proxy local dos artefatos públicos de dev; CORS e CSP reais dos ambientes não foram validados.
- Testes específicos simularam dashboard indisponível e manifesto indisponível: login acessível e erro controlado do dashboard. Arquivos e instruções reproduzíveis estão em `experiments/native-federation/` na branch experimental do shell.
- Não foram testados dispositivo Android, iOS, cache/CDN, atualização OTA, rollback real, telemetria ou dados autenticados reais. O fluxo de build por ambiente e CI/CD ainda está incompleto: o manifesto é local, as configurações dev/hml do builder de federação não foram preparadas, e não se deve chamar o deploy atual com essa saída.

## Próximos incrementos

1. Revisar a ponte, substituir o carregador depreciado por contrato injetável e adicionar testes automatizados de identidade das dependências e falhas, sem forçar sinalizadores de carregamento sem fundamentação.
2. Tornar manifests e URLs específicos por ambiente, proteger origens, testar CORS/CSP, cache, artefatos imutáveis e rollback conjunto; adaptar `vyracare-infra-pipes-angular` e testes de CI em branches isoladas.
3. Exercitar fluxos autenticados e com tenant em ambiente controlado e aplicativo Android; só então promover uma revisão adequada em dev, hml e produção, nessa ordem.
4. Fazer a investigação e o piloto .NET 11 previstos no plano. Esta etapa não alterou as APIs nem o runtime .NET.

## Incremento posterior da ponte — 03/12/2026

O relato anterior preserva o estado do primeiro experimento. O incremento posterior foi enviado às branches experimentais: shell `5e4569e`, dashboard `2f8ef87` e infraestrutura Angular `1a7e6d7`. Nenhum deles foi mesclado ou implantado.

- O dashboard utiliza a instância retornada por `initFederation` por meio de token injetável. A ponte valida compartilhados singleton, aguarda sua importação e preserva a identidade do módulo antes de marcá-lo carregado; falhas levam ao tratamento controlado.
- O shell passou em 135 testes. Builds development, dev, hml e production passaram em shell e dashboard com Node 24; os bundles foram conferidos quanto à separação de endereços dos ambientes. O servidor de desenvolvimento do shell respondeu HTTP 200. As URLs nativas nos builds dev, hml e prod estão intencionalmente vazias, portanto esses protótipos ainda não podem ser implantados.
- No Chromium, dashboard e quatro remotos Webpack abriram com Angular compartilhado, sem erros de console ou overflow no viewport testado. Login e fallback também foram verificados com dashboard indisponível. As APIs e a sessão foram simuladas; não houve validação autenticada real, de CORS/CSP, CDN ou dispositivo.
- O resolvedor experimental de saída Angular passou em seis testes e foi integrado aos workflows experimentais. O actionlint não reconhece os atributos oficiais novos do contexto `job`; ignorando exclusivamente esses avisos, a validação passou. Os workflows ainda não foram executados no GitHub Actions.

A [estratégia de entrega](../03-delivery/native-federation-estrategia-entrega.md) descreve o empacotamento duplo e rollback necessários, ainda não implementados. É necessária revisão independente e validação integrada antes de promover para dev, depois hml e prod. O incremento não atualizou o runtime .NET nem alterou ambientes.
## Referência versionada experimental no shell — 03/12/2026

A branch experimental do shell no commit `bee43c4` busca uma referência ao iniciar, com tempo limite, sem cache, sem credenciais e sem aceitar redirecionamento. Valida JSON e aceita entrada nativa apenas na origem configurada e em um caminho de release do ambiente esperado. HTTP é permitido somente para localhost quando explicitamente habilitado. Uma referência inválida ou indisponível mantém o login acessível e leva o dashboard à tela de erro existente; não há fallback silencioso para outra origem. Se a referência estiver desativada, permanece a opção de entrada estática já existente no protótipo.

O shell utiliza a versão selecionada até o reinício da aplicação. No Chromium, com sessão e APIs simuladas, dois pacotes reais de CI foram carregados em sequência antiga → nova → antiga, seguidos por teste de referência inválida com login e erro controlado. Passaram 146 testes unitários do shell; o teste específico foi repetido após um ajuste na validação de MIME. O experimento local não exercita distribuição real, CSP, login real, WebView, retenção ou troca de ponteiro em produção.

As configurações de ponteiro e origem de dev, hml e production permanecem vazias. Não mesclar nem implantar: continuam pendentes revisão de segurança, controle de escrita do ponteiro, releases e CDN versionados, integração com os clientes atuais, teste autenticado e rollback real antes da promoção dev → hml → prod.

As compilações locais do shell experimental para development, dev, hml e production concluíram com Node 24. Os builds não foram publicados e a compilação não valida a integração com os serviços reais.

## Falha do manifesto do próprio shell

O shell experimental `48c61487c6bcb05da631af069ba2981810f53b3b` agora apresenta aviso acessível e botão de recarregamento se a inicialização de federação ou Angular falhar, em vez de deixar a página vazia. O fallback é independente de Angular porque o próprio bootstrap pode estar indisponível. Em Chromium, com viewport 375 × 812, a falha simulada de `remoteEntry.json` apresentou aviso sem overflow; após recuperação do recurso, o botão recarregou e o login apareceu. O build development em Node 24 e 149 testes unitários passaram.

Não houve teste com CSP real, dispositivo instalado, autenticação real ou implantação. O CSS inline do fallback exige avaliação da CSP antes da promoção; a solução permanece na branch experimental e precisa de revisão de segurança, acessibilidade e integração.
O incremento `338f6191f2a67842e51ce9f73dcf0687dfe19b16` move o estilo do fallback para `startup-error.css` servido pelo próprio shell. O build development e o teste Chromium foram repetidos; o teste conferiu também o estilo aplicado. Isso elimina o estilo inline acrescentado para esse fallback, mas não substitui a validação da CSP real, cache ou entrega em produção.
O build otimizado inicial emitiu aviso porque o otimizador não localizou o CSS de recuperação durante o processamento crítico. O commit `6de40b7` adicionou `data-beasties-skip` ao link; o build de produção experimental concluiu sem aquele aviso e o teste Chromium repetido com esse build confirmou fallback, estilo e recuperação do login. O teste não utilizou CSP dos ambientes nem publicou o build.
## Recuperação anterior aos scripts e CSP simulada

Em consulta pontual à resposta inicial dos shells dev e hml conhecidos, não foi observado cabeçalho CSP nem meta CSP no HTML; isso não comprova ausência em outras respostas, recursos ou configurações. Uma política sintética com `style-src 'self'` e scripts `blob:` permitidos deixou o fallback de manifesto indisponível legível. Ao bloquear `blob:` em `script-src`, o runtime experimental falhou antes da execução do fallback em JavaScript; também houve bloqueios de estilos inline e fontes externas sob a política sintética estrita.

O commit experimental `e6adafd` adiciona mensagem e link de recarregamento no HTML inicial para falhas anteriores ao JavaScript. O build otimizado e o teste Chromium passaram tanto no cenário de manifesto ausente quanto no bloqueio sintético de `blob:`. A mensagem não elimina a incompatibilidade da federação com uma CSP que bloqueia esse esquema, nem valida o funcionamento completo do aplicativo sob CSP. A política final requer desenho e testes próprios, sem copiar a política artificial do ensaio para os ambientes.
## Perfil nativo em piloto local

A branch experimental do perfil `d6d6f74` expõe `./App` e `./Routes` em Native Federation e preserva um target Webpack. O shell experimental `1ec5d3a` registra o perfil local separadamente do dashboard e usa a rota nativa apenas quando configurada; as configurações dev, hml e produção mantêm a URL nativa vazia. O smoke de perfil foi restringido a tráfego local e mocks no commit `0185dd3`.

Passaram 30 testes do perfil e 151 do shell, build development de ambos, build Webpack development do perfil e builds nativos dev/hml/production do perfil. Os builds otimizados contêm a URL esperada, mas ainda falta verificação sistemática de ausência de URLs cruzadas; emitiram aviso de orçamento do CSS da listagem. No Chromium mobile, cadastro sintético interceptado e navegação passaram; perfil indisponível preservou dashboard/login e dashboard indisponível mostrou erro controlado. Não houve autenticação, autorização, persistência, CSP/CORS, CDN, cache, rollback ou dispositivo reais, nem publicação. Registro completo: [spec do perfil](../_bmad-output/implementation-artifacts/spec-piloto-native-federation-profile.md).
## CI do pacote duplo do perfil

A infraestrutura experimental `6ecfb1f` passou a verificar também o nome `apiUrl`; cinco testes passaram. O perfil `9aa19e8` integrou o pacote duplo à CI reutilizável experimental. No [run 47397214250](https://github.com/vyracare/vyracare-app-profile-mfe/actions/runs/47397214250), builds, validação de URLs de dev nos dois formatos e testes passaram. O artefato contém entradas Webpack e nativa e não foi implantado. O workflow usou credenciais de acesso ao CodeArtifact; OIDC de publicação, os dois demais ambientes, autenticação real, segurança, CDN e rollback continuam pendentes. Ver [spec de perfil](../_bmad-output/implementation-artifacts/spec-piloto-native-federation-profile.md).
## Pacotes do perfil para três configurações

A revisão experimental `2571941` gerou e testou o pacote dual do perfil no CI para [dev](https://github.com/vyracare/vyracare-app-profile-mfe/actions/runs/47397736629), [hml](https://github.com/vyracare/vyracare-app-profile-mfe/actions/runs/47397736757) e [produção](https://github.com/vyracare/vyracare-app-profile-mfe/actions/runs/47397736783), sem deploy. Os artefatos baixados tiveram proveniência, hashes e URLs de API verificadas; o shell experimental `b97d593` carregou localmente a parte nativa de cada um e executou cadastro simulado com chamadas externas bloqueadas. O teste não cobre autenticação ou dados reais, nem prova a publicação nos ambientes.
## Referência separada e carregamento tardio do perfil

O shell experimental `41b1b8c` compartilha o resolvedor de referência versionada com o perfil e consulta uma origem/ponteiro local separado somente ao acessar a rota. Testes Chromium com dados simulados confirmaram cadastro com pacote de CI, erro controlado para ponteiro inválido ou perfil indisponível e abertura do dashboard sem consultar o perfil. Build development e production e 152 testes unitários passaram. As URLs nativas continuam vazias em dev/hml/produção; não houve implantação nem validação de origem, CDN, sessão e permissões reais. O commit intermediário `39f22dd` é apenas renomeação e não deve ser aplicado isoladamente.
O shell `5b83dd3` testou localmente, em novas páginas Chromium, releases de perfil antiga → nova → antiga a partir de dois artefatos de CI, além de rejeitar ponteiro de origem inválida. Chamadas externas foram bloqueadas ou simuladas. O ensaio não envolveu S3, CDN, sessão já aberta ou deploy; a entrega operacional continua pendente.
## Perfil: CloudFront isolado e sessão aberta

A infraestrutura experimental `9849cf8` validou em CloudFront/S3 temporários duas releases dev do perfil, troca condicional de ponteiro, rejeição de ETag obsoleto e rollback. O shell usou sessão sintética e APIs simuladas; a distribuição estava sem cache. O teste local `6e24884` confirmou separadamente que uma página antiga permaneceu na release anterior ao navegar enquanto novas páginas recebiam a nova release. Não foram validados cache real, autenticação, autorização, OIDC de deploy ou app instalado; nenhum ambiente foi alterado. Os detalhes estão na [spec do perfil](../_bmad-output/implementation-artifacts/spec-piloto-native-federation-profile.md).

## Cinco remotos nativos em uma sessão local

O shell experimental `30a8ae8` carregou dashboard, pacientes, funcionários, procedimentos e financeiro na mesma sessão Chromium mobile, retornando depois ao dashboard. Foram usados os artefatos dev de CI dos commits `a5c8421`, `a1a095d`, `2571941`, `f1cd543` e `7a6351c`, respectivamente; os pacotes tiveram hashes declarados, manifests e referências conferidos pelo planejador de release. O teste verificou navegação, erros JavaScript e largura da página, com JWT sintético, GETs simulados e outras chamadas externas bloqueadas. Não comprovou autenticação, permissões das APIs, persistência, CDN, cache ou aplicativo instalado. Nenhum ambiente foi alterado.
