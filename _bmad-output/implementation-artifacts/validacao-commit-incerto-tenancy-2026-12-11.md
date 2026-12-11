# Confirmação incerta de commit de convite — 11/12/2026

O [PR experimental #27](https://github.com/vyracare/vyracare-api-tenancy/pull/27) adiciona um teste em replica set sintético para a aceitação de convite. Um failpoint injeta `writeConcernError` na resposta do commit. Antes que o driver processe a resposta, uma conexão independente confirma que o convite aceito e o vínculo já estão visíveis. O processamento prossegue e o teste verifica que a operação termina e existe exatamente um vínculo.

Os dois testes de falha de commit passaram localmente em MongoDB 7 e .NET SDK 11.0.100, em contêineres isolados. A execução da [esteira experimental 48845906097](https://github.com/vyracare/vyracare-api-tenancy/actions/runs/48845906097) usa .NET SDK 11.0.101. Nenhuma base real foi alterada.

Este cenário simula resposta incerta de write concern; não demonstra desconexão real nem recuperação por uma nova requisição HTTP após esgotamento de tentativas. Permanecem necessárias a revisão desses casos, de autorização e concorrência, e a validação de escrita transacional isolada antes de qualquer promoção de dev para homologação e produção.
