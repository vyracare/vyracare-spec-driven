# Revalidação do checklist de fechamento — 2026-12-21

Esta revalidação separa evidência observada, código integrado e trabalho ainda necessário. Uma checagem HTTP, um teste sintético ou um build bem-sucedido não é tratado como prova de operação autenticada com dados reais.

## Itens concluídos nesta revalidação

### Shell Native Federation web

A publicação do shell Native em produção foi concluída pelo workflow protegido, com artefato imutável e comparação do índice ativo antes da escrita.

- Workflow de release: [run 50903158143](https://github.com/vyracare/vyracare-infra-pipes-angular/actions/runs/50903158143).
- Artefato de origem: build [run 50858180723](https://github.com/vyracare/vyracare-app-shell/actions/runs/50858180723), commit `18f0edd57cf5c25cf4ce873e7ccead78666c504e`, artefato `17462606909`.
- O release verificou o digest do artefato, guardou o índice anterior `74c1561deaaaca8fb5343b9e3b98473bada16e2d75196715bf53bb537c3617d1`, invalidou o CloudFront e publicou o índice Native `1942e28772e24bda74f8889bf817e0b383ba4912ed47161edb8198f45cedcd85`.
- Após o run, `/`, `/login` e `/dashboard` retornaram HTTP 200, o mesmo SHA-256 de índice e referências a `/shell-releases/production/`.
- Dev e HML também servem os shells Native. Os índices observados foram Dev `04b71e3bcf0750e0847daaac496aa732a16d836a0881bd78aaa3e05e070fcffe` e HML `73462e0a048d2312a00899c9bc9c50033d453f94173d7527d01e9e1ccc09cdd8`. Os três caminhos públicos `/`, `/login` e `/dashboard` responderam HTTP 200 por ambiente.
- Os 15 ponteiros Native dos cinco MFEs nos três ambientes responderam com manifests HTTP 200 e nome/ambiente esperados.

A promoção de produção do shell está concluída. Isso não conclui a migração inteira dos MFEs: cada um ainda mantém o builder Webpack como builder padrão e o `publish.yml` ainda chama o CD Angular compartilhado, que só aceita Webpack. As rotas Native/pointers existentes e a publicação do shell não substituem a migração segura das esteiras dos cinco MFEs.

### Infraestrutura GitHub Actions

O orçamento Actions da organização foi habilitado com limite de US$ 10 e mostrava 0% de uso na evidência enviada. Os workflows recentes de release também concluíram. Os limites de Git LFS, Packages e Codespaces continuam separados e bloqueados em US$ 0; não foram alterados nesta revalidação.

## Itens parcialmente concluídos

### Financeiro

- O adaptador IndexedDB cifrado AES-GCM foi integrado pelo [PR #111](https://github.com/vyracare/vyracare-app-finance-mfe/pull/111); testes sintéticos cobrem migração, dados corrompidos, escopo e falhas locais.
- Em Dev, HML e produção, `financePendingEncryptedStorage`, `invoiceSafeCreation` e `entrySafeCreation` continuam desligadas.
- A barreira V2 de faturas existe no backend, mas não está habilitada nas configurações AWS atuais.
- `POST /entries` ainda aceita clientes antigos sem chave de idempotência. Não habilitar escrita segura de lançamentos antes de existir a barreira de versão/tenant no servidor.
- O piloto de persistência é sintético; não prova recuperação autenticada pelo cliente e API publicados, nem confirmação perdida em ambiente.
- Estratégia de rollback precisa manter clientes antigos fora de escrita após a abertura do IndexedDB V2.

**Próximo passo:** integrar/testar a barreira server-side, executar recuperação autenticada só em Dev, conferir falha parcial e confirmação perdida, depois promover HML e produção com os gates e rollback documentados.

### Android WebView

O workflow `Native Federation Android WebView diagnostic` existe e valida cinco rotas. Para executar smoke autenticado, cada environment `native-dev-webview` e `native-hml-webview` precisa ter uma das opções:

1. `NATIVE_DEV_TEST_EMAIL` e `NATIVE_DEV_TEST_PASSWORD` em Dev, ou `NATIVE_HML_TEST_EMAIL` e `NATIVE_HML_TEST_PASSWORD` em HML. O workflow faz login e emite um JWT novo; ou
2. `NATIVE_DEV_TEST_JWT` / `NATIVE_HML_TEST_JWT`, como alternativa. O token precisa ser recém-emitido, ter mais de 30 segundos até expirar, conter membership ativa e passar `GET /api/auth/employees/manage?limit=1` no ambiente correspondente.

Os valores devem ser cadastrados como **Environment secrets** no repositório mobile, nunca enviados em chat, issue ou log. Ainda falta executar e registrar o workflow autenticado de cada ambiente depois da configuração dos secrets.

### Tenants, funcionários e convites

A implementação transacional de convites e membership foi integrada em PRs anteriores e há testes sintéticos/documentação. Falta repetir um fluxo autenticado com conta de teste por ambiente: convite, aceite, membership ativa, claims do JWT novo, autorização e rollback de falha parcial. Não usar dados de produção para smoke.

## Pendências abertas

### Native Federation e Angular

- Migrar de forma controlada o build/publish dos cinco MFEs para Native Federation; o CD compartilhado atual é Webpack-only.
- Garantir que o CD legado não sobrescreva artefatos Native e criar promoção imutável com verificação, retenção e rollback para cada MFE.
- Executar smoke web real e autenticado em Dev, HML e produção; depois smoke Android autenticado. Os GET públicos de manifests não provam montagem real do remote, autorização ou isolamento.
- Auditar e registrar a versão Angular suportada de todos os repositórios front-end; esta revalidação não comprova que todas as aplicações estão na última versão suportada.

### Piloto .NET 11

- As 18 Lambdas atuais continuam em `dotnet10`; não há Lambda do piloto .NET 11 implantada.
- O PR de infraestrutura #42 está Draft; o PR #130 cobre emulador e não é um deploy Lambda.
- Ainda faltam estado Terraform remoto com locking aprovado, bucket privado/versionado para artefatos, OIDC, parâmetros SSM SecureString e KMS dedicados, ZIP imutável com digest validado, testes de observabilidade/falhas/rollback e piloto de uma API.
- A identidade AWS local não tem `ssm:DescribeParameters`. Nenhum valor de parâmetro secreto foi lido. A role OIDC do shell ter funcionado não prova permissão para provisionar o piloto .NET.
- Depois do piloto, validar as seis APIs e promover Dev → HML → produção; confirmar runtime e alias publicados em cada ambiente.

### Governança GitHub

- A branch `main` do shell está com `required_approving_review_count=0`. A organização está no plano Free e a API de rulesets retorna 403 por exigir GitHub Team para repositórios privados.
- Reativar uma revisão obrigatória exige habilitar o plano que suporta a regra e aplicar/testar uma ruleset nos oito repositórios alvo. Um autor não pode contar a própria aprovação; eventual bypass de `lenin123` deve ser definido como exceção administrativa, não como aprovação de PR.
- Enquanto o plano e a política não forem configurados, registrar explicitamente a proteção como pendente. Não remover checks nem bypassar a revisão por API/CLI.

### Bloqueio IAM / configuração segura

- O permissionamento atual permite a publicação Native via role OIDC do shell, mas não dá à identidade local leitura de metadados SSM necessária à auditoria/piloto .NET.
- Para fechar, o administrador AWS deve conceder apenas as ações necessárias ao papel de provisionamento/observabilidade, limitadas aos parâmetros e recursos do piloto por ambiente. Não conceder leitura genérica de valores secretos a uma identidade de usuário.
- Nenhuma política IAM foi alterada nesta revalidação.

## Ordem recomendada para encerrar

1. Configurar os secrets de conta de teste no environment Android Dev e executar smoke autenticado Dev; repetir em HML.
2. Integrar e testar a barreira financeira para cliente antigo em Dev; exercitar criação, falha parcial, confirmação perdida, recuperação, isolamento e rollback.
3. Promover o financeiro em ordem Dev → HML → produção, mantendo gates desligados até cada conjunto de evidências passar.
4. Migrar as cinco esteiras MFE para artefatos Native imutáveis sem conflitar com o CD Webpack; executar smokes web e Android em cada etapa Dev → HML → produção.
5. Aprovar a infraestrutura isolada do piloto .NET 11 e a política IAM/SSM, rodar uma API piloto e só então planejar as outras cinco.
6. Repetir o fluxo real de convite/membership nos três ambientes com contas de teste.
7. Habilitar plano/regra de revisão do GitHub e verificar uma PR de teste com uma aprovação requerida.
8. Atualizar esta lista somente após os workflows, hashes, versões e resultados de cada etapa estarem registrados.

Apple/TestFlight continua adiado, conforme decisão anterior.
