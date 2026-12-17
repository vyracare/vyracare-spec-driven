# Operação de recuperação e reversão de recebimentos

## Recebimento pendente no navegador ou no Android

Peça ao operador que mantenha o dispositivo, o perfil do navegador e a conta usados para registrar o recebimento. No formulário, use **Consultar recebimento** antes de enviar outro lançamento. Reabrir a tela no mesmo perfil permite ao app consultar a chave guardada, nos casos em que o armazenamento continua acessível.

| Estado observado | Tratamento |
| --- | --- |
| O recibo retornou as parcelas originais e o aplicativo concluiu a recuperação | Confira as parcelas na lista de recebimentos da empresa e registre o resultado no atendimento. |
| O recibo confirmou as parcelas e a tela ainda mostra uma pendência | A gravação no servidor já foi confirmada. Repita somente a consulta do recibo no mesmo ambiente. Se a limpeza local continuar falhando, preserve o armazenamento e encaminhe ao suporte. |
| O recibo ainda não existe, a conexão caiu ou a API está indisponível | Preserve a chave. O resultado pode mudar se a operação ainda estiver em processamento. Aguarde e consulte novamente. Uma resposta 404 isolada não autoriza um novo cadastro. |
| As cópias locais divergem, estão ilegíveis ou o dispositivo anterior está inacessível | Bloqueie um novo lançamento referente à mesma cobrança até a conciliação pela equipe financeira. Preserve IndexedDB e localStorage do perfil. Registre horário, referência da cobrança, quantidade de parcelas, ambiente e versão do app. Se a chave da operação estiver disponível, consulte o recibo pelo contexto autorizado da própria empresa. Compare os identificadores com a listagem antes de considerar a operação encerrada. |

A migração preserva o registro durável quando encontra corrupção na cópia legada. A corrupção ou o conflito entre duas cópias válidas pode bloquear a recuperação automática. Preserve as duas cópias para conciliação. A interface não oferece exclusão manual. A limpeza da pendência só pode ser liberada após o servidor confirmar o recibo correspondente. Quando a identidade da operação não puder ser estabelecida, mantenha o atendimento em aberto para a conciliação financeira. Não envie senhas, tokens, identificação de pacientes ou o armazenamento completo do navegador para o chamado.

A [validação da migração](https://github.com/vyracare/vyracare-app-finance-mfe/pull/67) e os [testes de recuperação](financeiro-recuperacao-api-dev-2026-12-17.md) registram os cenários ensaiados. A conciliação assistida com as duas cópias irrecuperáveis ainda precisa de um exercício operacional.

## Reversão por empresa com gravações pendentes

O plano usa uma pausa de gravação da API por empresa. Ela deve impedir os POSTs antigos e V2 mesmo em dispositivos sem a pendência local e manter as consultas autenticadas de recibo. A API que aplica a pausa deve permanecer publicada durante o procedimento. A promoção deste mecanismo depende de validação em ambiente.

1. Aplique a pausa no cenário isolado. Verifique que novos POSTs recebem o bloqueio nas duas versões e que a consulta do recibo e a listagem continuam disponíveis. Verifique o comportamento de uma empresa fora da pausa.
2. Aguarde a conclusão das requisições iniciadas antes da troca de configuração e confira o estado das cobranças que estavam em andamento, inclusive em outros perfis e dispositivos.
3. Trate os resultados conforme a tabela. Se houver operação sem confirmação, mantenha o bloqueio da gravação. Os operadores podem consultar os recibos no cliente compatível durante a pausa.
4. Valide a versão de cliente que será usada depois da reversão. Retire a inscrição V2 com a pausa ainda em vigor. Confirme que as consultas funcionam nessa combinação e que os POSTs continuam bloqueados pelo servidor.
5. Retire a pausa quando os casos pendentes estiverem resolvidos. Verifique a criação permitida no cliente escolhido e confirme a integridade das parcelas. Registre a revisão implantada, a configuração e as evidências no checklist.

Os [PRs de API](https://github.com/vyracare/vyracare-api-finance/pull/55), [frontend](https://github.com/vyracare/vyracare-app-finance-mfe/pull/89) e [esteira Dev](https://github.com/vyracare/vyracare-infra-pipes-dot-net/pull/33) implementam o mecanismo. Até ensaiar o corte em cada ambiente, o checklist mantém a reversão com outros dispositivos como pendente.
