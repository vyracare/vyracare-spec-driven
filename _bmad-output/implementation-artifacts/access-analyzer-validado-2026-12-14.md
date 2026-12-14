# Acesso ao IAM Access Analyzer e validação sintética — 14/12/2026

A identidade local `local_aws_user` executou `accessanalyzer validate-policy` com sucesso na região us-east-1, após a negativa registrada anteriormente. A consulta de teste retornou lista vazia de findings; não foi investigada nem alterada a política que concedeu o acesso.

A ferramenta experimental de revisão executou a validação AWS de 12 documentos sintéticos: políticas de permissões e confiança para upload e promoção em dev, hml e production. Não foram retornados findings dos tipos ERROR ou SECURITY_WARNING. Os seis documentos de permissões receberam WARNING `WILDCARD_WITHOUT_LIKE_OPERATOR`; os seis documentos de confiança receberam SUGGESTION `CONFIRM_AUDIENCE_CLAIM_TYPE`.

A condição `s3:if-none-match` usa `StringEquals` com `*` como valor literal de precondição de criação, e não necessariamente como padrão de correspondência; não alterar automaticamente para `StringLike`, pois isso muda a semântica. A política de confiança usa `StringEquals` para a audiência sem qualificador. Ambas as observações requerem revisão e teste das políticas reais e suas permissões combinadas. A validação sintética não comprova AssumeRole real, bucket, proteção do ponteiro, concorrência ou rollback. Nenhum recurso IAM foi modificado por estes testes.

O bloqueio específico de `ValidatePolicy` foi removido para a identidade consultada. A rejeição anterior da criação de recursos temporários para o piloto Lambda (`blocked by policy`) é separada e permanece pendente. Também falta dispositivo Android para o ensaio WebView.