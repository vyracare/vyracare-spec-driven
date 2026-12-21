---
title: Revalidação dos candidatos .NET 11 e do piloto isolado
type: implementation-evidence
status: pilot-blocked
date: 2026-12-21
---

## Infraestrutura

O PR [infra-pipes-dot-net #19](https://github.com/vyracare/vyracare-infra-pipes-dot-net/pull/19) está integrado no merge `47388850d5187e797c0481048c2b855eb9fec361`. Os checks `validate-dotnet11-release-path` e os dois checks `validate` passaram nos runs [#50680063689](https://github.com/vyracare/vyracare-infra-pipes-dot-net/actions/runs/50680063689) e [#50680063628](https://github.com/vyracare/vyracare-infra-pipes-dot-net/actions/runs/50680063628) / [#50680058046](https://github.com/vyracare/vyracare-infra-pipes-dot-net/actions/runs/50680058046). Isso confirma a validação da esteira customizada; não muda o runtime das APIs.

## Versões oficiais e compatibilidade com Lambda

Em 21/12/2026, a Microsoft lista .NET 11.0.1 como patch STS ativo e SDK 11.0.101. O .NET 10.0.16/SDK 10.0.405 também está ativo como LTS. Fontes: [política de suporte .NET](https://dotnet.microsoft.com/en-us/platform/support/policy) e [downloads do SDK .NET](https://dotnet.microsoft.com/en-us/download).

A AWS Lambda lista `dotnet10` como runtime gerenciado e informa que runtimes gerenciados para novas versões só são disponibilizados quando chegam a LTS. .NET 11 é STS e não aparece como runtime gerenciado na tabela atual. Portanto, o TFM `net11.0` não pode ser combinado com um identificador fictício `dotnet11`: o piloto precisa usar runtime customizado/BYOL ou imagem de contêiner compatível, com responsabilidade própria por patches e dependências nativas. Fonte: [AWS Lambda — runtimes C#](https://docs.aws.amazon.com/lambda/latest/dg/lambda-csharp.html) e [tabela geral de runtimes](https://docs.aws.amazon.com/lambda/latest/dg/lambda-runtimes.html).

O caminho gerenciado .NET 10 continua sendo uma opção suportada LTS, mas não representa a migração solicitada para .NET 11. O projeto deve manter .NET 11 como alvo e provar a abordagem de runtime customizado/container antes de atualizar os seis serviços ou promover qualquer função.

## Estado das seis branches candidatas

Comparação read-only de cada referência com `main`, em 21/12/2026. `behind_by` conta commits na base que não estão na candidata; não conta mudanças únicas.

| API | Branch candidata | Atrás de `main` |
|---|---|---:|
| Authentication | [`experiment/dotnet11-authentication`](https://github.com/vyracare/vyracare-api-authentication/compare/main...experiment/dotnet11-authentication) | 59 |
| Tenancy | [`experiment/dotnet11-tenancy`](https://github.com/vyracare/vyracare-api-tenancy/compare/main...experiment/dotnet11-tenancy) | 28 |
| Appointments | [`experiment/dotnet11-appointments`](https://github.com/vyracare/vyracare-api-appointments/compare/main...experiment/dotnet11-appointments) | 19 |
| Client | [`experiment/dotnet11-client`](https://github.com/vyracare/vyracare-api-client/compare/main...experiment/dotnet11-client) | 35 |
| Finance | [`experiment/dotnet11-finance`](https://github.com/vyracare/vyracare-api-finance/compare/main...experiment/dotnet11-finance) | 47 |
| Proceedings | [`experiment/dotnet11-lambda`](https://github.com/vyracare/vyracare-api-proceedings/compare/main...experiment/dotnet11-lambda) | 20 |

Um ensaio de merge sem commit na API Appointments pareceu limpo, mas o resultado efetivo restaurou `net10.0` e SDK `10.0.405`. Não integrar os candidatos por merge automático: revisar runtime, dependências e workflows de cada API e repetir testes após a reconciliação.

## Bloqueios de execução real

As seis APIs efetivas continuam em .NET 10; nenhuma Lambda .NET 11 foi criada para o piloto. O runtime gerenciado `dotnet11` não está disponível na AWS; o piloto precisa demonstrar runtime customizado ou container antes de qualquer alteração nas funções. O acesso SSM foi negado na auditoria anterior. A tentativa de criação temporária de Lambda/S3 foi rejeitada por política automática e não deve ser repetida sem liberação formal do administrador. Não houve alteração em AWS nesta revalidação.

Antes de executar o piloto faltam a reconciliação e os testes atuais das seis APIs, escolha e validação do runtime customizado/container, workflow isolado para `infra-dotnet11-pilot`, bucket e artefato versionado, backend Terraform com locking, parâmetros SSM/KMS dedicados, role OIDC com trust/environment correto e a autorização necessária para provisionar. Depois da liberação, validar no Lambda real logs, métricas, autorização, isolamento e rollback; promover somente após evidência, em Dev → HML → produção.
