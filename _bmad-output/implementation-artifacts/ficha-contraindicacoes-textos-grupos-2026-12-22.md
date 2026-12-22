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

Na última leitura, o PR #78 está aberto, `MERGEABLE`, com `REVIEW_REQUIRED` e sem checks publicados no PR. O commit acima ainda não foi integrado à `main`; portanto, esta ficha ainda não foi publicada em Dev, HML ou produção. A ordem exigida é Dev → HML → produção, com validação entre ambientes. Não marcar a promoção como concluída até confirmar os workflows e os artefatos de cada ambiente.

## Smoke autenticado de produção

O último smoke web de produção, [run #51107744050](https://github.com/vyracare/vyracare-app-mobile/actions/runs/51107744050), parou no preflight por HTTP 401 ao autenticar; não navegou nem gravou dados. A tentativa autorizada de usar uma conta sintética de produção não conseguiu produzir uma credencial que a API aceitasse. O endpoint de recuperação retornou HTTP 400 para as formas de corpo testadas, e uma atualização controlada de hash na conta sintética permaneceu sem autenticação confirmada. Não reutilizar essa conta nem marcar o smoke como resolvido sem reconciliar API, banco e secrets de forma verificável. Nenhum valor de credencial foi registrado neste documento.

## Critério do Design System

Todo componente macro reutilizável deve ser criado e documentado no `vyracare-design-system`, depois consumido pelos MFEs. Esta alteração usa somente componentes já existentes e respeita esse padrão.