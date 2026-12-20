# .NET 11 Dev candidate release path — 20/12/2026

## Escopo e estado

Foi preparado no repositório `vyracare-infra-pipes-dot-net`, branch `experiment/dotnet11-dev-pilot-release-path`, um caminho opcional para candidato .NET 11 no Lambda. O caminho mantém `managed-dotnet10` como padrão. O modo `dotnet11-custom-al2023` só aceita a branch `develop` e função com sufixo `-dev`.

A mudança implementa a publicação self-contained `linux-x64`, estágio de `bootstrap` e ICU local, inspeção do ZIP, seleção de envio direto até 50 MiB ou S3 acima do limite, objeto versionado por digest, runtime `provided.al2023`, alias isolado `dotnet11-pilot`, health invoke e restauração/remoção do alias candidato em falha. O alias `live` recebe a versão anterior explicitamente e continua sendo o destino do API Gateway.

## Evidência local

- `terraform fmt -check -recursive`: passou.
- `terraform init -backend=false -input=false -lockfile=readonly`: passou usando AWS Provider 6.59.0 e Archive Provider 2.8.0.
- `terraform validate -no-color`: passou.
- `terraform test -no-color`: 7 testes passaram, incluindo o caminho managed .NET 10 e plano mockado `provided.al2023` com S3 versionado e alias live fixado.
- 15 testes Python passaram em `python:3.13-alpine` com Docker `--network none`, incluindo limites do pacote, staging sem `appsettings*.json`, tamanho, digest, branch e assertions do template CD/S3.
- `git diff --check`: passou.

Esses checks validam HCL com AWS provider mockado, lógica local e presença/forma do caminho CD. Não executam a action reutilizável com credenciais reais, não criam recursos AWS, não invocam Lambda e não demonstram permissão efetiva de IAM.

## Bloqueios operacionais para um futuro piloto Dev

O workflow para antes de qualquer acesso AWS do piloto se o secret `AWS_DEPLOY_ROLE_ARN` não for fornecido. O repositório caller também precisa permitir `id-token: write`; a role deve confiar somente nos repositórios/refs de API autorizados em `develop`. A role OIDC precisa ter acesso ao backend de state Terraform e ações limitadas para API Gateway, Lambda (função, versões e aliases), IAM `PassRole`/role e políticas de execução, CloudWatch Logs, SSM Parameter Store e bucket versionado de artefatos. A policy precisa ser revisada contra os nomes e ARNs reais; estes testes não a simulam.

Revisei os seis workspaces locais de API: os workflows de deploy usam `secrets: inherit`, e os arquivos de deploy inspecionados declaram `id-token: write`. Assim o caminho managed pode manter os secrets herdados e não requer alteração de caller. Esses workspaces estão em branches de feature e não confirmei os atuais `origin/main` remotos dos seis; a conclusão é sobre o contrato do workflow e os arquivos locais inspecionados, não uma auditoria de cada branch remota atual.\n\nOs callers das APIs ainda precisam optar explicitamente pelo modo custom e fornecer o `lambda-assembly-name` correto. A release path não altera a target framework ou dependências de nenhum backend e não promove .NET 11 automaticamente. As versões .NET 10 gerenciadas continuam sendo o padrão nos três ambientes.

O preflight do nome final da função e da branch `develop` roda antes de `AssumeRole` (commit `093078d`). Depois, o commit `e9b3eb9` retirou `id-token: write` global do workflow reutilizável: somente um caller que opta pelo runtime custom precisa declarar essa permissão. As chamadas managed existentes continuam usando os secrets `AWS_ACCESS_KEY_ID`/`AWS_SECRET_ACCESS_KEY` já fornecidos; não precisam alterar os secrets nem permissões. A única etapa que assume a role OIDC roda no modo custom, após validar branch e função Dev. O step normal que atualiza `live` é condicionado ao modo managed; no modo custom o alias `live` fica fixado e o rollback mexe apenas em `dotnet11-pilot`. No head atual `e9b3eb9`, os checks [validate-dotnet11-release-path](https://github.com/vyracare/vyracare-infra-pipes-dot-net/actions/runs/50664883604) e [guard](https://github.com/vyracare/vyracare-infra-pipes-dot-net/actions/runs/50664883621) passaram.

A API GitHub consultada nesta rodada informa plano organizacional `free`; consulta a rulesets retornou 403 informando que requer GitHub Team, e proteção de branch privada retornou 403 informando que requer GitHub Pro. A organização tem somente um membro, portanto não há reviewer independente para demonstrar revisão formal. O orçamento de Actions de US$ 10 habilita consumo de Actions, mas não altera o plano da organização nem habilita as proteções/revisões pagas. O PR #37 foi integrado em 20/12/2026 no merge SHA `703ced3d1b7c1473d1ac15a748d89e90afa3a8a4`, com autorização prévia do usuário, embora sem review independente formal. Os checks verdes do head `e9b3eb9` foram `validate-dotnet11-release-path` (#50664883604) e `guard` (#50664883621).
A execução AWS ainda precisa confirmar: build da imagem de extração de ICU usando o digest/NEVRA fixados, upload S3 e retorno de `VersionId`/checksum, atualização de `$LATEST`, criação do alias candidato, resposta HTTP 200 do `GET /health` e que o alias `live` permaneceu no número de versão anterior. Um teste real negativo também deve verificar que o alias piloto volta à versão anterior (ou é removido no primeiro uso). O S3 e Terraform remoto introduzem estado operacional; qualquer rollback precisa reconciliar o state no próximo run.

## Observação da primeira execução CI

A primeira execução do workflow de validação falhou no `terraform test` com Terraform 1.9.2: `filesize` não é uma função disponível nessa versão, e o teste de runtime gerenciado avaliava `fileexists("")` mesmo com o runtime custom desativado. O gate Python já mede os tamanhos comprimido e expandido; removi a chamada `filesize` do HCL e deixei a inspeção do caminho ZIP dentro do ramo lazy de runtime custom. O comando Python também foi ajustado para executar em `infra-generic`. A segunda execução chegou a falhar antes dos testes por `terraform fmt -check`; o HCL foi formatado. Na execução posterior do head `af187182`, passaram os dois jobs. O head `093078d` passou após o preflight; o head mais recente `e9b3eb9` passou ambos os jobs novamente (runs #50664883604 e #50664883621). São validações mockadas/de pacote; nenhuma delas executa uma Lambda AWS.
## Limites e decisão

O código é um release path experimental para Dev, não autorização de promoção nem evidência de produção. Não houve `terraform apply`, upload, invocação Lambda, alteração de role, deploy ou promoção de ambiente nesta rodada. O caminho de código está integrado, mas não houve deploy nem piloto AWS. A revisão formal independente permanece bloqueada pelo plano/quantidade de membros descritos acima; o merge ocorreu por autorização prévia do usuário. Antes de ativar o primeiro piloto, revisar a role OIDC, IAM mínimo, política de retenção do bucket, SBOM/scan do ZIP e compatibilidade da API real. HML e produção permanecem no runtime managed .NET 10 até decisão posterior e validações próprias.
