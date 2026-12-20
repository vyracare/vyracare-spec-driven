# Exclusão de funcionário — validação integrada em HML — 20/12/2026

## Promoção

- Tenancy release [PR #45](https://github.com/vyracare/vyracare-api-tenancy/pull/45), merge `31112553fce7a334032d2453ca3852ed45c07d55`; workflow HML [#50562995645](https://github.com/vyracare/vyracare-api-tenancy/actions/runs/50562995645) passou teste, build e Terraform Apply. Alias `live`: versão 14.
- Auth release [PR #120](https://github.com/vyracare/vyracare-api-authentication/pull/120), merge `318409289f73188efcdc0a3b60694183b45438ff`; workflow [#50567746896](https://github.com/vyracare/vyracare-api-authentication/actions/runs/50567746896) passou teste, build e deploy HML. Alias `live`: versão 20.
- As APIs de Auth, Tenancy e Atendimentos HML responderam HTTP 200 em health/Swagger. A rota `DELETE /api/auth/employees/{id}` consta no Swagger.

## Smokes autenticados

### Fluxo básico e proteção do Owner

Em uma empresa sintética HML: registro de Owner/empresa 201; tentativa do Owner excluir a si mesmo 400; cadastro de funcionário 201; leitura 200; exclusão 204; leitura posterior 404. Tenant `6b2737a64d063b29ee702a4c`; funcionário removido `6b2737a7e351575c6249769a`.

### Conta com vínculo ativo em outro tenant

Em duas empresas sintéticas HML, foi criado um funcionário no tenant `6b27381f4d063b29ee702a4f`, convidado ao tenant `6b2738214d063b29ee702a52`, autenticado e o convite aceito (200). A exclusão pelo primeiro tenant retornou 409 e a leitura do funcionário continuou 200. Funcionário `6b273820e351575c6249769c`. Isso confirma que o vínculo ativo na outra empresa impede apagar a conta global.

### Referência histórica em Atendimentos

Foi criado um atendimento sintético ligado ao funcionário `6b273892e351575c6249769f`. A criação retornou 201, as leituras antes e depois da exclusão retornaram 200 e a exclusão do funcionário retornou 204. O atendimento `6b273894ec5aa3dfa51d2a26` permaneceu consultável e preservou `employeeName` como snapshot histórico.

As senhas e os tokens não foram gravados. As empresas de teste e o funcionário compartilhado permanecem na base HML; os funcionários excluídos e o atendimento histórico foram preservados conforme os resultados acima. Os proprietários sintéticos têm credenciais efêmeras que não foram registradas, portanto o inventário e a limpeza operacional desses fixtures continuam pendentes. A fixture anterior de Dev `6b2723de3012de3e5eefa796` também ainda precisa ser reconciliada.

## Limites e bloqueio

A recuperação após perda de resposta ainda não foi validada. A tentativa de iniciar uma falha de transporte local para descartar a resposta da API foi rejeitada pela revisão automática com `blocked by policy`; não houve nova tentativa nem contorno. Também não foi feita promoção em produção. O próximo passo é validar a estratégia de recuperação/rollback por um método autorizado e, somente depois, promover e repetir o smoke em produção.
