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

## Simulação de resposta perdida no CI

Os testes de Auth no [PR #119](https://github.com/vyracare/vyracare-api-authentication/pull/119) simulam a perda da resposta depois do commit de Tenancy (`Deve_confirmar_remocao_quando_a_resposta_do_tenancy_se_perde`) e depois do commit de Auth (`Deve_confirmar_exclusao_quando_a_resposta_do_auth_se_perde`). Também simulam falha da exclusão global e verificam restauração do vínculo. A CI de testes do PR [#50557105724](https://github.com/vyracare/vyracare-api-authentication/actions/runs/50557105724) e a CI do release [#50567746896](https://github.com/vyracare/vyracare-api-authentication/actions/runs/50567746896) passaram. Isso exercita a ambiguidade de commit com doubles; não reproduz uma conexão HTTP real interrompida. A tentativa de criar um proxy local para descartar a resposta foi rejeitada pela revisão automática com `blocked by policy`; não houve contorno.

## Produção

- Tenancy [PR #46](https://github.com/vyracare/vyracare-api-tenancy/pull/46), merge `190d2d31b4460dcfe253a117fdecfd374cd2467c`, workflow [#50569163708](https://github.com/vyracare/vyracare-api-tenancy/actions/runs/50569163708) concluído com sucesso; alias `live` versão 6.
- Auth [PR #121](https://github.com/vyracare/vyracare-api-authentication/pull/121), merge `907f8779608b45b980d9006a04a7f8018f96e41c`, workflow [#50569477889](https://github.com/vyracare/vyracare-api-authentication/actions/runs/50569477889) concluído com sucesso; alias `live` versão 21.
- Auth e Tenancy responderam 200 em health e Swagger. Swagger expõe `DELETE /api/auth/employees/{id}` e DELETE sem token retornou 401.
- Não houve smoke autenticado nem escrita de dados em produção. Falta uma identidade de teste autorizada para validar exclusão e rollback sem criar dados não aprovados.

## Pendências operacionais

As empresas sintéticas e o funcionário compartilhado permanecem na base HML; os proprietários sintéticos têm credenciais efêmeras não registradas. É necessário inventariar e limpar esses fixtures por um fluxo operacional seguro. A fixture anterior de Dev `6b2723de3012de3e5eefa796` também ainda precisa ser reconciliada.
