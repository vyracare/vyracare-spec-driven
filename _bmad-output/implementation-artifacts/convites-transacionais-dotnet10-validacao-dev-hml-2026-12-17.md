# Aceitação transacional e repetição de convites em .NET 10

O [PR #38 do Tenancy](https://github.com/vyracare/vyracare-api-tenancy/pull/38) integrou na baseline .NET 10 a gravação atômica de convite e associação. A repetição devolve o vínculo existente quando ele permanece ativo e pertence à conta autenticada. O caminho que encontra um vínculo ativo verifica a validade do convite e o estado do vínculo na mesma transação.

O [CI com MongoDB descartável](https://github.com/vyracare/vyracare-api-tenancy/actions/runs/50130521794) passou em 24 testes gerais e mais 3 testes de confirmação, com zero testes omitidos. A cobertura inclui aceitação concorrente, revogação e suspensão concorrentes, falha parcial, desconexão na confirmação e confirmação incerta. O teste de esgotamento completo das tentativas do driver está em andamento no [PR #40](https://github.com/vyracare/vyracare-api-tenancy/pull/40).

| Ambiente | Criação por outra empresa | Aceite por outro e-mail | Primeiro aceite e repetição |
| --- | --- | --- | --- |
| [dev](https://github.com/vyracare/vyracare-api-tenancy/actions/runs/50130997759) | 403 | 403 | 200 e 200 com o mesmo vínculo Member |
| [homologação](https://github.com/vyracare/vyracare-api-tenancy/actions/runs/50131683882) | 403 | 403 | 200 e 200 com o mesmo vínculo Member |

Usaram-se empresas e identidades sintéticas. As contas convidadas foram criadas com os marcadores `smokeinv-dev-b13225948a5443a9` e `smokeinv-hml-533c376c5b614875`, respectivamente. A gravação e a retomada autenticadas demonstram as permissões necessárias para a operação nesses ambientes. A confirmação do smoke de produção e o ensaio de reversão permanecem no checklist.

## Confirmação em produção

O [deploy de produção do Tenancy](https://github.com/vyracare/vyracare-api-tenancy/actions/runs/50132838516) concluiu após a confirmação em homologação. O teste autenticado com identidades sintéticas repetiu os controles de autorização, com HTTP 403 para outra empresa e outro e-mail. O aceite e a repetição devolveram HTTP 200 com o mesmo vínculo. O marcador de teste foi `smoke-fechamento-prod-a6322b0b8b8448e2-invitee`. A conta proprietária da empresa de teste também obteve política e listagens de recebimentos e funcionários por sessão real. O shell publicado abriu a lista vazia de recebimentos no Chromium sem gravar dados financeiros. O V2 e a pausa permaneceram desligados.

O [PR #40](https://github.com/vyracare/vyracare-api-tenancy/pull/40) comprovou o esgotamento das tentativas de confirmação do driver no MongoDB descartável. O primeiro ensaio falhou na compilação por usar uma opção fora da API pública do driver. O teste corrigido exercitou o prazo padrão de confirmação, preservou o convite pendente sem gravar vínculo parcial e verificou uma única associação após remover a falha. A [execução aprovada](https://github.com/vyracare/vyracare-api-tenancy/actions/runs/50132547668) passou com 28 testes. O ensaio operacional de rollback do Tenancy permanece no checklist.

