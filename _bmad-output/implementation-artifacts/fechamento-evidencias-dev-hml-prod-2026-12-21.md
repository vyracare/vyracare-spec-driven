# Evidências de fechamento por ambiente — 2026-12-21

Este registro separa deploy de infraestrutura, teste de endpoint e validação funcional. Um health check não prova autorização, isolamento de tenant nem um fluxo de negócio.

## .NET: seis APIs em Dev, HML e produção

As 18 funções Lambda consultadas permanecem no runtime gerenciado `dotnet10`. Para cada ambiente, os workflows de deploy finalizaram com sucesso. Em seguida, foram verificados health, Swagger e preflight CORS nas seis APIs: health e Swagger retornaram HTTP 200; OPTIONS retornou HTTP 204 com `Access-Control-Allow-Origin` correspondente ao ambiente.

| API | Dev | HML | Produção |
| --- | --- | --- | --- |
| Authentication | [run 50704967623](https://github.com/vyracare/vyracare-api-authentication/actions/runs/50704967623) | [run 50710298183](https://github.com/vyracare/vyracare-api-authentication/actions/runs/50710298183) | [run 50711916895](https://github.com/vyracare/vyracare-api-authentication/actions/runs/50711916895) |
| Appointments | [run 50706526290](https://github.com/vyracare/vyracare-api-appointments/actions/runs/50706526290) | [run 50710319098](https://github.com/vyracare/vyracare-api-appointments/actions/runs/50710319098) | [run 50711923840](https://github.com/vyracare/vyracare-api-appointments/actions/runs/50711923840) |
| Finance | [run 50706523983](https://github.com/vyracare/vyracare-api-finance/actions/runs/50706523983) | [run 50710326208](https://github.com/vyracare/vyracare-api-finance/actions/runs/50710326208) | [run 50711930701](https://github.com/vyracare/vyracare-api-finance/actions/runs/50711930701) |
| Tenancy | [run 50706524444](https://github.com/vyracare/vyracare-api-tenancy/actions/runs/50706524444) | [run 50710332364](https://github.com/vyracare/vyracare-api-tenancy/actions/runs/50710332364) | [run 50711938238](https://github.com/vyracare/vyracare-api-tenancy/actions/runs/50711938238) |
| Client | [run 50705020719](https://github.com/vyracare/vyracare-api-client/actions/runs/50705020719) | [run 50710338618](https://github.com/vyracare/vyracare-api-client/actions/runs/50710338618) | [run 50711945720](https://github.com/vyracare/vyracare-api-client/actions/runs/50711945720) |
| Proceedings | [run 50704979092](https://github.com/vyracare/vyracare-api-proceedings/actions/runs/50704979092) | [run 50710346613](https://github.com/vyracare/vyracare-api-proceedings/actions/runs/50710346613) | [run 50711952885](https://github.com/vyracare/vyracare-api-proceedings/actions/runs/50711952885) |

### O que esta evidência não cobre

- cadastro e edição autenticados de funcionários em cada ambiente;
- permissões por perfil, isolamento entre tenants e cenários sem vínculo;
- fluxos de recebimento, parcelamento, Pix/dinheiro, retirada e pró-labore;
- falhas parciais, confirmação perdida, recuperação de dados ou rollback de transação;
- comparação de performance/cold start ou uma execução funcional de rollback da release.

Esses itens precisam de smoke e regressão com contas de teste autorizadas e dados sintéticos. Os testes locais anteriores não substituem a validação de cada cliente com a API publicada.

## Native Federation: piloto isolado do Dashboard em Dev

- PR [#78](https://github.com/vyracare/vyracare-app-dashboard-mfe/pull/78) iniciou o piloto. A primeira promoção falhou de forma segura por uma expectativa incorreta sobre o cache versionado.
- PR [#80](https://github.com/vyracare/vyracare-app-dashboard-mfe/pull/80) fixou os workflows reutilizáveis no SHA completo `64156685754ce40ba14f8c1ffed1c3ef7463b7bd`, que corrigiu a verificação do cache imutável.
- A run [#50712229514](https://github.com/vyracare/vyracare-app-dashboard-mfe/actions/runs/50712229514) passou build dual, testes, upload imutável, verificação de claims OIDC e promoção do pointer de Dev. Os jobs de mutação do bucket ainda usaram Access Keys; a etapa que assume a role OIDC ficou `skipped`.
- O pointer estava em `s3://vyracare-nf-dev-pilot-9c54b2e817ae/pointers/dev/current.json`, com ETag `90f965d1b9426ba8ff232b79ba12d11d`, `Cache-Control: no-cache`, e apontava para remoteEntry Native versionado que respondeu HTTP 200.
- A run de rollback [#50713126752](https://github.com/vyracare/vyracare-app-dashboard-mfe/actions/runs/50713126752) concluiu com sucesso (build, testes, upload, promoção e rollback). O pointer foi relido após a execução: ETag `f180d0e904917c49e126dbfa6cd379d8`, commit restaurado `8c156422d77f9db83ebf00aff1b8854f767b592a`; remoteEntry restaurado respondeu HTTP 200, GET permitiu CORS e cache foi `public, max-age=86400, immutable`. As variáveis temporárias `NF_RELEASE_PILOT_OLD_RUN` e `NF_RELEASE_PILOT_OLD_COMMIT` foram removidas; `NF_RELEASE_PILOT_EXPECTED` foi atualizado para o ETag corrente.

O piloto cobre apenas um MFE, isolado em Dev. Não prova a migração do shell e dos cinco remotes, nem publicação em HML/produção, login Android, permissões ou rollback conjunto.

## Bloqueios de Native Federation e Mobile

1. `NATIVE_HML_TEST_JWT` não está configurado no environment `native-hml-webview`. O responsável deve cadastrar o secret no GitHub; o valor não deve ser enviado por chat. Usar token temporário de uma conta de teste com permissões necessárias.
2. O workflow mobile teve falha ao baixar artefato entre repositórios via `PAT_TOKEN`. Resolver o escopo `actions:read` para `vyracare-app-shell` sem registrar ou expor o token.
3. O smoke Android anterior usou pacote anterior à correção de loader; gerar e testar um novo shell Native compatível antes de repetir.
4. Repetir os smokes Android autenticados em Dev e HML. Depois promover o conjunto shell + cinco remotes em Dev → HML → produção, validar URLs, contratos, autenticação, cache e rollback em cada etapa.
5. A reconciliação do Terraform CloudFront segue pendente; não aplicar plano amplo que remova cache policy ou função já ativa.
6. Validar upload e promoção pelo caminho AssumeRole OIDC; a inspeção dos jobs do piloto mostrou que as etapas da role foram ignoradas e o caminho de Access Keys foi usado.

## Angular e .NET atuais

- A consulta de 2026-12-21 encontrou Angular estável `22.3.4`; os manifests locais inventariados ainda continham Angular `22.2.6` e `22.3.0`. Alinhamento e validação dos projetos não foram feitos neste ciclo.
- A política Microsoft mostra .NET `11.0.1` STS e `10.0.16` LTS ativos, ambos com fim de suporte em 2028-11-14. A tabela de runtimes gerenciados Lambda consultada oferece `dotnet10`, não `dotnet11`.
- Portanto, as APIs foram promovidas em .NET 10 gerenciado por disponibilidade e estabilidade operacional, mas a migração para o .NET mais novo da Microsoft continua pendente.
- O piloto .NET 11 requer ADR e prova de runtime próprio ou container, compatibilidade com Lambda, patches, arquitetura, inicialização, observabilidade, custo e rollback. Não copiar uma imagem/artefato para produção antes dessa prova.

## Governança de aprovação

A consulta da API de proteção de branches/rulesets retornou bloqueio do plano GitHub nas repos privadas da organização. A regra de uma aprovação obrigatória não foi restaurada. Opções: mudar para um plano que habilite a proteção nas repos privadas ou adotar uma regra suportada pelo plano atual e conferir o enforcement na API antes de contar como feito.

## Próximo critério de encerramento

O projeto só pode ser declarado encerrado após os fluxos autenticados e de isolamento passarem, o Native Federation funcionar no conjunto e nos três ambientes com Android validado, a decisão .NET 11 resultar em piloto concluído ou decisão formal documentada de permanecer em .NET 10, Angular estar alinhado ao patch estável escolhido, a governança de PR estar ativa, e o rollback do piloto Native ter resultado comprovado.
