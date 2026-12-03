# Piloto isolado .NET 11: API de procedimentos

## Estado

Experimento local de 03/12/2026, sem implantação na AWS e sem mudança nos ambientes de dev, homologação ou produção. A branch `experiment/dotnet11-lambda` no repositório `vyracare-api-proceedings`, commit `0214126724fbfa771facc61165519d3368a4fe7c`, parte do `develop` `af499580f3be0ca3f70b3b3c30c4e25a4231770a`. **Não mesclar nem publicar a branch como está.**

O protótipo altera o alvo da API e dos testes de `net10.0` para `net11.0`, fixa o SDK 11.0.100 e atualiza JwtBearer para 11.0.0. A AWS continua sem runtime gerenciado `dotnet11`; a prova usa uma imagem de experimento `provided:al2023` e o emulador local do Lambda, não um Lambda real.

## Verificações

- Os sete testes existentes passaram na baseline .NET 10 e no protótipo .NET 11. A auditoria NuGet de dependências transitivas da API não reportou vulnerabilidades nas fontes consultadas no momento do teste.
- `dotnet publish` gerou pacote self-contained `linux-x64`. A API em contêiner SDK 11 respondeu `200` no health check e `401` à rota protegida sem token.
- A primeira inicialização na imagem `provided:al2023` falhou: faltava a biblioteca de internacionalização ICU. A imagem experimental instalou `libicu` sem habilitar modo de globalização invariante; após isso o emulador Lambda retornou `200` para `/health` e `401` sem token.
- Com MongoDB em rede Docker isolada e JWTs gerados para o teste, o emulador retornou `403` para usuário sem tenant; criou um procedimento sintético para uma empresa e confirmou que ele não era listado para outra. Os contêineres e a rede de teste foram removidos. O script limita o destino ao emulador em localhost e não recebe credenciais reais.

## Limites e próximos passos

O emulador não comprova tempo de inicialização no Lambda real, compatibilidade de infraestrutura, API Gateway, SSM, IAM, telemetria, custo ou patching. A imagem não é uma escolha arquitetural definitiva: uma função existente em ZIP pode exigir implantação paralela e roteamento para migrar para imagem. A atualização exige ADR de runtime próprio versus contêiner, estratégia de versão/alias, manutenção de imagens, revisão de dependências e testes com dados sintéticos no Lambda real.

Antes de produção, validar concorrência, erros de Mongo, persistência e isolamento mais amplos, contratos HTTP, dados legados e retorno ao runtime anterior; medir cold start, p95, memória e custo em ambiente controlado. O protótipo não executou testes específicos de formatação de datas ou moedas. Seguir dev → hml → prod após os gates do [plano executável](./plano-executavel-native-federation-dotnet11.md). Scripts e instruções estão em `experiments/dotnet11-lambda/` na branch experimental.
