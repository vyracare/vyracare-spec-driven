# Ficha de contraindicações — atualização de textos e grupos — 22/12/2026

## Mudança solicitada

A apresentação da ficha passa a separar as 13 perguntas em cinco grupos e usa o texto fornecido pelo usuário, preservando o contrato `contraindications` existente e os controles de formulário do Design System.

### 1. Alergias e sensibilidades

1. Possui alergia a cosméticos, camomila ou extratos vegetais?
2. Sua pele apresenta sensibilidade, irritação ou vermelhidão com facilidade?

### 2. Emoliente com trietanolamina

3. Possui pele sensibilizada, feridas ou irritações no rosto?
4. Utiliza ácidos ou realiza tratamentos dermatológicos?

### 3. Alta frequência

5. Possui marca-passo ou dispositivo eletrônico implantado?
6. Possui epilepsia, convulsões ou problemas cardíacos?
7. Possui implantes metálicos na região tratada?

### 4. Máscara de LED

8. Possui fotossensibilidade ou epilepsia desencadeada por luz?
9. Utiliza medicamentos que aumentam a sensibilidade à luz?
10. Possui alguma condição ocular que exige cuidados com exposição à luz?

### 5. Histórico dermatológico

11. Possui rosácea, dermatite, psoríase ou herpes ativa?
12. Realizou peeling, laser ou outro procedimento facial recentemente?
13. Está grávida ou existe possibilidade de gravidez?

Campo de detalhe: “Se respondeu SIM, informe qual condição, alergia, medicamento ou tratamento:”. O formulário exige uma resposta Sim/Não para cada pergunta e exige os detalhes quando pelo menos uma resposta for Sim.

## Implementação

