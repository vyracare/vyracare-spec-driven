# Verificação de disponibilidade das APIs restauradas em dev — 14/12/2026

Após as publicações de atendimentos, clientes e financeiro em dev, foram feitas apenas consultas HTTP GET sem credenciais:

| API | Verificação pública | Rota protegida sem credenciais |
| --- | --- | --- |
| Atendimentos | `/health`: 200 | `/api/appointments`: 401 |
| Financeiro | `/health`: 200 | `/api/finance/entries`: 401 |
| Clientes | `/swagger/v1/swagger.json`: 200 | `/api/client/patients`: 401 |

As respostas indicam disponibilidade básica e rejeição de chamadas anônimas nessas rotas. O Swagger de clientes não verifica conexão com a base. Não houve chamadas autenticadas, escrita de dados, teste de isolamento entre empresas ou validação dos fluxos de negócio. Esses testes permanecem necessários antes da promoção a homologação e produção. O fluxo financeiro transacional experimental continua desativado.