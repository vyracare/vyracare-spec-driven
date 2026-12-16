# Gate de preparação de ZIP para Lambda .NET

- **Data:** 16/12/2026
- **Código:** [PR #31 do infra-pipes-dot-net](https://github.com/vyracare/vyracare-infra-pipes-dot-net/pull/31) integrado em 16/12/2026 às 12:52 BRT, merge `97315bb24b0a4de6ed9ebabde466c2fff7df8127` (head `bf642169f05cfe6f6b675ec4d95feee7f1301d23`)
- **CI pré-merge:** workflow `guard` [passou em 30 s](https://github.com/vyracare/vyracare-infra-pipes-dot-net/actions/runs/49838216768)

## O que o gate verifica

O utilitário `infra-generic/validate_lambda_zip_preflight.py` lê um manifesto JSON e os arquivos ZIP indicados. Ele não chama AWS e não envia artefatos. A validação falha de forma fechada quando:

- o SHA-256 declarado do pacote ou de alguma layer não confere;
- o ZIP está corrompido, contém caminhos inseguros ou arquivo duplicado;
- o método direto excede o limite conservador de 50.000.000 bytes;
- o manifesto usa S3 mas informa bucket em região diferente da função;
- a soma dos bytes expandidos do pacote e de todas as layers listadas excede 262.144.000 bytes (250 MiB);
- o runtime atual observado diverge do runtime esperado para o alvo;
- o runtimeconfig não corresponde ao runtime candidato: `dotnet10` exige `net10.0` framework-dependent; `provided.al2023` exige `net11.0` self-contained, com frameworks .NET 11 e bootstrap ELF executável;
- o manifesto omite a lista de layers. Deve declarar todas as layers da configuração final, usando `[]` somente quando realmente não houver nenhuma.

AWS documenta o limite de upload direto como aproximadamente 50 MB, orienta usar S3 para ZIPs maiores e limita o pacote expandido combinado com layers a 250 MB. O código usa 50.000.000 bytes como teto conservador para o caminho direto e 250 MiB para o expandido. O caminho S3 exige a mesma região e continua sujeito ao limite expandido; o gate não inventa um segundo teto comprimido de Lambda para S3. [Limites Lambda](https://docs.aws.amazon.com/lambda/latest/dg/gettingstarted-limits.html), [upload direto ou via S3](https://docs.aws.amazon.com/lambda/latest/dg/troubleshooting-deployment.html), [região do bucket S3](https://docs.aws.amazon.com/lambda/latest/api/API_UpdateFunctionCode.html).

## Validação executada

- 11 testes novos do preflight e 4 testes já existentes do guard de runtime .NET 10 passaram em Python 3.12 via Docker: **15/15**.
- O ZIP sintético já preparado para Tenancy foi reutilizado, sem rebuild. O gate passou no modo S3 com SHA-256 `87d6857695f3d085c2b11f27f51c80c57e2ac2f52a890f769d73bc6fbf59dbfc`, tamanho comprimido de 67.766.628 bytes e tamanho expandido de 159.854.278 bytes. O runtimeconfig indicou `net11.0` e frameworks 11.0.1; o alvo observado foi `dotnet10` e o runtime candidato foi `provided.al2023`.
- A fixture de layer exercitou a soma do pacote com a layer e o bloqueio ao exceder o limite. O replay do ZIP real usou lista de layers vazia, pois é um pacote sintético local; não substitui o inventário das layers que seriam usadas no alvo Dev.
- O [alvo Dev consultado somente para leitura](https://docs.aws.amazon.com/lambda/latest/api/API_GetFunctionConfiguration.html), `vyracare-api-tenancy-dev`, permanece `dotnet10`, `Active`, com `LastUpdateStatus=Successful` e última alteração em 15/12/2026.

## Limites e próximo uso

O PR #31 foi integrado à branch `main`. O workflow `guard` passou antes do merge. Não existe execução de workflow pós-merge para o commit `97315bb24b0a4de6ed9ebabde466c2fff7df8127`: o filtro `push.branches` do workflow inclui apenas `fix/guard-managed-dotnet10` e `fix/guard-runtime-integration-test`, não `main`. O gate apenas analisa o conteúdo que o chamador fornece. O workflow de CD ainda precisa obter as informações de runtime por uma fonte autorizada e enumerar todas as layers finais. Política de retenção e existência do objeto S3 não são verificadas por esta ferramenta.

O ZIP citado é sintético, contém configuração fictícia e não é implantável. Nenhum bucket recebeu upload; não houve mudança de Lambda, layer, alias, IAM ou ambiente. Não houve validação no runtime Lambda gerenciado nem promoção para Dev, homologação ou produção.
