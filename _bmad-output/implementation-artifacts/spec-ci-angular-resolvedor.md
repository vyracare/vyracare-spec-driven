# Resolução do artefato Angular no CI

**Estado:** CI integrado e validado em dois builders. **Data:** 06/12/2026.

## Problema e objetivo

O CI compartilhado em `main` lê `build.options.outputPath`, que não existe no target Native Federation dos pilotos. A execução convencional do financeiro falhou ao baixar o artefato. A correção deve resolver o caminho real a partir do builder e configuração, mantendo compatibilidade com projetos Webpack e sem implantar artefatos.

## Mudança isolada

A branch `feat/resolve-angular-output` da infraestrutura, commit `661e8c4`, contém somente a adaptação do CI e o resolvedor com seus testes. Ela não inclui a alteração de CD ou os experimentos de armazenamento, IAM e promoção. Localmente, os seis testes do resolvedor passaram em Node 24.15.0; o resolvedor indicou os diretórios esperados para as configurações reais Webpack e Native Federation do financeiro. Passaram o [CI nativo](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/47651484346) e o [CI Webpack](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/47651587836) em branches isoladas; os artefatos baixados continham seus respectivos `remoteEntry` e `index.html`.

O [PR 5](https://github.com/vyracare/vyracare-infra-pipes-angular/pull/5) foi integrado à `main` como `bf857357e890971c325bd33e0b8e5a069a306a83`. Novas execuções nas branches isoladas do financeiro usam a revisão integrada para validar novamente os builders; elas não fazem deploy e não abrem PR automaticamente.

Após o merge, passaram o [CI Webpack](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/47651859077) e o [CI nativo](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/47651876676), usando `@main`; o log do CI nativo identificou o commit integrado. Não houve deploy. Os avisos de actions com runtime Node 20 continuam pendentes.

Após atualizar as referências `origin/main`, o resolvedor identificou caminhos válidos para as configurações dev, hml e production do shell e dos cinco MFEs. Essa inspeção de `angular.json` não executa os builds desses seis repositórios nem valida seus artefatos.

## Critérios pendentes

- [x] Confirmar a execução de CI com o builder nativo e conferir o artefato.
- [x] Validar CI com projeto Webpack existente, sem alterar o destino ou comportamento de publicação.
- [x] Confirmar os testes posteriores ao merge da `main` para os dois builders e inspecionar as configurações dos demais consumidores.
- [ ] Definir separadamente a entrega dual, CI/CD e rollback antes de promover qualquer módulo Native Federation.

Esta correção do CI não implementa pacote dual nem autoriza deploy. A mudança de CD permanece fora deste escopo.
