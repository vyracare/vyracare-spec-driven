# Teste de suspensão concorrente na aceitação de convite — 11/12/2026

Foi adicionado um teste ao [PR experimental de tenancy #26](https://github.com/vyracare/vyracare-api-tenancy/pull/26), com destino à branch `experiment/dotnet11-tenancy`. Duas sessões independentes operam sobre dados sintéticos em um replica set local: uma mantém uma suspensão transacional em andamento enquanto a outra tenta completar o convite a partir do estado anterior. Após iniciar a tentativa de atualizar o vínculo, a primeira sessão confirma a suspensão; o teste exige que a segunda não aceite o convite e que o vínculo permaneça suspenso.

O cenário passou localmente em contêineres isolados MongoDB 7 e .NET SDK 11.0.100. O ambiente de CI usa a versão 11.0.101 prevista no projeto e executa a suíte em infraestrutura descartável; sua execução é [48844989870](https://github.com/vyracare/vyracare-api-tenancy/actions/runs/48844989870). O teste não acessa os bancos dos ambientes nem publica aplicações.

Esta evidência cobre uma ordem específica de concorrência e não substitui a análise de outros intercalamentos, revogação, resultado incerto de commit, autorização nem validação de permissões de escrita nas bases. A promoção segue condicionada a essas verificações e à sequência dev, homologação e produção.
