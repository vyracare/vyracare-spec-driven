---
title: Equalizacao de ambientes e dados autorizados
created: 2026-12-03
status: in-review
---

## Objetivo

Validar a publicacao equivalente das aplicacoes em dev, hml e prod; copiar apenas dados reais identificados pelo usuario de hml para prod, preservando dados e permissoes existentes. Nao copiar empresas de teste ou credenciais de usuarios nao autorizados.

## Resultado e verificacao

- [x] Comparar arquivos das branches `develop`, release de homologacao e `main` para seis APIs e seis aplicacoes front-end.
- [x] Verificar as ultimas esteiras de dev, hml e prod e testar disponibilidade dos shells, remotos e endpoints de saude.
- [x] Inventariar as bases em modo de leitura e identificar o tenant de destino pelos vinculos existentes.
- [x] Adicionar Yasmin como administradora da T&Y, mantendo sua senha de hml por instrucao expressa; preservar os demais registros.
- [x] Verificar de forma isolada a transacao e a rejeicao de duplicidade, simular a alteracao e confirmar os dados inseridos em producao.
- [ ] Revisar os campos de perfil existentes apenas em homologacao apos resposta do usuario e executar somente o escopo confirmado.
- [ ] Validar login autenticado de producao com a propria usuaria.

Detalhes operacionais e limitacoes: `05-operations/equalizacao-ambientes-2026-12-03.md`. As bases nao sao clones e nao se implementou replicacao continua. Sucesso de health nao comprova todos os fluxos autenticados.
