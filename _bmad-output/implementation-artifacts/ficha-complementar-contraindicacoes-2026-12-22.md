# Ficha complementar de contraindicações — 22/12/2026

## Escopo

A mudança adiciona 13 perguntas Sim/Não ao cadastro do paciente. As perguntas cobrem alergias cosméticas ou botânicas, sensibilidade e lesões de pele, ácidos e tratamentos dermatológicos, dispositivos implantados, epilepsia/convulsões/condições cardíacas, implantes metálicos, fotossensibilidade e medicamentos, cuidados oculares, condições dermatológicas ativas, procedimento facial recente e gravidez possível.

O MFE envia um objeto `contraindications` com os campos em camelCase e uma descrição `details`. As perguntas são obrigatórias no formulário novo. Se qualquer resposta for positiva, `details` também é obrigatório. A persistência não converte valor desconhecido para resposta negativa: cada booleano de API aceita `true`, `false` ou `null`.

## Implementação

- [PR API Client #62](https://github.com/vyracare/vyracare-api-client/pull/62): contrato opcional de criação/edição, modelo de domínio e documento Mongo aninhado. Uma edição de cliente antigo que omite `contraindications` preserva o valor já persistido.
- [PR MFE de pacientes #78](https://github.com/vyracare/vyracare-app-user-mfe/pull/78): perguntas e validação na ficha de cadastro. Usa `vc-select` e `vc-textarea` existentes no Design System; não cria componente macro fora do Design System.
- Campo legado `pregnantOrBreastfeeding` preservado. Se um paciente antigo não tiver a ficha nova, ele apenas sugere a resposta positiva à pergunta relacionada à gravidez; não responde às demais perguntas.
- Não há migração destrutiva de documentos antigos. O objeto permanece ausente até ser enviado por um cliente atualizado.

## Validação e publicação

- A validação local reportada para o MFE foi build Angular e 39 testes Jest aprovados em uma cópia de validação. A máquina usou Node 25.2.1, abaixo da versão declarada pelo projeto (26.15.1); os checks do PR são a validação de release pendente.
- A API passou testes/build no PR #62. O merge commit informado é `a426d057128cf63ad1380235e664ea347374a75b`.
- A release foi promovida pela [PR API Client #64](https://github.com/vyracare/vyracare-api-client/pull/64), merge commit `1163a4e6adea118e9a2e93df9d1a92f76003e61a`. O workflow [#51102095308](https://github.com/vyracare/vyracare-api-client/actions/runs/51102095308) terminou com sucesso e atualizou o alias `live` em produção. Esse fluxo publicou .NET 10; o piloto .NET 11 foi ignorado.
- Read-only em produção: `GET /health` respondeu 200 e uma rota protegida de pacientes sem credenciais respondeu 401. Isso valida disponibilidade e barreira de autenticação, não um cadastro autenticado nem a leitura/escrita de contraindicações.
- A PR MFE #78 permanece aberta e requer revisão independente. Ainda não há evidência de publicação da interface de contraindicações em Dev, HML ou produção.

## Estado de fechamento

- [x] Contrato e persistência aninhada da API implementados e promovidos aos três ambientes.
- [x] Registros antigos continuam compatíveis; omissão no update não apaga resposta existente.
- [x] Fluxo web protegido contra escrita no smoke: somente GET/OPTIONS são permitidos.
- [ ] Obter aprovação independente e integrar a PR MFE #78.
- [ ] Depois do merge, validar cadastro, edição e leitura com paciente sintético em Dev e HML, usando sessão e tenant de teste desses ambientes.
- [ ] Não executar criação de paciente de teste em produção; validar ali somente publicação, disponibilidade e autorização de leitura apropriada.

## Critério de Design System

Componentes macro que possam ser reutilizados por mais de uma aplicação devem ser implementados no `vyracare-design-system`, documentados e consumidos pelos MFEs. Esta mudança compõe controles já existentes e não cria uma exceção a esse padrão.
