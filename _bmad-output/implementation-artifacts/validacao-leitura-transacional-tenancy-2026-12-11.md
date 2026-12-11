# Validação de leitura transacional de tenancy — 11/12/2026

## Objetivo

Verificar uma pré-condição da correção experimental de aceitação e recuperação de convites, sem criar ou alterar registros nas bases dos ambientes.

## Evidências

As configurações dos aliases `live` foram consultadas em `us-east-1`, e as credenciais necessárias foram utilizadas em memória, sem registrar valores ou endereços. Em desenvolvimento, homologação e produção, a conexão informou replica set, sessões e primário apto a receber escritas. Em cada ambiente, uma sessão executou uma consulta por identificador sintético, com projeção apenas do identificador, dentro de uma transação com leitura `snapshot`, seguida de cancelamento. Os três testes terminaram com sucesso.

O teste não criou registros, não alterou dados e não extraiu dados de usuários. A verificação de primário é uma característica da topologia: **não comprova permissão de escrita da conta nem sucesso de uma transação de escrita e commit**.

## Pendências para ativação

- Validar autorização e escrita transacional com dados e infraestrutura de teste isolados antes de qualquer promoção.
- Concluir os testes e a revisão de concorrência com suspensão ou revogação do vínculo e perda da confirmação de commit.
- Integrar e validar as alterações na ordem desenvolvimento, homologação e produção, respeitando os controles existentes. O experimento permanece isolado e esta verificação não constitui autorização para ativá-lo.
