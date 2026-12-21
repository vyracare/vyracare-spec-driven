# Revalidação dos bloqueios AWS do piloto .NET 11 — 21/12/2026

As consultas foram executadas somente para leitura pela identidade `arn:aws:iam::510253726006:user/local_aws_user`. `aws sts get-caller-identity` confirmou a conta `510253726006`.

| Operação de leitura | Resultado |
| --- | --- |
| `ssm:DescribeParameters` em `us-east-1` | `AccessDeniedException`: nenhuma política baseada em identidade permite a ação. |
| `cloudtrail:DescribeTrails` em `us-east-1` | `AccessDeniedException`: nenhuma política baseada em identidade permite a ação. |
| `access-analyzer:ListAnalyzers` em `us-east-1` | `AccessDeniedException`: nenhuma política baseada em identidade permite a ação. |

Não foram alteradas políticas, roles, parâmetros, trilhas, recursos ou ambientes. O piloto de runtime .NET 11 continua bloqueado até um administrador conceder e revisar o acesso mínimo de leitura documentado em [iam-access-analyzer-bloqueio-2026-12-20.md](iam-access-analyzer-bloqueio-2026-12-20.md) e [iam-dotnet11-pilot-permission-preflight-2026-12-19.md](iam-dotnet11-pilot-permission-preflight-2026-12-19.md). A concessão de leitura, por si só, não aprova implantação nem modifica infraestrutura.
