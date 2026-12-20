# Auditoria de leitura das roles Native Federation — 20/12/2026

## Escopo e método

Foi feita uma leitura somente de configuração na conta AWS `510253726006`, região `us-east-1`. A consulta `iam:GetAccountAuthorizationDetails` identificou 34 roles com prefixos `vyracare-native-shell-` ou `vyracare-nf-`; também foram lidos os documentos de trust OIDC e as policies inline. Nenhuma role ou policy foi alterada.

## Achados

- Há três roles de publicação do shell (`dev`, `hml`, `production`) e 30 roles dos cinco remotos, divididas em upload e promoção em cada um dos três ambientes. Há ainda uma role de manutenção de objetos de fixtures sintéticas em Dev.
- As trusts OIDC restringem o `sub` a repositório e environment e restringem `job_workflow_ref` a workflows reutilizáveis fixados por SHA. As revisões observadas diferem por ambiente; a evidência de cada piloto continua vinculada às execuções de upload e promoção já registradas em `native-promocao-producao-2026-12-18.md` e `native-promocao-rollback-webview-hml-2026-12-17.md`.
- As 34 roles não têm policy gerenciada anexada nem permissions boundary. Cada role tem somente uma policy inline. As 30 roles de upload/promoção autorizam leitura e escrita em três recursos específicos de S3/CloudFront por ambiente, sem recurso literal `*`; os padrões de objetos ficam sob os prefixos do bucket/environment. As três roles do shell também limitam atualização do índice a `If-Match` e criação de artefatos a `If-None-Match`. A role de manutenção só autoriza `s3:DeleteObjectVersion` nos recursos declarados para fixtures sintéticas.
- A inspeção por nome não encontrou uma role de auditoria Native separada. A role de manutenção de fixtures não substitui uma role de auditoria.
- A chamada real `access-analyzer:ListAnalyzers` foi negada com `AccessDeniedException` para `local_aws_user`. Isso impede verificar findings do Access Analyzer. O acesso de CloudTrail já constava como negado na evidência anterior `native-cache-retencao-iam-2026-12-18.md`.

## Limites

Esta inspeção comprova o inventário estático das policies de identidade, das boundaries e das trusts. Ela não comprova sozinha a permissão efetiva na sessão OIDC, o efeito de policies de recurso, SCPs ou eventuais findings do Access Analyzer. As execuções reais de upload/promoção estão registradas nas evidências de HML e produção indicadas acima; a auditoria independente dos eventos e uma role de auditoria dedicada continuam pendentes. Não se ampliou IAM nem se contornou o `AccessDenied`.

## Comandos de leitura usados

- `aws iam list-roles` para enumerar os prefixos Native.
- `aws iam get-account-authorization-details --filter Role` para policies gerenciadas, inline e permissions boundaries.
- `aws iam get-role` e `aws iam get-role-policy` para trusts e statements das policies inline.
- `aws accessanalyzer list-analyzers` para consultar o estado do Access Analyzer; a chamada foi negada.
