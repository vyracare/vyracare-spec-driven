# Evidência de preflight local do pacote financeiro .NET 11

- **Data:** 16/12/2026 (BRT)
- **API:** `vyracare-api-finance`
- **Escopo:** compilação e verificação local de um pacote sintético com o gate de ZIP Lambda. Nenhum código de aplicação foi alterado nesta etapa.

## Fonte e build

- Branch experimental `experiment/dotnet11-finance`, commit `43ddcc0e5e4e8e67d935a8872be6bff732ea0c04` (merge do [PR #45](https://github.com/vyracare/vyracare-api-finance/pull/45)).
- Imagem Docker `mcr.microsoft.com/dotnet/sdk:11.0.101` (ID local `sha256:6a14ece77c00a311b43289dd63ba7ae5aec70242374648fb9c32e629a1434f7d`).
- Publicação executada para `linux-x64`, self-contained, com `RuntimeFrameworkVersion=11.0.1`; build concluído.
- O `dotnet list Vyracare.Api.Finance.csproj package --include-transitive --vulnerable` restaurou a partir do NuGet e não encontrou pacotes vulneráveis no estado atual da branch.
- O estado atual já declara `Microsoft.AspNetCore.Authentication.JwtBearer` 11.0.1 e `Microsoft.Bcl.Cryptography` 11.0.1.

Um build exploratório inicial usou a ref local antiga `28b1fe7` e emitiu NU1903 para `Microsoft.Bcl.Cryptography` 10.0.2 (GHSA-jhxf-6qff-p2jg). Após atualizar a ref para o merge #45 (`43ddcc0`), o pacote direto estava em 11.0.1 e a nova varredura confirmou ausência de pacotes vulneráveis. Nenhum pin ou alteração de dependência foi criado nesta etapa.

## Empacotamento e gate

O staging foi feito com `stage_dotnet11_synthetic.py` da infraestrutura no commit `047cdb3c094fa9cb20157faae880bdc02cb498e6`. O script remove os arquivos `appsettings*.json` do build e cria um `appsettings.json` com valores sintéticos. O ZIP, portanto, é um artefato local de validação e **não é implantável**.

O preflight foi executado com `validate_lambda_zip_preflight.py` do commit `bf642169f05cfe6f6b675ec4d95feee7f1301d23` (código do [PR #31](https://github.com/vyracare/vyracare-infra-pipes-dot-net/pull/31)). Resultado: **pass**.

| Medida | Resultado |
| --- | ---: |
| Arquivos no staging | 372 |
| Tamanho ZIP | 67.984.593 bytes |
| SHA-256 | `ec202a5eb9391988c32213596d216c7f464a2eb4baa016c25cc19f6a7a330698` |
| Tamanho expandido | 159.883.105 bytes |
| Quota expandida (pacote + layers) | 262.144.000 bytes (250 MiB) |
| Runtimeconfig | `net11.0`, .NET / ASP.NET Core 11.0.1 |
| Runtime candidato | `provided.al2023` |

O manifesto selecionou o caminho S3 de mesma região porque o ZIP ultrapassa o teto conservador de 50.000.000 bytes do upload direto. A região foi preenchida como `us-east-1` para função e bucket no manifesto de teste; nenhum bucket ou objeto S3 foi consultado, criado ou usado. A medição expandida ficou abaixo da quota e a lista de layers foi `[]`.

## Alvo Dev e limites da evidência

Uma consulta AWS somente leitura em 16/12/2026 retornou `vyracare-api-finance-dev` como runtime `dotnet10`, estado `Active`, `LastUpdateStatus=Successful` e zero layers anexadas. Esses valores foram usados apenas para preencher o alvo declarado no manifesto.

Esta evidência **não** demonstra compatibilidade com o runtime Lambda gerenciado, upload S3, configuração de bucket, publicação, recuperação em Lambda real, nem rollback. Não houve mutação AWS, alteração de alias/layer/IAM, implantação ou promoção de ambiente. O build e o gate são locais; não foi executado workflow remoto nesta etapa.
