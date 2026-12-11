# Estado da migração e teste de revogação concorrente — 11/12/2026

O [PR experimental de tenancy #31](https://github.com/vyracare/vyracare-api-tenancy/pull/31) testa uma revogação que vence a concorrência com a aceitação de um convite. Em MongoDB isolado, a revogação é mantida em uma transação enquanto a aceitação tenta atualizar o convite; após confirmar a revogação, o teste exige que a aceitação falhe, o convite permaneça revogado e nenhum vínculo seja criado. O teste passou localmente com MongoDB 7 e SDK .NET 11.0.100. A [esteira 48848943959](https://github.com/vyracare/vyracare-api-tenancy/actions/runs/48848943959) executa a suíte com SDK 11.0.101. O ensaio cobre essa ordem específica, sem escrever nas bases reais.

## Pendências para concluir

1. **Convites e tenancy:** concluir revisão de segurança e autorização, outros intercalamentos e o cenário de esgotamento das tentativas do driver; validar permissões de escrita transacional em ambiente isolado. Já existem testes sintéticos de suspensão e revogação concorrentes, repetição após resposta HTTP perdida, commit com confirmação incerta e desconexão transitória.
2. **Financeiro:** concluir integração atômica e idempotente entre cliente e servidor, testar recuperação, concorrência e rollback. O caminho legado ainda pode produzir gravação parcial.
3. **Native Federation:** integrar shell e cinco remotos com publicação imutável, segurança de origem, cache e reversão; executar testes reais autenticados e entre microfrontends antes de ativar.
4. **.NET 11:** concluir runtime, empacotamento, CD, observabilidade e reversão das seis APIs e validar piloto real em Lambda. Uma tentativa anterior de criar recursos temporários foi rejeitada por política automática e não deve ser contornada. A inspeção anterior encontrou os aliases configurados em .NET 10, sem comprovar patch efetivamente carregado.
5. **Ambientes e aplicativo:** promover somente revisões validadas na ordem dev, homologação e produção; comprovar testes autenticados, isolamento entre empresas, integrações, Android e rollback. Atualizar a documentação e conferir paridade de versões.

Os testes experimentais e consultas de saúde não comprovam funcionamento completo em produção. A migração ainda não está concluída nem foi ativada nos ambientes.
