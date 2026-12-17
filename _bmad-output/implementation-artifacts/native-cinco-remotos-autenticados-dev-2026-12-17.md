# Cinco microfrontends Native com APIs autenticadas de dev

O [teste do shell](https://github.com/vyracare/vyracare-app-shell/pull/158), integrado à branch experimental no commit `6cc7615411d5126571c083f7d2093aa17f52d2a3`, executou as cinco rotas no Chromium com viewport móvel e uma sessão Owner sintética emitida pelo Auth de dev. O teste impediu métodos de gravação na camada de navegação. O shell e quatro remotos foram servidos em um isolamento local do Chromium, com os endereços da compilação experimental apontando para esses artefatos. O endereço do shell dentro desse perfil era a origem normal de dev, de modo que o navegador fez as chamadas autenticadas aos endpoints reais com as regras reais de CORS. As APIs não foram simuladas.

| Rota | Origem do manifesto Native | API real consultada |
| --- | --- | --- |
| Dashboard | CDN isolada de dev, revisão `0be1cff5b93404a8f296fb64686ae421e8ce6113` | Atendimentos |
| Pacientes | Artefato duplo, revisão `99112c90a2d231d5a9b8a262c7df4485b0dca050` | Clientes |
| Funcionários | Artefato duplo, revisão `29bcd7dd3d6c9d2e0104ae3d1818443f0d0090e0` | Autenticação e gestão da equipe |
| Procedimentos | Artefato duplo, revisão `a1b904ad33102ace4e6723bca7db29199830b583` | Procedimentos |
| Financeiro | Artefato duplo, revisão `3ae472b04bb3af9866e0623d6dd9ada907254120` | Financeiro |

Os quatro pacotes locais vieram do [artefato 17014480585](https://github.com/vyracare/vyracare-app-shell/actions/runs/49825644621/artifacts/17014480585). O shell experimental, antes da adaptação temporária dos endereços no Chromium, tinha SHA-256 `cb83344abc915e99dba3c3409cdbeaad4f48a9fb0f676536c16c1185f1447248` no `index.html` e `2583cd45cd565cab50b5fdad0aaab6cc866424421ac005f5c6fa60cc918ebc20` no manifesto do shell.

Os cinco manifestos Native responderam com sucesso, os conteúdos das rotas renderizaram e os cinco endpoints autenticados responderam. A execução não alterou a CDN pública nem publicou o shell ou os quatro remotos locais. A entrega coordenada, os testes com mais de uma empresa, a troca de versão com sessões abertas e a instalação Android com a topologia completa continuam pendentes.