- Reuso dos controles `vc-select` e `vc-textarea` do `vyracare-design-system`; não foi criado componente macro no MFE.
- Os grupos são compostos no MFE e mantêm os nomes de controle/contrato já persistidos.
- A documentação funcional detalhada está em [Gestão de Pacientes](../../02-architecture/patient-management.md).
- Código no PR [vyracare-app-user-mfe #78](https://github.com/vyracare/vyracare-app-user-mfe/pull/78), commit `24a0363` (`feat(user): group patient contraindication questions`).

## Validação local

- Jest: 10 suítes e 40 testes aprovados, com Node `26.15.1`, usando configuração explícita de root/roots para o worktree Windows.
- Build Angular: `vyracare-app-user-mfe:build` aprovado. O CLI reportou o aviso já existente de orçamento de SCSS da página de pacientes (`4.62 kB`, 615 bytes acima do limite de `4 kB`); o build concluiu com sucesso.
- `git diff --check`: aprovado antes do commit.

## Promoção por ambiente

- PR #78 foi integrado via bypass administrativo autorizado após build/testes locais; merge commit `8340536d4c6a1ca73a0327b18eebb3594749bc21`. O bypass não conta como revisão independente.
- A publicação Native de Dev passou em [run #51119797204](https://github.com/vyracare/vyracare-app-user-mfe/actions/runs/51119797204): build, upload e promoção concluídos com sucesso.
- O smoke web autenticado de Dev passou em [run #51120729854](https://github.com/vyracare/vyracare-app-mobile/actions/runs/51120729854), navegando pelas cinco áreas em modo somente leitura.
- A publicação Native HML passou em [run #51121319319](https://github.com/vyracare/vyracare-app-user-mfe/actions/runs/51121319319) e o smoke web autenticado, somente leitura, das cinco áreas passou em [run #51122109800](https://github.com/vyracare/vyracare-app-mobile/actions/runs/51122109800).
- O push de PR #78 também acionou a esteira antiga `PUBLISH`. Ela mapeou `main` para produção (`BUILD_CONFIGURATION=production`, prefixo `green`) e publicou o bundle Native em [run #51119797350](https://github.com/vyracare/vyracare-app-user-mfe/actions/runs/51119797350), antes da validação Dev/HML. Este fato está registrado como desvio da ordem Dev → HML → produção; a publicação geral não substitui a promoção verificada do mesmo artefato.
- PR [#79](https://github.com/vyracare/vyracare-app-user-mfe/pull/79), merge commit `1b94b5298049d690363b63d085096af2df2c5916`, corrigiu o gatilho: `develop` publica Dev e `release/**` publica HML; `main` não aciona mais a esteira geral de produção.
- Por autorização do usuário, foi criada em produção uma conta sintética isolada de smoke com empresa de teste pela API pública; os secrets do ambiente GitHub foram atualizados sem registrar valores na documentação. O smoke autenticado validou login e navegação somente leitura pelas cinco áreas com sucesso no run [#51123086872](https://github.com/vyracare/vyracare-app-mobile/actions/runs/51123086872).
- O publisher Native dedicado continua fail-closed. O bundle em produção veio de uma publicação antiga fora da ordem solicitada e não prova promoção do mesmo digest validado em HML. Após o smoke, ainda será necessário estabelecer a promoção segura e o rollback do pointer antes de marcar a trilha como concluída.

## Smoke autenticado de produção

O smoke web de produção anterior, [run #51107744050](https://github.com/vyracare/vyracare-app-mobile/actions/runs/51107744050), parou no preflight por HTTP 401; não navegou nem gravou dados. A recuperação de senha retornou HTTP 400 para as formas de corpo tentadas, e a credencial de uma conta sintética anterior não autenticou. Por autorização do usuário, foi então criada uma nova conta sintética isolada com empresa de teste pela API pública e os secrets do ambiente GitHub foram atualizados. O smoke autenticado passou no [run #51123086872](https://github.com/vyracare/vyracare-app-mobile/actions/runs/51123086872), navegando pelas cinco áreas em modo somente leitura. Nenhum valor de credencial foi registrado neste documento.
## Critério do Design System

Todo componente macro reutilizável deve ser criado e documentado no `vyracare-design-system`, depois consumido pelos MFEs. Esta alteração usa somente componentes já existentes e respeita esse padrão.

## Evidência posterior de entrega nos ambientes (22/12/2026)

A ficha complementar com os cinco grupos e 13 perguntas foi publicada pelo MFE Usuários com a seguinte ordem comprovada no mesmo SHA `ac274a056c1c7c70cda04e63196101b055704349`:

- Dev: publicação [#51128649191](https://github.com/vyracare/vyracare-app-user-mfe/actions/runs/51128649191); smoke autenticado [#51129414310](https://github.com/vyracare/vyracare-app-mobile/actions/runs/51129414310), cinco áreas.
- HML: publicação [#51129676616](https://github.com/vyracare/vyracare-app-user-mfe/actions/runs/51129676616); smoke autenticado [#51130550598](https://github.com/vyracare/vyracare-app-mobile/actions/runs/51130550598), cinco áreas.
- Produção: promoção condicionada às evidências de HML [#51130789615](https://github.com/vyracare/vyracare-app-user-mfe/actions/runs/51130789615); smoke autenticado [#51131668875](https://github.com/vyracare/vyracare-app-mobile/actions/runs/51131668875), cinco áreas.

A promoção garante mesmo SHA de origem, não igualdade binária entre ambientes: a configuração compilada usa endpoints próprios. O smoke Chromium comprova autenticação e carregamento de rotas; a validação Android é separada e permanece pendente até o run [#51132217383](https://github.com/vyracare/vyracare-app-mobile/actions/runs/51132217383) terminar. Nenhum segredo deve ser registrado nesta documentação.

## Validação Android HML — 22/12/2026

- [x] O emulador Android instalou o APK de diagnóstico e iniciou o app pelo workflow [#51138398692](https://github.com/vyracare/vyracare-app-mobile/actions/runs/51138398692).
- [x] Login do WebView e GET da lista Financeiro/Caixa responderam HTTP 200; a tela mostrou a lista vazia esperada. Este smoke não alterou dados de negócio.
- [x] O smoke usou os secrets de teste de `native-hml-webview`; nenhum valor foi impresso. O usuário não precisa executar configuração manual agora.
- [ ] Esta evidência é de Android HML. Android Dev e Android produção ainda precisam de smokes autenticados próprios se fizerem parte do aceite de cada ambiente.
