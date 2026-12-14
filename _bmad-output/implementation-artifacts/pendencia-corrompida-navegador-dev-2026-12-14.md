# Pendência financeira corrompida no navegador e deploy em dev — 14/12/2026

O [PR #55 do MFE financeiro](https://github.com/vyracare/vyracare-app-finance-mfe/pull/55) foi integrado à develop e a [publicação em dev 49291305583](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/49291305583) concluiu com sucesso. A opção de criação segura permanece desativada e a publicação não comprova uso autenticado no navegador.

O [PR experimental #57](https://github.com/vyracare/vyracare-app-finance-mfe/pull/57), commit `bcfc6c6`, amplia o teste existente com duas abas Chrome: após corromper o fingerprint de uma pendência sintética no localStorage, a limpeza é recusada e ambas as abas continuam vendo o registro. O ensaio passou localmente no Chrome Windows. Consultar o CI do PR para validação adicional.

O teste não prova recuperação do registro corrompido, sincronização entre versões antigas e novas, falha de energia, IndexedDB integrado ou Android WebView. Nenhuma ativação foi realizada. Continuam pendentes as validações de integração e a promoção coordenada dev → homologação → produção.