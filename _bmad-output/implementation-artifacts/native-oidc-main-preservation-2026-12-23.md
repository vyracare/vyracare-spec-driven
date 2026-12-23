# Native Dev — preservação do publisher `main` — 23/12/2026

## Achado

A reauditoria read-only comparou os trust policies AWS das oito roles de upload/promoção dos remotos Usuários, Perfil, Atendimentos e Financeiro com os workflows atuais. Os quatro MFEs chamam os reusable workflows versionados em `5e19c0bd18aa11962b035a6d1c3fedd9dd89d8b0` nas publicações da branch `main`. Cada role observada tinha uma declaração experimental no pin antigo `4132bf17…` e uma segunda declaração separada de `main` no pin atual.

O plano inicial da transição registrada no PR Infra Angular [#46](https://github.com/vyracare/vyracare-infra-pipes-angular/pull/46) colocava os pins antigo e atual na declaração experimental única. Se aplicado, removeria a declaração de `main` e interromperia as publicações atuais desses remotos. A reauditoria detectou isso antes do apply; nenhuma trust policy foi alterada.

## Correção integrada

O PR [Infra Angular #59](https://github.com/vyracare/vyracare-infra-pipes-angular/pull/59) foi integrado em 23/12/2026 ao branch experimental `experiment/native-dev-release-role-contract-20261216`, commit `51eb8698756bb0ae9aa8144e02bb2a763dca8047`.

O gerador e os contratos Terraform agora mantêm duas declarações `StringEquals` em cada role:

1. A branch experimental exata do remoto aceita os pins anterior e atual do workflow reutilizável.
2. `refs/heads/main` aceita somente o pin atual observado nos workflows de publicação.

O `sub`, `aud`, GitHub Environment, caminho completo do reusable workflow e separação entre uploader/promoter permanecem específicos. Não foram ampliados os escopos S3 ou CloudFront.

## Validação

- Os testes `plan-dev-release-roles.test.cjs`, `plan-dev-remaining-release-roles.test.cjs` e `release-iam-design.test.cjs` passaram **18/18** localmente em Node 25.2.1.
- `terraform plan` consultou o state S3 remoto `native-federation/dev/remaining-release-roles/terraform.tfstate` e produziu **0 to add, 8 to change, 0 to destroy**. As oito mudanças são atualizações de trust; o diff mostra as declarações `main` preservadas no pin atual.
- Nenhuma alteração foi aplicada na AWS e não houve chamada real a `sts:AssumeRoleWithWebIdentity` nesta validação.
- A verificação de status do PR não mostrou checks remotos. O bloqueio de billing/limite de GitHub Actions permanece registrado separadamente; os testes locais e o plano não substituem o fluxo hospedado.

## Próximos gates

- Depois de liberar a conta de Actions, executar o publisher experimental real e confirmar claims OIDC e a assunção das roles restritas.
- Aplicar o plano apenas pelo workflow OIDC aprovado e conferir as oito policies implantadas.
- Validar o publisher da `main` e o piloto experimental sem ampliar subject, environment ou permissões de recurso.
- Implementar e validar rollback Native, retenção/lifecycle dos objetos e smoke autenticado Android conforme o checklist geral.

**Estado:** código corrigido e integrado no branch experimental; AWS inalterada; migração e fechamento geral ainda pendentes.
