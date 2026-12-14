# Orientação de recuperação de recebimento — 14/12/2026

O [PR #58 do MFE financeiro](https://github.com/vyracare/vyracare-app-finance-mfe/pull/58) ajusta a orientação do fluxo seguro experimental quando a pendência local não pode ser verificada, consultada ou limpa após confirmação. A mensagem orienta a conferir os recebimentos e procurar suporte antes de registrar novamente; o caso de confirmação com limpeza pendente mantém o estado pendente e não repete o envio. O teste específico e a suíte Angular passaram na [esteira 49295105332](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/49295105332).

O PR foi integrado à develop; consultar sua esteira de publicação antes de afirmar o resultado do deploy. O recurso permanece desativado em todos os ambientes. A mudança não recupera automaticamente dados corrompidos, não substitui a integração segura de armazenamento e não comprova a experiência Android WebView ou a promoção a homologação e produção.

A etapa de implantação em dev da [execução 49307748578](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/49307748578) concluiu com sucesso; as demais etapas de release devem ser verificadas na execução. O teste Android permanece pendente: a consulta ao ADB não encontrou dispositivo conectado.
