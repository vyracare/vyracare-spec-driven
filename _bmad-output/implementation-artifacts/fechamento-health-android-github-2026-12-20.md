# Health, Android e proteção de branches — 20/12/2026

Complemento ao [registro de evidências do fechamento](fechamento-evidencias-adicionais-2026-12-20.md). As sondas abaixo são GETs sem autenticação e não testam persistência, autorização, isolamento nem fluxos de negócio.

## Health das APIs

As 15 rotas públicas `/health` consultadas responderam HTTP 200:

| Serviço | Dev | HML | Produção |
| --- | ---: | ---: | ---: |
| Authentication | 200 | 200 | 200 |
| Client | 200 | 200 | 200 |
| Proceedings | 200 | 200 | 200 |
| Appointments | 200 | 200 | 200 |
| Finance | 200 | 200 | 200 |

O plano de controle Tenancy não consta na matriz de gateways públicos; não foi sondado por uma rota interna nem com credenciais. Os HTTP 200 não comprovam funcionamento de banco, cadastro de funcionário/empresa, convite, permissões ou isolamento de tenant.

## Android

- `adb.exe` está disponível em `%LOCALAPPDATA%\Temp\vyracare-android-tools\platform-tools\adb.exe`.
- `adb devices -l` não listou dispositivo conectado. Não foi possível validar WebView, sessão, navegação federada, armazenamento financeiro nem recuperação no Android físico.
- Próximo requisito operacional: conectar o telefone com depuração USB autorizada ou iniciar um emulador Android antes do smoke autenticado.

## Regras de aprovação do GitHub

- A consulta read-only `GET /orgs/vyracare/rulesets` respondeu `403` com mensagem para atualizar a organização ao plano **GitHub Team**.
- A consulta read-only da proteção de branch para repositório privado respondeu `403` solicitando GitHub Pro; a API de regras de branch do shell retornou `[]`.
- Portanto, não é possível restaurar pela API as oito regras obrigatórias de revisão enquanto o plano atual não habilitar a proteção para repositórios privados. Nenhuma regra foi alterada neste passe. Tornar os repositórios públicos não é necessário para esta tarefa e não foi feito.
- Depois do upgrade autorizado pela organização, configurar uma aprovação obrigatória em cada um dos oito repositórios e verificar as regras via API antes de voltar a integrar mudanças.
