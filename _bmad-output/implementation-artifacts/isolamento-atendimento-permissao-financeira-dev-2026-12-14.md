# Isolamento de atendimento e permissão financeira em dev — 14/12/2026

Foram criadas em dev duas empresas e duas contas administradoras sintéticas independentes, identificadas como teste. A empresa A criou um atendimento sintético com referências de teste: a leitura pela empresa A retornou HTTP 200 e pela empresa B retornou HTTP 404. O atendimento e suas referências são dados artificiais e permanecem na base de desenvolvimento.

A empresa A cadastrou um funcionário sintético com cargo Recepcionista e nível Operacional. Após login, uma consulta GET aos lançamentos financeiros com esse perfil retornou HTTP 403. A conta de funcionário também permanece identificada como teste em dev. Nenhuma senha ou token foi documentado.

Este ensaio cobre leitura cruzada de um atendimento e negação de leitura financeira de um perfil específico. Não comprova edição entre empresas, demais perfis e operações, nem a gravação financeira parcelada. Não houve teste nem publicação em homologação ou produção; o fluxo financeiro transacional experimental continua desativado.