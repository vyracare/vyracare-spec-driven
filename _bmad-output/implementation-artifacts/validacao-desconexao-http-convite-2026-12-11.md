# Recuperação de convite após desconexão HTTP — 11/12/2026

O [PR experimental de tenancy #28](https://github.com/vyracare/vyracare-api-tenancy/pull/28) adiciona um teste HTTP integrado em ambiente sintético. Após criar empresa e convite de teste, o cliente envia a aceitação autenticada e encerra a conexão ao receber os cabeçalhos HTTP 200, sem consumir o corpo. A repetição autenticada retorna o vínculo existente; outro usuário não consegue reutilizar o convite, e a consulta interna encontra um único vínculo para o usuário original.

O cenário passou localmente com API .NET SDK 11.0.100, MongoDB 7 e cliente Node em contêineres isolados. A [esteira experimental 48846707220](https://github.com/vyracare/vyracare-api-tenancy/actions/runs/48846707220) executa a verificação com .NET SDK 11.0.101. Nenhuma base real foi alterada.

O encerramento ocorre após os cabeçalhos de sucesso, quando a operação já retornou; o teste não simula perda antes da resposta, nem esgotamento de tentativas do driver. A validação dessas falhas, os demais cenários de autorização e concorrência e a verificação isolada de escrita transacional seguem necessários antes da promoção ordenada para dev, homologação e produção.
