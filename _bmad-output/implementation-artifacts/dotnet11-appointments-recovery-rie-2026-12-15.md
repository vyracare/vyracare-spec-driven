# Recuperação de dados da API de atendimentos entre .NET 10 e .NET 11

Data: 15/12/2026

## Resultado

O teste sintético comparou a API de atendimentos .NET 10 da branch `develop`, commit `865d655c9f73ae62588e0d3c34c78dd8780e35a7`, com o piloto .NET 11 da branch experimental. Os pacotes self-contained rodaram em emuladores Lambda isolados e compartilharam um MongoDB descartável.

O cenário criou um agendamento por runtime. O candidato .NET 11 leu o registro criado pelo baseline .NET 10. Depois de parar o candidato, o baseline .NET 10 recuperou os dois registros com os mesmos IDs e nomes de paciente. Uma segunda identidade de tenant recebeu 404 para ambos.

- [CI pré-merge aprovado](https://github.com/vyracare/vyracare-api-appointments/actions/runs/49610102609), commit `a57fb00`.
- [PR experimental #19](https://github.com/vyracare/vyracare-api-appointments/pull/19), integrado na branch `experiment/dotnet11-appointments` pelo merge `29915ec0ce5bdea9cd3bba702fae4494fabb8d58`.
- O [CI de recuperação pós-merge](https://github.com/vyracare/vyracare-api-appointments/actions/runs/49610532832) passou no merge `29915ec`. O [workflow de piloto .NET 11](https://github.com/vyracare/vyracare-api-appointments/actions/runs/49610533884) também passou, incluindo testes, isolamento e empacotamento sintético.

## Execução isolada

O workflow compila o baseline com SDK 10.0.404 e runtime 10.0.16, e o candidato com SDK 11.0.101 e runtime 11.0.1. Um banco MongoDB sintético serve os dois emuladores na rede interna do job. Os dados e tokens são gerados para cada execução.

O arquivo `appsettings.json` do baseline é substituído por valores sintéticos antes da inicialização. Isso remove nomes de parâmetros históricos do AWS Systems Manager e evita chamadas para a conta AWS. O candidato também recebe configurações sintéticas. O workflow declara apenas permissão de leitura do repositório e não configura credenciais AWS.

O primeiro CI identificou que a chave de assinatura do token de teste não correspondia à chave de validação dos emuladores. O [commit a57fb00](https://github.com/vyracare/vyracare-api-appointments/commit/a57fb00eb4c63ecd3f7cdb2cf016b4b8af18697e) alinhou as duas. O CI subsequente passou.

## Limites

O baseline .NET 10 usa um bootstrap self-contained customizado dentro do emulador Lambda. O teste demonstra compatibilidade dos registros sintéticos e isolamento entre tenants nessa configuração. Não demonstra comportamento do runtime .NET gerenciado do Lambda, integração AWS, deploy, compatibilidade com dados de produção nem rollback de infraestrutura.