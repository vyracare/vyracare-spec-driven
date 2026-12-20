# Suporte .NET e runtimes AWS Lambda — 20/12/2026

## Política atual da Microsoft

Na política oficial consultada em 20/12/2026, a Microsoft lista .NET 11.0.1 como o patch mais recente de .NET 11, publicado em 08/12/2026, com suporte ativo na faixa STS. A mesma tabela lista .NET 10.0.16, também publicado em 08/12/2026, como o patch mais recente da faixa LTS, igualmente com suporte ativo. A página de downloads confirma .NET SDK 11.0.101 e runtime 11.0.1 como a versão atual da linha .NET 11.

Assim, “versão mais recente” e “versão LTS” são critérios distintos: .NET 11.0.1 é a versão mais recente, enquanto .NET 10.0.16 é a versão LTS. A atualização mensal de patch deve acompanhar a política de suporte da Microsoft.

Fontes oficiais:

- [Política de suporte do .NET](https://dotnet.microsoft.com/en-us/platform/support/policy)
- [Downloads do .NET 11.0](https://dotnet.microsoft.com/en-us/download/dotnet/11.0)

## Disponibilidade no AWS Lambda

Na tabela oficial de runtimes do AWS Lambda consultada em 20/12/2026, o runtime gerenciado .NET disponível é `dotnet10`, sobre Amazon Linux 2023. Não há runtime gerenciado `dotnet11` nessa tabela. A documentação da AWS informa que runtimes gerenciados para novas versões de linguagem são disponibilizados quando a versão chega à fase LTS; ela indica .NET 12 como runtime futuro previsto para dezembro de 2027, com data sujeita a alteração.

Para executar .NET 11 no Lambda antes de existir runtime gerenciado, o caminho candidato é o runtime customer-managed sobre `provided.al2023`. Esse identificador é OS-only: fornece o sistema operacional, mas não inclui o runtime .NET. O pacote precisa incluir os componentes necessários à aplicação, um runtime interface client (RIC) compatível com Lambda e um `bootstrap` que inicie o RIC. A documentação AWS descreve o `bootstrap` e o RIC como parte do runtime customizado. Selecionar `provided.al2023`, por si só, não demonstra que uma aplicação .NET está pronta para invocação pelo Lambda.

Fontes oficiais:

- [Runtimes de funções do AWS Lambda](https://docs.aws.amazon.com/lambda/latest/dg/lambda-runtimes.html)
- [Suporte a uma nova linguagem no AWS Lambda](https://docs.aws.amazon.com/lambda/latest/dg/runtimes-custom.html)

## Inventário observado

O inventário AWS somente de leitura mais recente registrou:

- **VyraCare:** 18 funções referentes às seis APIs, distribuídas entre Dev, HML e produção; todas reportaram runtime `dotnet10`.
- **CodeForge:** oito funções reportaram `provided.al2023`.

O runtime `provided.al2023` identifica somente a família de runtime de sistema operacional. Esse campo não confirma qual versão de .NET, RIC ou aplicação está empacotada nas oito funções CodeForge.

Nenhuma função foi alterada por este registro. O inventário não representa implantação nem validação de uma função .NET 11.

## Estado do caminho candidato VyraCare

O [PR #37 do pipeline .NET](https://github.com/vyracare/vyracare-infra-pipes-dot-net/pull/37), integrado no commit `703ced3d1b7c1473d1ac15a748d89e90afa3a8a4`, adicionou um caminho candidato opt-in de build/entrega para futura validação em Dev. Ele manteve `managed-dotnet10` como padrão e não alterou o runtime das funções existentes. Os checks de validação do caminho e de guard passaram antes da integração.

O piloto real de .NET 11 em AWS ainda não foi executado: não houve upload do pacote, criação ou atualização de alias de candidato, invocação de Lambda nem validação de rollback real. As 18 funções VyraCare permanecem inventariadas como `dotnet10`. Não promover o runtime customizado até validar o pacote, RIC/bootstrap, configuração, permissões, logs, integrações, isolamento e recuperação em um piloto controlado de Dev.

## Escopo e rechecagem

Este documento registra fontes oficiais e um inventário pontual consultado em 20/12/2026. A lista de runtimes AWS e as versões de patch mudam; reconsulte as fontes antes de uma decisão de release. A presença de `provided.al2023` não equivale a suporte gerenciado pela AWS para .NET 11.
