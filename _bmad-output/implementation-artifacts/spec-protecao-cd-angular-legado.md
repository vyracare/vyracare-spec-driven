# Proteção da esteira Angular existente

**Estado:** proteção integrada e bloqueio nativo confirmado após merge. Nenhum deploy. **Data:** 06/12/2026.

## Problema

O CD existente altera o caminho de origem do CloudFront e remove diretórios antigos, mas não implementa releases nativas imutáveis. O builder Native Federation não fornece o `build.options.outputPath` esperado pela esteira. A adoção prematura desse builder não deve alcançar operações AWS com um caminho de artefato inválido.

## Mudança proposta

O commit `138b75d` da branch `feat/guard-native-cd` valida o builder e o caminho antes das etapas AWS, permitindo somente os builders Webpack suportados pelo fluxo atual. Após o build, verifica diretório, `index.html` e uma entrada JavaScript antes das operações S3. O checkout das ferramentas passa a usar a mesma revisão do workflow reutilizável. O commit `77f707c` acrescenta teste da ordem das etapas. Uma checagem de GitHub Actions executa testes unitários sem credenciais ou deploy.

Localmente, cinco testes passaram em Node 24.15.0. Os seis `angular.json` atuais dos projetos front-end foram aceitos e um artefato Webpack real baixado de CI passou na validação. O [ensaio nativo no GitHub](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/47653781083) usou credenciais e destinos fictícios e terminou em falha esperada na proteção: autenticação AWS, deploy e rollback foram ignorados. O checkout da revisão do workflow também funcionou nesse cenário. Essas verificações não são uma execução ponta a ponta do CD Webpack. A versão local do actionlint não reconhece os campos `job.workflow_repository` e `job.workflow_sha` e também acusa as actions AWS v2 já existentes; a resolução desses avisos deve ser avaliada separadamente.

## Critérios pendentes

- [x] Confirmar os testes do [PR 7](https://github.com/vyracare/vyracare-infra-pipes-angular/pull/7) e integrar a proteção.
- [ ] Testar o fluxo de CD sem modificar recursos existentes e verificar compatibilidade operacional com os consumidores.
- [ ] Projetar e validar CD nativo separado, políticas IAM, retenção, CDN e rollback antes da publicação gradual dev → hml → produção.

A proteção não implementa nem autoriza publicação nativa. Não há alteração nos ambientes nesta etapa.

O [PR 7](https://github.com/vyracare/vyracare-infra-pipes-angular/pull/7) passou nas verificações e foi integrado à `main` como `967ba90a2153681741f962ef3d07914a5a4d614d`; o [CI da main](https://github.com/vyracare/vyracare-infra-pipes-angular/actions/runs/47653950204) passou. O [ensaio posterior ao merge](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/47653973452), com destinos e credenciais fictícios, confirmou o bloqueio nativo no workflow integrado: a etapa de caminho falhou como esperado e autenticação AWS, deploy e rollback foram ignorados. Não houve deploy da aplicação.
