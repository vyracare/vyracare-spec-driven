# Prévia de operação do piloto .NET 11 em Dev

Consulta de configuração em 16/12/2026, região `us-east-1`.

## Estado observado

As 18 funções das seis APIs têm alias `live` sem distribuição de tráfego. Em Dev, as seis integrações do API Gateway apontam para esse alias. A consulta das versões publicadas confirmou os dois alvos abaixo para cada API. Todos são pacotes ZIP com runtime gerenciado `dotnet10`.

| API em Dev | Alias live na consulta | Versão anterior encontrada |
| --- | ---: | ---: |
| Atendimentos | 5 | 4 |
| Autenticação | 26 | 25 |
| Clientes | 28 | 27 |
| Financeiro | 15 | 14 |
| Procedimentos | 25 | 24 |
| Tenancy | 7 | 6 |

A versão anterior é evidência de retenção. O alvo para uma reversão futura deve ser a versão efetivamente atendendo antes do piloto, capturada imediatamente antes do corte junto com a revisão do alias e a identidade do pacote. Os valores da tabela mudam quando ocorrem novas publicações.

Os 18 grupos associados às funções têm retenção de 14 dias. A lista regional de alarmes CloudWatch retornou alarmes para outros projetos na mesma conta AWS. Nenhum alarme Lambda ou API Gateway consultado tinha dimensões ligadas às funções ou aos gateways do VyraCare. Em Tenancy Dev, nas 24 horas anteriores, a consulta retornou duas invocações, zero erros e zero throttles. A amostra é pequena para avaliar taxa de erro ou latência.

## Ensaio de promoção e reversão

1. Executar o pacote .NET 11 com runtime próprio em função Lambda isolada e banco sintético. Medir inicialização, latência, erros de integração e permissões com chamadas representativas.
2. Preparar alarmes do piloto para erros, throttles e duração do Lambda e 5xx no API Gateway. Confirmar as dimensões do recurso e da versão executada, o tratamento de ausência de dados e a entrega do alerta ao responsável pela operação.
3. Exercitar a candidata por um alias de teste com requisições explícitas suficientes para observar suas versões. Antes de distribuir tráfego, conferir as restrições da AWS para aliases ponderados, a configuração de concorrência e a capacidade do banco.
4. Capturar a versão, o hash do pacote e a revisão de `live`. A esteira atual troca `live` integralmente e a infraestrutura define a versão do alias. Coordenar qualquer mudança e reversão com essa fonte de configuração para evitar que a próxima execução republique a candidata de forma inadvertida.
5. Ensaiar a reversão para a versão que atendia antes do piloto e confirmar a versão executada, health, autorização e leitura dos dados gravados pela candidata. O resultado do emulador orienta o ensaio, que ainda precisa rodar no Lambda.

A consulta foi somente leitura. A criação anterior de recursos temporários do piloto Lambda recebeu rejeição automática. A execução ainda depende de infraestrutura isolada disponibilizada pela via autorizada.

[Requisitos de aliases ponderados no Lambda](https://docs.aws.amazon.com/lambda/latest/dg/configuring-alias-routing.html) · [Dimensões de métricas para funções Lambda](https://docs.aws.amazon.com/lambda/latest/dg/monitoring-metrics-view.html)
