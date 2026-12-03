---
title: 'Autogerenciamento de perfil e senha'
type: 'feature'
created: '2026-12-02'
status: 'in-review'
baseline_commit: '0862ef776c6474e4f14c7d8da5c4de2d451d0730'
route: 'dispatch'
review_loop_iteration: 0
context: []
---

<frozen-after-approval reason="intencao autorizada pelo usuario">

## Intent

**Problem:** Usuarios autenticados nao possuem uma pagina para incluir foto de perfil ou alterar a propria senha.

**Approach:** Criar acesso Meu perfil no menu existente, com foto e troca segura de senha, integrando shell, Design System e API autenticada.

## Boundaries & Constraints

**Always:** Operacoes somente sobre a identidade autenticada e tenant valido; exigir senha atual; restringir conteudo e tamanho da foto; usar componentes reutilizaveis do Design System; preservar compatibilidade das credenciais existentes; testar e promover dev, hml e prod sequencialmente; documentar e registrar commits.

**Never:** Expor hash, permitir editar outra conta, aceitar uploads arbitrarios ou remover dados entre ambientes, ou liberar endpoints sem autenticacao.

## I/O & Edge-Case Matrix

| Cenario | Entrada | Resultado | Erro |
|---|---|---|---|
| Foto | JPEG/PNG valido dentro do limite | Salva e atualiza avatar proprio | Dados invalidos sao rejeitados |
| Senha | Atual correta e nova valida | Atualiza credencial propria | Senha errada nao altera dados |
| Isolamento | Usuario diferente ou token ausente | Dados protegidos | 401/403 |
| Falha de arquivo | Tipo invalido, conteudo corrompido ou tamanho excedido | Foto permanece inalterada | Mensagem acessivel |

</frozen-after-approval>

## Code Map

- `vyracare-app-shell/src/app/components/wrapper/` -- menu e navbar existentes; reaproveitar `profileActions`.
- `vyracare-app-shell/src/app/app.routes.ts` -- rota autenticada; `services/auth` e interceptor ja tratam sessao.
- `vyracare-design-system/libs/vyracare-ui/src/lib/components/` -- navbar e avatar aceitam imagem; acrescentar seletor de imagem generico se ausente.
- `vyracare-api-authentication/Features/Auth/` -- novos casos de uso self; identidade deriva de claims e nunca de ID do cliente.
- `vyracare-api-authentication/Infrastructure/Persistence/` -- projecoes e atualizacoes parciais, senha com comparacao atomica.
- `vyracare-api-authentication/Infrastructure/Security/` -- senha legada usa SHA-256 deterministico; nova senha deve usar hash adaptativo e leitura legada deve continuar funcionando.
- `vyracare-infra-pipes-dot-net/infra/main.tf` e workflow CD -- rotas explicitas e importacao Terraform.

## Tasks & Acceptance

**Execution:**
- [x] Design System -- implementar seletor de imagem reutilizavel e validar acessibilidade, tipo, limite e cancelamento.
- [x] API -- perfil proprio e foto com validacao real de conteudo, limites e isolamento; troca de senha com verificacao atual, hash adaptativo e escrita atomica.
- [x] Shell -- pagina responsiva, formulario, feedback e atualizacao do avatar, respeitando sessao e tenant.
- [x] Infra -- expor apenas rotas explicitas seguras, por ambiente, com testes de gateway.
- [x] `vyracare-spec-driven/02-architecture/` -- documentar contrato, limites, privacidade, runtime e rollout.
- [x] Validar testes e smoke em dev e hml antes de prod; atualizar especificacoes, commits e pushes.
- [ ] Validar foto e alteracao de senha autenticadas em producao com conta apropriada.

**Acceptance Criteria:**
- Dado usuario autenticado, ao abrir menu de perfil, encontra Meu perfil e acessa pagina responsiva.
- Dado arquivo valido, ao salvar, usuario ve propria foto, inclusive apos novo acesso; outro usuario nao pode modifica-la.
- Dada senha atual incorreta, nenhuma credencial muda; com senha valida, login com nova senha funciona e senha antiga deixa de funcionar.
- Dadas credenciais legadas, o login existente continua funcionando.
- Dados sem tenant ou sem autenticacao nao permitem acessar ou alterar perfis.
- Dado fluxo promovido, evidencias e bloqueios ficam registrados por ambiente.

## Implementation Notes

Design System 2.1.0 fornece seletor de imagem generico. A API valida imagem, aplica orientacao EXIF, limita tamanho e exige identidade, tenant e vinculo validos. A nova senha usa hash adaptativo e comparacao atomica. O shell preserva selecoes durante envios e descarta respostas antigas. A sessao sem tenant e direcionada ao onboarding.

## Spec Change Log

## Review Triage Log

Corrigidos: conflito entre resposta antiga e upload; selecao trocada durante upload; orientacao EXIF; acesso sem tenant. Permanecem registrados em deferred-work.md o fluxo legado de recuperacao sem validacao de identidade (mantido por escolha do usuario), limite distribuido de tentativas, revogacao de tokens e migracao dos hashes legados. Rollback deve manter verificador PBKDF2.

## Verification

**Testes:** 42 testes .NET em Linux, 129 testes no shell e 23 direcionados no Design System. Integracao isolada com MongoDB e identidades sinteticas; testes moveis em dev e hml verificaram foto, troca de senha e novo login. Smoke versionado verifica alteracoes concorrentes. As correcoes posteriores foram promovidas em dev, hml e prod. Testes autenticados com contas sinteticas passaram em dev e hml apos os deploys; em prod o login retornou HTTP 200 e as tres rotas sem credenciais retornaram HTTP 401. Falta teste autenticado de foto e senha em producao.


**Promocao:** API runs 47026957252 (dev), 47027456453 (hml), 47028126548 (prod); shell runs 47026997743 (dev), 47027457015 (hml), 47028553681 (prod). Orquestracao mobile web-shell-published 47027824681 (hml) e 47028682135 (prod) finalizou com sucesso. A conclusao dessa esteira nao comprova instalacao nem carregamento no aparelho.
