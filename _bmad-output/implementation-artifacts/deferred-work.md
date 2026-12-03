- source_spec: `spec-autogerenciamento-perfil.md`
  summary: Substituir a recuperacao de senha publica sem verificacao de identidade por fluxo seguro.
  evidence: Vulnerabilidade preexistente confirmada; usuario informado escolheu manter temporariamente o fluxo atual.
- source_spec: `spec-autogerenciamento-perfil.md`
  summary: Definir revogacao de sessoes e limitacao distribuida de tentativas por conta para credenciais.
  evidence: Tokens emitidos seguem validos ate expirar e a operacao nao aplica limitacao por conta; a solucao exige contrato compartilhado entre APIs.
- source_spec: `spec-autogerenciamento-perfil.md`
  summary: Migrar hashes SHA-256 legados para hash adaptativo apos autenticacao bem-sucedida.
  evidence: Os hashes existentes continuam verificaveis e apenas a troca de senha os atualiza; a migracao precisa considerar concorrencia e rollback.
