# Auditoria dos 403 nas notificações Finance e Atendimentos — 20/12/2026

## Relato analisado

No ambiente de homologação, o navegador reportou `403 Forbidden` em `GET /api/finance/notifications/unread`; a captura também mostra `403` em `GET /api/appointments/notifications/unread`. O relato não contém o corpo da resposta, request ID, nem os claims da sessão. Nenhum token foi lido ou solicitado.

## Comportamento definido no código

O endpoint financeiro de notificações é protegido pela política `Finance.Read` no controller. A política exige usuário autenticado e permite leitura quando ao menos uma condição é verdadeira: `tenant_role` é Owner/Administrator/Proprietario/Administrador; `access_level` é Administrador ou Gestor; ou `job_role` é Financeiro. Não é necessária a política `Finance.Manage` para `GET /notifications/unread`.

Antes da autorização do controller, o middleware financeiro também retorna `403` se o usuário estiver autenticado e faltar qualquer um destes claims: `tenant_id`, `membership_id` ou `tenant_role`. Portanto, o status reportado é compatível com uma negativa prevista por autorização, mas sozinho não permite dizer que foi a negativa correta para aquela conta.

Atendimentos não usa a política `Finance.Read`. A API exige autenticação global para controllers e seu middleware de tenant retorna `403` sob a mesma condição de contexto incompleto (`tenant_id`, `membership_id` ou `tenant_role`). O código examinado não determina se o `403` específico veio desse middleware ou do authorizer no API Gateway.

No shell, `NotificationCenterService` aplica `catchError(() => of([]))` tanto à consulta Finance quanto à consulta de Atendimentos. Assim, um `403` de qualquer origem é transformado em lista vazia no cliente e pode aparecer como ausência de notificações; a UI não distingue esse caso de uma resposta legítima sem notificações.

## Testes locais executados

Foram executados somente testes unitários locais, sem restore (`--no-restore`), banco, token ou chamadas a ambientes:

- Finance: `dotnet test vyracare-api-finance/Vyracare.Api.Finance.Tests/Vyracare.Api.Finance.Tests.csproj --no-restore --filter "FullyQualifiedName~FinanceAccessTests|FullyQualifiedName~TenantContextMiddlewareTests"` — 7 aprovados.
- Atendimentos: `dotnet test vyracare-api-appointments/Vyracare.Api.Appointments.Tests/Vyracare.Api.Appointments.Tests.csproj --no-restore --filter "FullyQualifiedName~TenantContextMiddlewareTests"` — 2 aprovados.

Os testes cobrem a tabela sintética de roles de Finance e a decisão do middleware quando os claims de tenant estão ausentes/presentes. Eles demonstram o comportamento das regras locais, mas **não provam a causa do request 403 específico em HML**, o conteúdo do token do usuário, o comportamento do authorizer/API Gateway ou a execução da Lambda implantada.

## Evidência de origem

- [FinanceAccess.cs](https://github.com/vyracare/vyracare-api-finance/blob/main/Common/Security/FinanceAccess.cs) e [políticas em Program.cs](https://github.com/vyracare/vyracare-api-finance/blob/main/Program.cs#L67-L70).
- [FinanceController.cs](https://github.com/vyracare/vyracare-api-finance/blob/main/Features/Finance/FinanceController.cs#L9-L10) e endpoint de notificações.
- [TenantContextMiddleware financeiro](https://github.com/vyracare/vyracare-api-finance/blob/main/Common/Tenancy/TenantContextMiddleware.cs) e [testes de acesso](https://github.com/vyracare/vyracare-api-finance/blob/main/Vyracare.Api.Finance.Tests/FinanceAccessTests.cs), [testes do middleware](https://github.com/vyracare/vyracare-api-finance/blob/main/Vyracare.Api.Finance.Tests/TenantContextMiddlewareTests.cs).
- [Autorização global de Atendimentos](https://github.com/vyracare/vyracare-api-appointments/blob/main/Program.cs#L98-L105), [TenantContextMiddleware](https://github.com/vyracare/vyracare-api-appointments/blob/main/Common/Tenancy/TenantContextMiddleware.cs) e [testes](https://github.com/vyracare/vyracare-api-appointments/blob/main/Vyracare.Api.Appointments.Tests/TenantContextMiddlewareTests.cs).
- [Tratamento das respostas de notificações no shell](https://github.com/vyracare/vyracare-app-shell/blob/main/src/app/services/notification-center/notification-center.service.ts#L67-L98).

## Próximo dado necessário para atribuir o 403

Para distinguir falta de claims de tenant, falha em `Finance.Read` ou recusa anterior no API Gateway, é necessário correlacionar uma tentativa autenticada com request ID e logs do Gateway/Lambda, ou conferir os nomes/valores relevantes dos claims em uma sessão administrativa protegida. Não copiar nem enviar bearer token. Até essa correlação, registrar como **causa do 403 específico não determinada**; não alterar permissões com base apenas no status.
