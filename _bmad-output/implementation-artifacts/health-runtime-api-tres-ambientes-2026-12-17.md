# Saúde e runtime ativo das APIs — 17/12/2026

O teste consultou `GET /health` das seis APIs em dev, homologação e produção nos endpoints registrados no API Gateway em `us-east-1`. Todas responderam HTTP 200 com JSON contendo `service` e `status`. O Financeiro de dev teve uma falha de transporte no primeiro pedido em paralelo e respondeu 200 com `status: ok` na repetição direta. Essa rota verifica a disponibilidade da aplicação e do gateway. Os fluxos autenticados, as permissões, o armazenamento e as integrações continuam com verificações próprias. [Matriz dos ambientes](../../05-operations/environment-access-matrix.md).

A consulta ao Lambda pelo qualificador `live` retornou as seguintes versões principais. O runtime informado nas 18 consultas foi `dotnet10`.

| API | Dev | Homologação | Produção |
| --- | ---: | ---: | ---: |
| Atendimentos | 5 | 8 | 4 |
| Autenticação | 26 | 18 | 19 |
| Clientes | 28 | 12 | 13 |
| Financeiro | 17 | 25 | 9 |
| Procedimentos | 25 | 16 | 12 |
| Tenancy | 7 | 9 | 4 |

O teste foi somente leitura. O preflight dos seis pacotes .NET 11 continua registrado separadamente, com a execução real no Lambda isolado pendente. [Preflight .NET 11](dotnet11-preflight-seis-apis-2026-12-16.md).

## Revalidação em 18/12/2026

As seis rotas `/health` em cada ambiente devolveram HTTP 200 e `status=ok`. As 18 versões do alias `live` estavam ativas com runtime `dotnet10`.

| API | Dev | Homologação | Produção |
| --- | ---: | ---: | ---: |
| Atendimentos | 5 | 8 | 4 |
| Autenticação | 26 | 18 | 19 |
| Clientes | 28 | 12 | 13 |
| Financeiro | 31 | 34 | 10 |
| Procedimentos | 25 | 16 | 12 |
| Tenancy | 9 | 12 | 5 |
