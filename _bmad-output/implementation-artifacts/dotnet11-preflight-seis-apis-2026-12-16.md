# Preflight dos seis pacotes sintéticos .NET 11

A conferência de 16/12/2026 usou as revisões experimentais indicadas abaixo. Atendimentos, Clientes, Procedimentos e Auth foram recompilados em Linux x86-64 com SDK 11.0.101, publicação self-contained e runtime 11.0.1. O stager sintético substituiu os arquivos de configuração e verificou o bootstrap ELF e as bibliotecas ICU. Os pacotes de Financeiro e Tenancy foram reaproveitados pelos digests já registrados.

| API | Commit | ZIP em bytes | Expandido em bytes | SHA-256 |
| --- | --- | ---: | ---: | --- |
| appointments | `29915ec0ce5bdea9cd3bba702fae4494fabb8d58` | 67.969.146 | 159.848.011 | `d975dccfb09c560da015c9dab04faf43d8edc1135f945e2bbd4d30620c3af9e5` |
| client | `9e8551283936f25c019349c9619adb707f84b4eb` | 67.986.698 | 159.893.206 | `1a26b8352d9bf5d03a2083297ab07316318ebe346183fab70ac17ada9ca918e6` |
| proceedings | `fa4ccefdf3120b0b8ef775233269d2e102a79a1e` | 67.955.915 | 159.806.453 | `55eabfe15e5fceb4bf09e9fa5826d0917790d32f486eefeb73a077dbe9dae6cf` |
| authentication | `692750fb60082f68e4ec32f2fd449bc1d121bd8c` | 73.079.493 | 172.972.969 | `bcb05b64c2c6cfedeba63a7ce9e0b07512e82c6a052913ac50e4a68a09b2a1e1` |
| finance | `43ddcc0e5e4e8e67d935a8872be6bff732ea0c04` | 67.984.593 | 159.883.105 | `ec202a5eb9391988c32213596d216c7f464a2eb4baa016c25cc19f6a7a330698` |
| tenancy | `546370e2e615d19064791a77df8c8424115ca41b` | 67.766.628 | 159.854.278 | `87d6857695f3d085c2b11f27f51c80c57e2ac2f52a890f769d73bc6fbf59dbfc` |

Todos passaram no verificador de ZIP Lambda do [PR #31 da infraestrutura](https://github.com/vyracare/vyracare-infra-pipes-dot-net/pull/31). O maior pacote foi o de Auth, com 73.079.493 bytes compactados e 172.972.969 expandidos. Todos seguem pelo caminho S3 na mesma região e estão abaixo do limite expandido de 250 MiB no cenário sem camadas. [Cotas AWS Lambda](https://docs.aws.amazon.com/lambda/latest/dg/gettingstarted-limits.html)

O inventário AWS confirmou as seis funções de Dev com `dotnet10`, arquitetura `x86_64` e nenhuma camada. A consulta serviu como referência de compatibilidade e não modificou as funções existentes. O piloto .NET 11 precisa de uma função isolada em `us-east-1`, runtime `provided.al2023`, bucket dedicado na mesma região e dados sintéticos. A revisão automática rejeitou a tentativa anterior de provisionamento temporário. [Runtimes AWS Lambda](https://docs.aws.amazon.com/lambda/latest/dg/lambda-runtimes.html)

Os ZIPs e manifests ficam no diretório temporário `vyracare-dotnet11-six-preflight-j9qFTh`. Constituem evidência local de empacotamento. A execução no Lambda, as integrações nesse ambiente e o rollback continuam pendentes.
