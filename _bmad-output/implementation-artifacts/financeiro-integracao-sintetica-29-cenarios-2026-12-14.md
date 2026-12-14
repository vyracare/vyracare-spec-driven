# Integração sintética da API financeira — 14/12/2026

Na branch develop da API, a suíte foi executada com SDK .NET 10.0.301 e MongoDB 7 replica set sintético e descartável. A execução principal passou 27 testes, com dois ignorados por exigirem infraestrutura especial. Eles foram executados separadamente e passaram, totalizando 29 cenários em execuções distintas.

Os testes especiais cobriram repetição após resultado desconhecido de commit e perda da resposta após commit confirmado. No segundo, um proxy sintético confirmou antes da perda um comprovante e três lançamentos; a repetição não gerou duplicatas. O container e proxy foram removidos após o teste e a configuração temporária foi restaurada.

Comando da execução principal: `dotnet test Vyracare.Api.Finance.Tests\Vyracare.Api.Finance.Tests.csproj --no-restore --nologo`, com URI sintética de replica set local. Não houve uso de dados reais. Estes resultados não comprovam frontend integrado, comportamento no Lambda ou validação nos ambientes implantados.
