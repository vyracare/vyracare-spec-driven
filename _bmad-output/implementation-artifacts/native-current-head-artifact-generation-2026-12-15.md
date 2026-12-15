# Native Federation: auditoria dos heads atuais e próximo passo de artefatos — 15/12/2026

## Objetivo

O piloto do shell valida cinco pacotes fixados por execução, commit, ID de artefato e SHA-256. Os pacotes são íntegros, mas os commits fixados não acompanham os heads atuais de `develop`. Esta nota registra uma etapa segura para detectar esse desvio e deixa explícito o que ainda falta para gerar os bundles atuais.

## Comparação dos commits

Consulta somente leitura aos refs do GitHub em 15/12/2026 às 18:26 UTC. O script leu cada ref `develop` duas vezes em sequência; os valores permaneceram estáveis durante a captura.

| MFE | Commit do pacote fixado | Head de `develop` consultado | Resultado |
| --- | --- | --- | --- |
| Dashboard | `a5c842107308a868d6bc3a30a65f5cb4b69353c1` | `acda6282b8b0d4870272cb5fea2e16db8c322372` | Histórico |
| Pacientes | `a1a095dbf763ce8e94dbd50030bdfefb1154f2b0` | `99112c90a2d231d5a9b8a262c7df4485b0dca050` | Histórico |
| Perfil | `25719411eb9629448bd884401918f3092803dab3` | `29bcd7dd3d6c9d2e0104ae3d1818443f0d0090e0` | Histórico |
| Procedimentos | `f1cd543219c18e9c69f0da3f7b5e36aaa20e1272` | `a1b904ad33102ace4e6723bca7db29199830b583` | Histórico |
| Financeiro | `ca78deb42ee067be7f708d0afb358e785d351164` | `3ae472b04bb3af9866e0623d6dd9ada907254120` | Histórico |

Os digests dos pacotes antigos continuam válidos para aqueles ZIPs. Eles não provam que os pacotes representam os commits atuais listados na coluna de `develop`.

## Mudança experimental proposta

O [PR #149 do shell](https://github.com/vyracare/vyracare-app-shell/pull/149), direcionado somente à branch `experiment/native-five-remote-ci`, adiciona:

- um auditor que compara o lock com os cinco refs privados de `develop`, verifica o formato dos SHAs e falha se algum ref mudar entre duas leituras;
- testes unitários sem rede para commits atuais e históricos, resposta inválida, acesso negado e alteração concorrente do ref;
- uma workflow de PR que executa apenas esses testes, sem segredo;
- após integração na branch experimental, uma execução que usa `PAT_TOKEN` somente em chamadas `GET`, captura o manifesto, registra a tabela no resumo e o armazena como artefato imutável do GitHub Actions com ID e SHA-256.

O artefato gerado pelo PR #149 é **somente um manifesto dos SHAs de origem** com retenção de 30 dias. Não contém nem gera os bundles dos MFEs e não substitui o lock de pacotes do piloto.

## Evidência e limites

- Node 25.2.1 local: os cinco testes unitários passaram; `node --check` e `git diff --check` passaram.
- A CI do [PR #149](https://github.com/vyracare/vyracare-app-shell/pull/149) passou no run [49615112041](https://github.com/vyracare/vyracare-app-shell/actions/runs/49615112041). O job de testes passou; o job de auditoria com segredo foi pulado no evento de PR, como planejado.
- A consulta read-only ao GitHub gerou o manifesto acima. Os cinco pacotes fixados aparecem como `historical-pin`.
- O PR #149 foi integrado à branch experimental no merge `82f0b9fe676d025ef4a8d06e209d012aabf24f57`. A execução pós-merge [49615703099](https://github.com/vyracare/vyracare-app-shell/actions/runs/49615703099) passou no smoke test sintético de browser usando ainda os pacotes históricos. A execução [49615703113](https://github.com/vyracare/vyracare-app-shell/actions/runs/49615703113) passou no job de auditoria: capturou duas leituras estáveis dos cinco refs e armazenou o manifesto como artefato `16915912901`, SHA-256 `5c36c3ed249dfe3988c776bb74edbb18f0de8023265c7ffa161b51d4fb542666`. O JSON foi baixado e conferido; os cinco heads correspondem à tabela acima.
- As workflows `native-build-validation.yml` dos cinco MFEs compilam o build Native Federation, mas não fazem upload do bundle como artefato. Seus builds usam a dependência privada `@vyracare/design-system` servida pelo AWS CodeArtifact.
- Nenhum acesso AWS foi usado nesta etapa, e nenhum recurso ou ambiente foi publicado ou alterado.
- A auditoria pós-merge terminou com sucesso, mas a branch experimental continua executando o teste de browser com os pacotes históricos. A geração e validação dos bundles dos heads atuais permanece pendente.

## Trabalho restante para validar bundles atuais

1. Preparar um caminho de build autorizado para instalar o Design System privado em CI, sem ampliar trust ou permissões IAM. A falha/indisponibilidade de acesso ao CodeArtifact deve ser resolvida antes de tentar compilar.
2. Atualizar as workflows dos cinco MFEs para construir o commit exato capturado e publicar bundles `native/` como artefatos imutáveis, com SHA de origem, ID do artefato e digest do ZIP.
3. Atualizar o shell para aceitar somente esses IDs/digests e confirmar que o commit de cada pacote corresponde ao manifesto de heads usado no build.
4. Repetir verificação de manifestos e smoke test Chromium para os cinco bundles. Só depois dessa evidência decidir se o piloto deve deixar os pins históricos.

Esta etapa não habilita atualização em runtime, CDN, OTA, rollback em ambiente nem promoção entre dev, homologação e produção.
