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
