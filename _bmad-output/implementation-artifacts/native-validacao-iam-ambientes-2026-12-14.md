# Preparação da validação IAM por ambiente — 14/12/2026

O [PR experimental #12](https://github.com/vyracare/vyracare-infra-pipes-angular/pull/12) prepara uma consulta somente de leitura ao IAM Access Analyzer para 12 documentos sintéticos: políticas de confiança e permissões das funções de upload e promoção em dev, homologação e produção. O desenho de homologação usa uma referência de release específica; a ferramenta não cria nem altera recursos IAM.

Os testes locais verificaram a cobertura dos 12 documentos, rejeição de erros e avisos de segurança, falha fechada em resposta inválida e propagação de acesso negado. A [esteira experimental 49280297273](https://github.com/vyracare/vyracare-infra-pipes-angular/actions/runs/49280297273) executa os testes offline; não chama AWS nem faz deploy.

Uma tentativa local de `access-analyzer:ValidatePolicy` em `us-east-1` retornou `AccessDeniedException`. Nenhum documento foi considerado validado pelo serviço e nenhuma permissão foi modificada. Para executar a consulta é necessário acesso autorizado a essa operação; mesmo após sua execução, permanecem necessárias revisão das permissões combinadas reais, concorrência e rotação de confiança, testes autenticados de federação e rollback.

A [documentação da AWS sobre chaves OIDC do GitHub](https://docs.aws.amazon.com/IAM/latest/UserGuide/reference_policies_iam-condition-keys.html) descreve os claims `ref` e `job_workflow_ref` usados no desenho. Isso não substitui uma execução real da validação nem prova a efetividade das permissões configuradas.
