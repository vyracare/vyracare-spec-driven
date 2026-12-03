# Equalizacao de ambientes e migracao autorizada de usuarios

## Escopo e decisao

Em 03/12/2026 o usuario solicitou publicar em dev, hml e prod e migrar de hml para prod apenas dados reais autorizados, preservando os demais registros de producao. Identificou Lenin, Tamela e Yasmin. A empresa de homologacao e uma empresa de teste, distinta da T&Y existente em producao; ela nao deve ser copiada para producao. Lenin e Tamela ja existiam na T&Y com seus proprios identificadores. O papel de Owner da Tamela e o papel de Administrator do Lenin foram preservados.

Yasmin nao existia em producao. A pedido expresso do usuario, foi criada como administradora da T&Y, usando o hash da senha de hml. A migracao nao expone a senha nem os hashes. Ela nao valida autenticacao interativa: e necessario testar o login com a propria pessoa. O acesso deve ser revisado e a senha alterada caso nao seja apropriada ao ambiente real.

## Inventario e limites

Em hml foram contados zero pacientes, atendimentos, lancamentos financeiros e faturas; a colecao de procedimentos nao existia. Existiam empresas e contas sinteticas, excluidas da migracao. Producao continha dados que nao foram substituidos, incluindo um paciente e um procedimento. Esta operacao nao iguala fisicamente as bases nem realiza sincronizacao continua.

A inclusao foi limitada a um usuario e um vinculo, criada em transacao e verificada em producao: email unico na consulta, vinculo ativo com papel Administrator, tenant correto e equivalencia de hash sem revelar seu conteudo. Em MongoDB isolado com replica set, a simulacao e inclusao passaram e uma repeticao foi recusada. O script operacional esta em `05-operations/scripts/migrate-authorized-user.mongosh.js`; por padrao executa apenas simulacao e exige parametros explicitos. Nao executa atualizacoes ou remocoes. Um eventual rollback deve ser uma operacao revisada que considere alteracoes feitas apos a migracao; nao apagar registros por correspondencia aproximada.

## Validacao dos ambientes

Os 12 repositorios de APIs e microfrontends foram comparados: nao havia diferenca de arquivos entre `develop`, a release de hml mais recente consultada e `main`. As ultimas execucoes consultadas das esteiras de dev, hml e prod estavam concluidas com sucesso. Os tres shells e os cinco remotos de cada ambiente responderam HTTP 200. Os quatro endpoints `/health` de client, proceedings, appointments e finance responderam 200 em cada ambiente; autenticacao respondeu 401 na rota protegida sem credencial. A verificacao HTTP nao substitui testes autenticados ponta a ponta. Nao foi necessario republicar codigo identico apenas para gerar nova implantacao.

Os repositorios locais antigos de shell, autenticacao, design system e infraestrutura contem alteracoes de trabalho; nao foram descartadas nem tratadas como codigo autorizado para deploy. O fluxo de recuperacao de senha legado continua com risco registrado na arquitetura de perfil.
