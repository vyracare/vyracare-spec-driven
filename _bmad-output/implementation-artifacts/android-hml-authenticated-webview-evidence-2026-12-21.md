# Evidência do smoke autenticado Android em homologação — 2026-12-21

## Resultado

O workflow [Experimental HML Android emulator smoke, execução 50918829041](https://github.com/vyracare/vyracare-app-mobile/actions/runs/50918829041) concluiu com sucesso em 21/12/2026. A compilação do APK de diagnóstico e o job do emulador passaram.

O job validou:

- artefato do shell de HML obtido da execução `50593020070`, release `v2026.12.20.25`;
- WebView Android com origem `https://localhost`;
- cadastro sintético HML com HTTP 201 e autenticação pela tela com HTTP 200;
- leitura de `GET /api/finance/entries` em HML com HTTP 200;
- apresentação da lista financeira vazia no aplicativo.

Isso comprova o fluxo autenticado do APK de diagnóstico contra o shell e a API financeira de HML para o artefato de shell indicado. Não comprova o bundle OTA no APK legado da Play Store, nem promoção da versão atual de Dev para HML/produção.

## Segredos usados pelo smoke HML

A automação atual não referencia `NATIVE_HML_TEST_JWT`. O script `.github/scripts/android-hml-authenticated-smoke.cjs` registra um usuário e uma organização sintéticos com credenciais aleatórias durante a execução, autentica esse usuário pela WebView e consulta a API financeira. O workflow usa o segredo de repositório `PAT_TOKEN` para baixar o artefato privado do shell; esse nome já estava configurado quando a execução foi realizada.

Não é necessário criar um segredo JWT para esse workflow. Um JWT gravado no ambiente não seria consumido pela automação atual.

## Dados sintéticos

O smoke cria um usuário e uma organização de teste em HML por meio de `/api/auth/register`. O script não contém etapa de exclusão ao final. A execução não usou dados pessoais ou credenciais de uma conta real. A remoção controlada desses registros sintéticos deve ser acompanhada separadamente antes de declarar a base de HML sem resíduos de teste.

## Próximas verificações

- [ ] Confirmar consumo do bundle OTA Dev pelo APK legado da Play Store; a reexecução `50116182736` permanece na fila do GitHub Actions sem jobs atribuídos.
- [x] Validar login e leitura financeira autenticados no APK Android de diagnóstico HML nesta execução.
- [ ] Repetir o smoke contra a release HML que venha a promover a versão corrente de Dev.
- [ ] Repetir validação equivalente após promoção ordenada para produção.
- [ ] Definir e executar a limpeza dos registros sintéticos criados pelo smoke HML.