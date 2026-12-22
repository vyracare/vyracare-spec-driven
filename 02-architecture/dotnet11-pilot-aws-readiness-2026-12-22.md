# Reauditoria do piloto .NET 11 — 22/12/2026

## Estado observado

A verificação foi feita em 22/12/2026, sem criar ou alterar recursos AWS, parâmetros, secrets, funções Lambda, aliases ou tráfego.

- A <code>main</code> de <code>vyracare-infra-pipes-dot-net</code> está no commit <code>b26a3c3fe9e409f0871cee1288b8f19db812e117</code>.
- O PR [#42](https://github.com/vyracare/vyracare-infra-pipes-dot-net/pull/42) integrou o gate que rejeita ZIP simbólico ou fora do workspace, no commit squash <code>0c3bcab5e3f5a2132cc592a9b6e671876d20837d</code>.
- O PR [#46](https://github.com/vyracare/vyracare-infra-pipes-dot-net/pull/46) integrou as opções isoladas do piloto de lançamentos financeiros; os três checks da revisão rebaseada passaram. Isso não ativa o piloto de runtime .NET 11.
- O inventário AWS retornou 18 funções <code>vyracare-api-*</code>, todas com runtime <code>dotnet10</code> e pacote ZIP. A função <code>vyracare-dotnet11-pilot-dev</code> não existe.
- A consulta de metadados SSM para o prefixo <code>/vyracare/dotnet11-pilot-dev/</code> agora retorna lista vazia. A consulta não pediu nem expôs valores de parâmetros.
- O provider OIDC <code>token.actions.githubusercontent.com</code> está registrado na conta. As roles <code>vyracare-dotnet11-pilot-dev-deploy</code> e <code>vyracare-dotnet11-pilot-dev-exec</code> retornam <code>NoSuchEntity</code>.
- <code>s3:ListBuckets</code> não mostrou bucket dedicado com nome .NET 11. O bucket de state existente <code>vyracare-terraform-state-510253726006</code> está em <code>us-east-1</code>, com versionamento habilitado, bloqueio público completo e criptografia SSE-S3. Não foi aprovado um state key nem uma estratégia de locking para este piloto.

## Esteiras e escopo

O workflow genérico mantém um bloqueio de .NET 11 antes do checkout e da configuração de credenciais OIDC: [CD genérico](https://github.com/vyracare/vyracare-infra-pipes-dot-net/blob/b26a3c3fe9e409f0871cee1288b8f19db812e117/.github/workflows/cd-generic-dot-net.yml#L135). A etapa de configuração OIDC está mais abaixo no mesmo workflow.

A esteira [dotnet11-release-path.yml](https://github.com/vyracare/vyracare-infra-pipes-dot-net/blob/b26a3c3fe9e409f0871cee1288b8f19db812e117/.github/workflows/dotnet11-release-path.yml) roda validações de Terraform com <code>terraform init -backend=false</code>, testes estáticos e gates de empacotamento. Ela não cria credenciais AWS, não faz apply, não publica artefato nem invoca Lambda.

Os checks finais de CI da branch que originou o PR #46 foram:

- [validate-dotnet11-release-path](https://github.com/vyracare/vyracare-infra-pipes-dot-net/actions/runs/50910785135)
- [validate](https://github.com/vyracare/vyracare-infra-pipes-dot-net/actions/runs/50910785104)
- [guard](https://github.com/vyracare/vyracare-infra-pipes-dot-net/actions/runs/50910785042)

Esses resultados validam código e contratos estáticos. Não são evidência de um artefato .NET 11 executado em Lambda.

## Itens que exigem preparação e autorização administrativa

1. Criar ou aprovar os três parâmetros SecureString dedicados sob <code>/vyracare/dotnet11-pilot-dev/</code> para Mongo, JWT e chave interna, e registrar os ARNs sem divulgar os valores.
2. Definir as chaves KMS correspondentes e as permissões <code>ssm:GetParameter</code>/<code>kms:Decrypt</code> mínimas para a execution role.
3. Provisionar a deployment role e a execution role do piloto. Restringir trust OIDC à conta/provedor existente, ao repositório <code>vyracare/vyracare-api-tenancy</code>, ao Environment <code>dotnet11-dev-pilot</code> e à branch <code>develop</code>.
4. Aprovar um bucket privado, versionado e criptografado para o artefato e respectivas permissões de upload/leitura de uma versão imutável.
5. Aprovar o backend remoto Terraform: state key exclusivo e locking compatível com o Terraform 1.9.2 configurado pela esteira.
6. Construir uma esteira de release dedicada ao root isolado, com gate manual/Environment protegido, plan/apply explícitos, staging do artefato por checksum, smoke no alias candidato e rollback. O workflow genérico não pode ser usado para essa ativação.

Até a preparação, implantação e smoke isolados serem aprovados, manter as seis APIs em <code>net10.0</code> e os runtimes Lambda existentes em <code>dotnet10</code>. Não promover para homologação ou produção com base apenas nesses checks.

## Referências de implementação

- [Root Terraform isolado](https://github.com/vyracare/vyracare-infra-pipes-dot-net/tree/b26a3c3fe9e409f0871cee1288b8f19db812e117/infra-dotnet11-pilot)
- [README do piloto e pré-requisitos](https://github.com/vyracare/vyracare-infra-pipes-dot-net/blob/b26a3c3fe9e409f0871cee1288b8f19db812e117/infra-dotnet11-pilot/README.md)
- [PR #42 — gate do pacote](https://github.com/vyracare/vyracare-infra-pipes-dot-net/pull/42)
- [PR #46 — parâmetros de rollout financeiro](https://github.com/vyracare/vyracare-infra-pipes-dot-net/pull/46)
