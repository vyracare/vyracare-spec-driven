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
- O workflow HML foi iniciado em [run #51121319319](https://github.com/vyracare/vyracare-app-user-mfe/actions/runs/51121319319); aguarda conclusão e smoke HML.
- O push de PR #78 também acionou a esteira antiga `PUBLISH`. Ela mapeou `main` para produção (`BUILD_CONFIGURATION=production`, prefixo `green`) e publicou o bundle Native em [run #51119797350](https://github.com/vyracare/vyracare-app-user-mfe/actions/runs/51119797350), antes da validação Dev/HML. Este fato está registrado como desvio da ordem Dev → HML → produção; a publicação geral não substitui a promoção verificada do mesmo artefato.
- PR [#79](https://github.com/vyracare/vyracare-app-user-mfe/pull/79), merge commit `1b94b5298049d690363b63d085096af2df2c5916`, corrigiu o gatilho: `develop` publica Dev e `release/**` publica HML; `main` não aciona mais a esteira geral de produção.
- Ainda é necessário concluir HML e, após isso, uma promoção de produção baseada em artefato validado. O publisher Native dedicado continua fail-closed; a disponibilidade do bundle em produção pelo run antigo não prova essa promoção nem o smoke autenticado.

## Smoke autenticado de produção

O último smoke web de produção, [run #51107744050](https://github.com/vyracare/vyracare-app-mobile/actions/runs/51107744050), parou no preflight por HTTP 401; não navegou nem gravou dados. A recuperação de senha retornou HTTP 400 para as formas de corpo tentadas. Por autorização do usuário, foi atualizada a credencial hash de uma conta sintética de Owner em produção, mas o login da API continuou em HTTP 401; os secrets de produção do GitHub não foram atualizados. A conta não deve ser usada como credencial válida até reconciliar a conta, o hash e o endpoint com um login HTTP 200. Nenhum valor de credencial foi registrado neste documento.
## Critério do Design System

Todo componente macro reutilizável deve ser criado e documentado no `vyracare-design-system`, depois consumido pelos MFEs. Esta alteração usa somente componentes já existentes e respeita esse padrão.