# Authentication .NET 10 ↔ .NET 11: interoperabilidade local

Data: 15/12/2026

## Escopo

Foi executado um cenário local, sintético e isolado para verificar se contas e hashes persistidos por uma versão da API Authentication continuam utilizáveis pela outra durante uma migração de runtime. O teste usou as revisões abaixo, sem alterar código versionado:

- Baseline .NET 10: vyracare-api-authentication, commit `5a5b6479ada991b629df9b34e870d3745057b5a9`.
- Candidata .NET 11: branch `experiment/dotnet11-rie-auth-tenancy`, commit `078bf2a9ef81f84477f2a671d768197d1ad14721`.
- Imagens SDK: `mcr.microsoft.com/dotnet/sdk:10.0.404` e `mcr.microsoft.com/dotnet/sdk:11.0.101`.
- Runtimes observados: .NET 10.0.16 e .NET 11.0.1.

## Montagem do cenário

- MongoDB local em replica set descartável.
- Tenancy substituído por um stub HTTP Node que aceita apenas a chave sintética do cenário.
- Os dois processos foram executados em contêineres locais conectados por rede Docker interna.
- A configuração JWT e Mongo foi sintética. Nenhum segredo real, conta de cliente ou credencial AWS foi utilizado.
- O harness Node foi temporário, fora dos repositórios. O primeiro ajuste alinhou a leitura do identificador com o campo `id` efetivamente retornado pela API; a execução final foi repetida após esse ajuste.

## Resultado

O cenário final terminou com `LOCAL_AUTH_RUNTIME_COMPAT_PASS` e verificou:

1. .NET 10 registrou uma identidade sintética e persistiu seus dados no Mongo.
2. .NET 11 autenticou essa conta existente usando o hash de senha persistido por .NET 10.
3. Uma senha incorreta foi rejeitada com HTTP 401.
4. .NET 11 registrou uma segunda identidade; uma tentativa duplicada foi rejeitada com HTTP 409 e não repetiu o provisionamento no stub.
5. Depois que o processo .NET 11 foi parado, .NET 10 autenticou a conta criada por .NET 11.
6. Os tokens sintéticos de ambas as identidades mantiveram `sub`, `tenant_id` e `tenant_role`.

Isso é evidência local de interoperabilidade de autenticação e hash entre essas duas revisões, nesse arranjo sintético.

## Limites e próximos passos

- Não foi executado GitHub Actions/CI remoto para este cenário.
- Não houve execução em AWS Lambda gerenciado, deploy, mudança de IAM ou promoção em ambiente.
- O tenancy real não participou; o stub não valida a integração entre APIs nem o comportamento operacional real.
- O teste cobre apenas Authentication e não substitui testes de autorização, isolamento multi-tenant, recuperação, falhas parciais ou piloto das seis APIs.
- A adoção do runtime .NET 11 continua bloqueada até concluir a validação das seis APIs em Lambda, esteiras, observabilidade, reversão e promoção ordenada dev → homologação → produção.

