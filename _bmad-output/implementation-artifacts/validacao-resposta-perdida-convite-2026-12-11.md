# Resposta HTTP perdida após aceitar convite — 11/12/2026

O [PR experimental #29](https://github.com/vyracare/vyracare-api-tenancy/pull/29) amplia o teste integrado de convite com um intermediário HTTP limitado a loopback. Ele encaminha a aceitação para a API, aguarda a resposta de sucesso do servidor e fecha a conexão com o cliente sem encaminhar cabeçalhos ou corpo. O cliente observa desconexão antes de receber uma resposta; uma nova chamada autenticada retorna o vínculo existente, enquanto outro usuário não consegue reutilizar o convite. A consulta interna confirma um único vínculo.

O cenário passou localmente em contêineres sintéticos com API .NET SDK 11.0.100, MongoDB 7 e Node. A [esteira experimental 48847336537](https://github.com/vyracare/vyracare-api-tenancy/actions/runs/48847336537) executa a suíte com .NET SDK 11.0.101. Não houve escrita em bases reais nem deploy.

O teste descarta a resposta após a API concluir a operação; não interrompe a conexão entre a API e o MongoDB, nem esgota as tentativas do driver. Permanecem a validação desse último caso, outros intercalamentos de concorrência e autorização e a verificação isolada de escrita antes da promoção ordenada de dev para homologação e produção.
