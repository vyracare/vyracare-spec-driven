# Diagnóstico de acesso AWS e CORS — 14/12/2026

A identidade AWS local consultada é `arn:aws:iam::510253726006:user/local_aws_user`. A simulação IAM da ação `access-analyzer:ValidatePolicy` retornou `implicitDeny`. O usuário não apresentou permissions boundary na consulta. Ao acrescentar apenas a política abaixo à simulação, a decisão para a ação passou a `allowed`; nenhuma política foi anexada ou alterada. A simulação não substitui uma chamada real nem garante que todas as políticas organizacionais e condições permitam a operação.

```json
{
  "Version": "2012-10-17",
  "Statement": [{
    "Effect": "Allow",
    "Action": "access-analyzer:ValidatePolicy",
    "Resource": "*"
  }]
}
```

Um administrador da conta pode avaliar e anexar esta política específica ao usuário ou fornecer um papel apropriado; depois, executar novamente a validação de documentos sintéticos e verificar findings. Se o acesso ainda for negado, conferir SCPs, denies explícitos e contexto da sessão. Não são solicitadas permissões de criação ou alteração de recursos para essa consulta. Referências: [validação de políticas](https://docs.aws.amazon.com/IAM/latest/UserGuide/access-analyzer-policy-validation.html) e [limites do simulador IAM](https://docs.aws.amazon.com/IAM/latest/UserGuide/access_policies_testing-policies.html).

A tentativa anterior de criar recursos temporários para o piloto Lambda recebeu rejeição da revisão automática `blocked by policy`, sem razão adicional. Ela não é uma resposta IAM AccessDenied; conceder a política acima não garante liberar essa operação. A revisão precisa ser tratada pelo mecanismo e administrador responsáveis, sem contorno.

O [PR de parametrização CORS #24](https://github.com/vyracare/vyracare-infra-pipes-dot-net/pull/24) foi integrado ao workflow compartilhado no commit `1c97111`. A opção mantém wildcard por padrão e nenhuma alteração de CORS efetivo foi comprovada. Faltam inventário e validação de origens, incluindo app instalado, configuração dos chamadores e promoção controlada.

ADB não encontrou dispositivo. Para o teste Android, habilitar depuração USB, conectar e desbloquear o aparelho, e aceitar a chave RSA do computador; [instruções oficiais](https://developer.android.com/tools/adb). A presença de dispositivo não comprova que o WebView funciona: ainda será necessário executar o ensaio.