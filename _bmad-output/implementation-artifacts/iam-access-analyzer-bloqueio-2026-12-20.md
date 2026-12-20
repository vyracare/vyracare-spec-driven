# Acesso ao IAM Access Analyzer em 20/12/2026

## Resultado do teste

A identidade AWS local `local_aws_user` conseguiu consultar as funções Lambda, mas a chamada somente de leitura `aws accessanalyzer list-analyzers --region us-east-1` foi negada. O erro informa falta de permissão identity-based `access-analyzer:ListAnalyzers` no escopo do analisador da conta `510253726006`. Não foi possível listar analisadores ou findings, e nenhuma política IAM foi alterada.

## Permissão mínima para retomar a auditoria

Um administrador AWS pode conceder ao usuário, grupo ou role usado pelo CLI somente leitura para:

```json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Sid": "ListAccessAnalyzers",
      "Effect": "Allow",
      "Action": "access-analyzer:ListAnalyzers",
      "Resource": "*"
    },
    {
      "Sid": "ReadAccessAnalyzerFindings",
      "Effect": "Allow",
      "Action": "access-analyzer:ListFindings",
      "Resource": "arn:aws:access-analyzer:us-east-1:510253726006:analyzer/*"
    }
  ]
}
```

`ListFindingsV2` também usa a ação IAM `access-analyzer:ListFindings`. A primeira permissão usa `Resource: "*"` porque `ListAnalyzers` não define tipo de recurso obrigatório; a leitura de findings pode ser limitada aos ARNs dos analyzers. Não são necessárias permissões de criar, alterar ou excluir analisadores para esta auditoria. [Referência de autorização da AWS](https://docs.aws.amazon.com/service-authorization/latest/reference/list_accessanalyzer.html), [API ListFindings](https://docs.aws.amazon.com/access-analyzer/latest/APIReference/API_ListFindings.html).

Depois da concessão, repetir:

```powershell
aws accessanalyzer list-analyzers --region us-east-1
aws accessanalyzer list-findings-v2 --analyzer-arn <ARN_DO_ANALISADOR> --region us-east-1
```

O segundo comando deve ser executado para os analyzers relevantes, sem modificar findings. A auditoria só pode ser marcada como concluída após obter e revisar os resultados.


## Rechecagem em 20/12/2026

O comando de leitura aws accessanalyzer list-analyzers foi repetido com a identidade local_aws_user depois das alterações de billing do GitHub. A AWS manteve AccessDenied: falta access-analyzer:ListAnalyzers em uma identity-based policy. Não foi feita alteração IAM nesta rechecagem. A permissão mínima documentada continua pendente de conceder por um administrador AWS.