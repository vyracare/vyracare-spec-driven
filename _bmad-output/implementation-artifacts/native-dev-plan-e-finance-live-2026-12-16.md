# Validação do piloto Native e dos pacotes Financeiro em 16/12/2026

## Native Federation

A revisão `d631b65bccb4d944432ea7ac5ce29686beb49632` da branch experimental de infraestrutura passou em `terraform validate` e nos dez testes do provedor simulado, usando Terraform 1.15.6 e AWS provider 5.100.0.

Em um diretório isolado, o plano de Dev consultou a identidade AWS e propôs sete criações, zero alterações e zero exclusões. Os recursos propostos são bucket S3, bloqueio de acesso público, versionamento, política do bucket, distribuição CloudFront, controle de acesso à origem e política de resposta. A função de manutenção no plano era um ARN fictício da conta de destino. Nenhum recurso foi criado, e o plano com esse ARN foi descartado após a conferência.

O simulador IAM retornou `allowed` para as ações consultadas de criação de bucket, configuração de bloqueio público, versionamento e política de bucket, criação da distribuição e de suas políticas, e criação e configuração da role de manutenção. A simulação usou o usuário local. A confiança e as permissões combinadas das roles do GitHub Actions permanecem por validar.

O inventário não encontrou o alvo e as roles do piloto. As distribuições atuais consultadas têm fallback de 403 e 404 para `index.html`. Para o piloto de Dev, ainda é necessário disponibilizar a identidade de manutenção e as permissões de upload e promoção para um alvo isolado, antes de validar publicação e reversão.

## Pacotes Financeiro em execução

A conferência foi feita nos arquivos `Vyracare.Api.Finance.deps.json` dos ZIPs das versões atendidas pelo alias `live`. A tabela registra a dependência encontrada nos pacotes implantados.

| Ambiente | Versão Lambda | Runtime | Microsoft.Bcl.Cryptography |
| --- | --- | --- | --- |
| Dev | 15 | dotnet10 | 10.0.16 |
| HML | 22 | dotnet10 | 10.0.16 |
| Prod | 8 | dotnet10 | 10.0.16 |

A versão 10.0.16 é a correção indicada para a série 10 no [aviso da Microsoft](https://github.com/dotnet/runtime/security/advisories/GHSA-jhxf-6qff-p2jg). O aviso NU1903 observado inicialmente veio de checkouts antigos. A inspeção não fez deploy nem alterou as versões ativas.
