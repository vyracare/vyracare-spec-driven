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

Os callers das APIs ainda precisam optar explicitamente pelo modo custom e fornecer o `lambda-assembly-name` correto. A release path não altera a target framework ou dependências de nenhum backend e não promove .NET 11 automaticamente. As versões .NET 10 gerenciadas continuam sendo o padrão nos três ambientes.

O preflight do nome da função final e da branch `develop` foi movido para antes de `AssumeRole` no commit `093078d`, com teste de ordem no template. O head `093078d` passou os dois checks remotos: [validate-dotnet11-release-path](https://github.com/vyracare/vyracare-infra-pipes-dot-net/actions/runs/50664570852) e [guard](https://github.com/vyracare/vyracare-infra-pipes-dot-net/actions/runs/50664570888). Depois, o head `e9b3eb9` removeu a permissão global de token OIDC do workflow reutilizável para manter o escopo dos callers managed; sua CI aguarda nova execução. O caller precisa declarar `id-token: write` apenas se optar pelo modo custom. O workflow só chama `configure-aws-credentials` com `role-to-assume` no opt-in custom. O caminho managed continua consumindo `AWS_ACCESS_KEY_ID`/`AWS_SECRET_ACCESS_KEY`; esses secrets passaram a opcionais no contrato para aceitar o caminho OIDC, mas os callers managed que já os enviam não precisam mudar. O step de publicação normal que atualiza `live` é condicionado ao runtime managed; o rollback custom altera apenas `dotnet11-pilot`.

A API GitHub consultada nesta rodada informa plano organizacional `free`; consulta a rulesets retornou 403 informando que requer GitHub Team, e proteção de branch privada retornou 403 informando que requer GitHub Pro. A organização tem somente um membro, portanto não há reviewer independente para demonstrar revisão formal. O orçamento de Actions de US$ 10 habilita consumo de Actions, mas não altera o plano da organização nem habilita as proteções/revisões pagas. O PR de infraestrutura permanece aberto, sem merge e sem review formal registrada.
A execução AWS ainda precisa confirmar: build da imagem de extração de ICU usando o digest/NEVRA fixados, upload S3 e retorno de `VersionId`/checksum, atualização de `$LATEST`, criação do alias candidato, resposta HTTP 200 do `GET /health` e que o alias `live` permaneceu no número de versão anterior. Um teste real negativo também deve verificar que o alias piloto volta à versão anterior (ou é removido no primeiro uso). O S3 e Terraform remoto introduzem estado operacional; qualquer rollback precisa reconciliar o state no próximo run.

## Observação da primeira execução CI

A primeira execução do workflow de validação falhou no `terraform test` com Terraform 1.9.2: `filesize` não é uma função disponível nessa versão, e o teste de runtime gerenciado avaliava `fileexists("")` mesmo com o runtime custom desativado. O gate Python já mede os tamanhos comprimido e expandido; removi a chamada `filesize` do HCL e deixei a inspeção do caminho ZIP dentro do ramo lazy de runtime custom. O comando Python também foi ajustado para executar em `infra-generic`. A segunda execução chegou a falhar antes dos testes por `terraform fmt -check`; o HCL foi formatado. Na execução posterior do head `af187182`, passaram os dois jobs; o head `093078d` também passou ambos. O head atual `e9b3eb9` contém uma alteração de escopo de permissões e aguarda CI remota. As execuções verdes citadas validam HCL mockado e gates de pacote/template; nenhuma delas executa uma Lambda AWS.
## Limites e decisão

O código é um release path experimental para Dev, não autorização de promoção nem evidência de produção. Não houve `terraform apply`, upload, invocação Lambda, alteração de role, deploy ou promoção de ambiente nesta rodada. O head atual aguarda CI remota após a mudança de escopo de permissões e ainda precisa da revisão exigida pelo processo. A revisão formal independente está bloqueada pelo plano/quantidade de membros descritos acima. Antes de ativar o primeiro piloto, revisar a role OIDC, IAM mínimo, política de retenção do bucket, SBOM/scan do ZIP e compatibilidade da API real. HML e produção permanecem no runtime managed .NET 10 até decisão posterior e validações próprias.
