# Candidato sintético .NET 11 de Tenancy e verificação do alvo Dev

**Data:** 16/12/2026  
**Escopo:** preparação local de pacote sintético; consulta somente leitura ao alvo Dev  
**API:** `vyracare-api-tenancy`

## Pacote preparado

O commit experimental integrado pelo PR #37 (`546370e2e615d19064791a77df8c8424115ca41b`) foi publicado em contêiner Linux com a imagem `mcr.microsoft.com/dotnet/sdk:11.0.101` usando RID `linux-x64` e modo self-contained. Em seguida, foi aplicado o script `stage_dotnet11_synthetic.py` da infraestrutura fixada no commit `328baeee9c9943c67fcc9ead26a86c91b6a0e277`.

O diretório sintético passou a validação estrutural e foi compactado. A inspeção do ZIP confirmou bootstrap ELF executável e configuração JWT/Mongo sintética.

- Arquivo local: `%TEMP%\vyracare-dotnet11-tenancy-candidate-20261216-artifact\vyracare-api-tenancy-dotnet11-synthetic-546370e2.zip`
- Tamanho: `67,766,628` bytes
- SHA-256: `87d6857695f3d085c2b11f27f51c80c57e2ac2f52a890f769d73bc6fbf59dbfc`
- Manifesto: [dotnet11-tenancy-dev-target-manifest-2026-12-16.json](dotnet11-tenancy-dev-target-manifest-2026-12-16.json)

Este ZIP é **somente um pacote sintético de validação**: contém `appsettings.json` com issuer, audience e banco fictícios. Está marcado como `deployable: false`, não foi enviado à AWS e não deve ser implantado.

## Checagem somente leitura do alvo

Em 16/12/2026, `aws lambda get-function-configuration` para `vyracare-api-tenancy-dev` em `us-east-1` retornou `Runtime=dotnet10`, `Version=$LATEST`, `State=Active` e `LastUpdateStatus=Successful`. A listagem direcionada por nomes `vyracare`, `dotnet11` e `pilot` encontrou as funções Vyracare com runtime `dotnet10` e nenhuma função identificada como piloto isolado .NET 11.

Isso confirma que o alvo Dev existente não está pronto para receber este pacote e que não há evidência de um piloto isolado já utilizável. A consulta não tenta inferir recursos com nomes não relacionados à aplicação.

## CI e acesso ao checkout de Tenancy

Os workflows pós-merge do PR experimental #37 concluíram com sucesso no commit `546370e2e615d19064791a77df8c8424115ca41b`: [recovery em emuladores #49785060763](https://github.com/vyracare/vyracare-api-tenancy/actions/runs/49785060763) e [package-synthetic #49785061378](https://github.com/vyracare/vyracare-api-tenancy/actions/runs/49785061378). Ambos validaram cenários sintéticos, sem deploy.

O PR [Authentication #112](https://github.com/vyracare/vyracare-api-authentication/pull/112) continua dependendo do segredo dedicado `TENANCY_READ_TOKEN`, com somente leitura de conteúdo no repositório `vyracare-api-tenancy`. A instalação GitHub disponível para esta sessão tem seleção de todos os repositórios; ela não é uma credencial de Actions restrita a esse repositório. Não reutilizei o token local amplo nem copiei credencial para secrets.

## Limites e bloqueios

- A criação temporária de um piloto AWS foi rejeitada automaticamente anteriormente; não foi repetida nem contornada.
- Não houve deploy, publicação de pacote, alteração de alias, IAM, Lambda, S3 ou ambiente.
- Não houve validação no runtime Lambda gerenciado.
- Para avançar, ainda é preciso disponibilizar um alvo .NET 11 isolado autorizado com dados sintéticos e uma credencial de checkout `TENANCY_READ_TOKEN` dedicada e de privilégio mínimo.

