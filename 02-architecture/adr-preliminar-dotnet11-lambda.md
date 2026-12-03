# ADR preliminar: pacote .NET 11 para AWS Lambda

Data: 03/12/2026. Estado: **proposta, sem autorização técnica de promoção**. Referências: [plano executável](./plano-executavel-native-federation-dotnet11.md) e [piloto de procedimentos](./dotnet11-piloto-procedimentos.md).

## Contexto

A revisão local de `vyracare-infra-pipes-dot-net` no commit `e34f099408bfb11a80347302c9e7cbe719efa2b4` mostra, em `infra-generic/main.tf`, runtime `dotnet10`, arquivo ZIP criado pelo Terraform, publicação de versão e alias `live` usado pela integração API Gateway. Os workflows genéricos da mesma cópia usam SDK 10.0.404 e publicam framework-dependent. A cópia também contém alterações preexistentes em outros arquivos; não foram alteradas neste levantamento. Isso é uma observação da revisão local, não confirmação do estado implantado em todos os ambientes.

O piloto self-contained .NET 11 com `provided.al2023` funcionou em Lambda real, API Gateway e MongoDB sintético; há limitações e pendências descritas no relatório. O ZIP experimental de 67.890.421 bytes requer S3 para upload, por exceder o limite de 50 MB da API Lambda. O limite descompactado de 250 MB inclui camadas e runtime. Fontes: [quotas Lambda](https://docs.aws.amazon.com/lambda/latest/dg/gettingstarted-limits.html).

## Alternativas

| Critério | ZIP e runtime próprio | Imagem de contêiner |
| --- | --- | --- |
| Compatibilidade com função ZIP atual | Mesmo tipo de pacote; runtime e artefato ainda requerem mudança coordenada, teste e revisão de Terraform. | A AWS exige função nova para mudar tipo de pacote; integração e roteamento precisam de plano próprio. |
| Artefato | S3 versionado, hash, `bootstrap` executável, runtime e ICU incluídos; sujeito ao limite descompactado. | Imagem com cliente do runtime e dependências; publicar em ECR na mesma região, com digest imutável e controle de acesso. |
| Segurança e manutenção | Recompilar e publicar runtime, ICU e aplicação após correções; SBOM e varredura dos componentes do ZIP. | Reconstruir e publicar imagem após correções de base e dependências; varredura por digest, ECR e política de retenção. |
| Reversão | Versões publicadas e alias são candidatos, sujeitos a teste real de compatibilidade e reconciliação Terraform. | Alternar integração/tráfego para função anterior, com permissões e infraestrutura conservadas; não comprovado no piloto. |
| Evidência | Health, autenticação e CRUD/isolamento sintético passaram na Lambda real; carga e rollback pendentes. | Testada localmente no emulador; Lambda real, custos e rollback não comparados. |

A AWS confirma que não é possível mudar o tipo de pacote de uma função existente e que imagens Lambda devem estar no ECR da mesma região: [imagens Lambda](https://docs.aws.amazon.com/lambda/latest/dg/images-create.html).

## Proposta e gates

Continuar o piloto pelo ZIP, sem decisão definitiva, pois é o caminho com mais evidência e preserva o tipo de pacote observado. Não substituir o workflow atual simplesmente trocando `dotnet10` por `provided.al2023`: exige build reproduzível self-contained, ICU rastreável e atualizável, empacotamento com permissões corretas, artefato imutável em S3 e atualização de runtime/código tratada de forma coordenada. Validar também limites do artefato e reprodutibilidade em Linux.

Antes de qualquer implantação: revisar dependências, SBOM/licenças, patches e IAM; comparar desempenho e custos com a baseline, estabelecer limites antes de medir; testar falhas de Mongo, concorrência, dados e contratos; testar publicação de versão, integração ao alias, reversão e comportamento do Terraform. Configurações IAM/SSM e CORS devem ser equivalentes e restritas a cada ambiente. Para testes em VPC, reter a role de execução até a ENI ser efetivamente removida. Evidência e revisão independentes devem preceder a promoção dev → hml → prod.

A proposta não conclui que o rollback por alias já funciona, não aprova o uso de ZIP em produção, nem pressupõe disponibilidade de imagem ECR. Implantar imagem ou mudar tipo de pacote exigiria decisão e infraestrutura adicional.