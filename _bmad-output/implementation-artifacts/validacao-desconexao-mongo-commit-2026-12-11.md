# Desconexão MongoDB durante commit de convite — 11/12/2026

O [PR experimental de tenancy #30](https://github.com/vyracare/vyracare-api-tenancy/pull/30) adiciona teste em replica set sintético que usa o failpoint `failCommand` para fechar a conexão na primeira tentativa de `commitTransaction`. O teste observa uma falha e pelo menos duas tentativas de commit; ao final, confirma convite aceito e exatamente um vínculo associado.

Os três testes de falhas de commit passaram localmente em contêineres MongoDB 7 e .NET SDK 11.0.100. A [esteira experimental 48848008786](https://github.com/vyracare/vyracare-api-tenancy/actions/runs/48848008786) executa a suíte com SDK 11.0.101. Nenhuma base real foi alterada e não houve deploy.

O failpoint simula falha transitória em uma tentativa; por si só não demonstra commit aplicado antes da desconexão nem esgotamento de tentativas. Outro teste existente cobre uma confirmação incerta após commit aplicado. Seguem pendentes o esgotamento de tentativas, revisão de outros intercalamentos e autorização, validação isolada de escrita e promoção ordenada entre ambientes.
