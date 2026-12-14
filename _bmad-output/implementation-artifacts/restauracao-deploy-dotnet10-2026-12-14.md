# Compatibilidade das APIs de clientes e atendimentos com o deploy — 14/12/2026

Os pilotos .NET 11 de clientes e atendimentos foram integrados à develop, acionando as publicações de dev. As execuções [atendimentos](https://github.com/vyracare/vyracare-api-appointments/actions/runs/49282746559) e [clientes](https://github.com/vyracare/vyracare-api-client/actions/runs/49282815074) falharam na validação de compatibilidade: o destino exige pacote framework-dependent net10.0, enquanto o projeto produzia net11.0. Não se deve contornar a barreira de runtime.

Foram criados os PRs de restauração do SDK, alvo e dependências .NET 10 conforme a revisão anterior aos pilotos: [atendimentos #14](https://github.com/vyracare/vyracare-api-appointments/pull/14), com [CI aprovado](https://github.com/vyracare/vyracare-api-appointments/actions/runs/49283101513), e [clientes #48](https://github.com/vyracare/vyracare-api-client/pull/48), com [CI aprovado](https://github.com/vyracare/vyracare-api-client/actions/runs/49283101898). Os pilotos permanecem nas branches experimentais. O PR de clientes exige revisão independente. Após integração, verificar a publicação de dev e os testes antes de qualquer promoção a homologação e produção.

Os ensaios de CI são sintéticos e não comprovam o funcionamento das APIs implantadas ou do runtime .NET 11 em Lambda.

O PR de atendimentos foi integrado e a [publicação em dev 49283355813](https://github.com/vyracare/vyracare-api-appointments/actions/runs/49283355813) concluiu com sucesso, incluindo verificação de runtime e atualização do alias. Ainda falta validação funcional autenticada. O PR de clientes permanece aguardando revisão independente.


Em seguida, clientes foi integrado e a [publicação em dev 49283900170](https://github.com/vyracare/vyracare-api-client/actions/runs/49283900170) concluiu com sucesso. A API financeira apresentou o mesmo bloqueio de runtime após o merge do piloto; o [PR #39](https://github.com/vyracare/vyracare-api-finance/pull/39) restaurou a configuração .NET 10 preservando os testes adicionais e passou na [esteira 49284067659](https://github.com/vyracare/vyracare-api-finance/actions/runs/49284067659). Sua publicação em dev é acompanhada na [execução 49284402755](https://github.com/vyracare/vyracare-api-finance/actions/runs/49284402755). As três APIs ainda requerem validação funcional autenticada antes de qualquer promoção.


A [publicação financeira em dev 49284402755](https://github.com/vyracare/vyracare-api-finance/actions/runs/49284402755) também concluiu com sucesso, incluindo checagem de compatibilidade e atualização do alias. Isso não substitui a validação funcional autenticada e não habilita o fluxo financeiro seguro experimental.
