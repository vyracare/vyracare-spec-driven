# APK legado e leitura financeira autenticada em Dev — 19/12/2026

## Resultado

O workflow [Experimental Dev legacy Android APK smoke, execução 50500501241](https://github.com/vyracare/vyracare-app-mobile/actions/runs/50500501241) terminou com sucesso nos dois jobs:

| Perfil | Resultado comprovado |
| --- | --- |
| Pixel 2, Android API 35 | Instalou o APK original `1.0.1 build 2`, autenticou na conta sintética de Dev, manteve o bundle da OTA `892b21fbbb4d-49525415293` após reinício e abriu Recebimentos exibindo a fatura sintética. |
| Pixel 3, Android API 35 | Repetiu os mesmos passos e exibiu a mesma fatura sintética. |

O APK foi obtido do release privado e validado no workflow pelo SHA-256 `0913e3b27f3a1100a9142a86d0f54e0b7366332be511c033368bc59b49a5e495`. A automação está no branch experimental `experiment/legacy-apk-dev-authenticated`, commit `d2f0dc7`. O workflow usa `fail-fast: false` para que uma falha num perfil não cancele o outro.

## Preparação e rastreabilidade dos dados sintéticos

Os registros pertencem somente ao ambiente de desenvolvimento e não incluem dados pessoais reais:

| Identidade/registro | Identificadores |
| --- | --- |
| Conta sintética anterior | `smokefin-dev-2d1fa48ef346@example.invalid`; tenant `6b2695c96514eff2e843acbc`. |
| Lançamento de caixa sintético anterior, criado durante a primeira tentativa | Marcador `smokefin-dev-2d1fa48ef346`; ID `6b2695cb1d39fa6a0441fb31`; receita Pix confirmada de R$ 1,23. Não é a fatura exibida neste ensaio. |
| Conta usada na execução aprovada | `smokefin-dev-d70d8cc5258c@example.invalid`; tenant `6b26980b647a4e5bdb88395f`; organização com nome sintético igual ao marcador. |
| Fatura exibida nos dois aparelhos | Marcador/descrição e cliente `smokefin-dev-d70d8cc5258c`; ID `6b26980c1d39fa6a0441fb32`; R$ 1,23; vencimento sintético em sete dias a partir da criação. |

Antes do teste de UI, a API financeira autenticada confirmou a criação HTTP 201 e a consulta da fatura pela busca do marcador. O segredo de CI contém apenas as credenciais da conta sintética usada no teste e está guardado em `vyracare-app-mobile` → GitHub Actions environment `legacy-apk-dev-auth` → `VYRACARE_LEGACY_DEV_ACCOUNT`. O valor do segredo não foi incluído no repositório nem nos logs.

Os dois registros da conta anterior e a fatura permanecem no banco de Dev para permitir repetição e inspeção. Não foi localizada uma rota de exclusão de faturas; nenhum dado foi removido.

## Limites

Este ensaio comprovou instalação, login, atualização web OTA após reinício e leitura autenticada da fatura em dois perfis de emulador. A fatura foi criada pela API para preparar a validação; a interface antiga não foi usada para gravar. O ensaio não comprova reconciliação de uma pendência local entre aparelhos, concorrência, alternância entre versões, falhas de conectividade, isolamento entre empresas, criação de fatura pelo formulário legado, nem a matriz de HML e produção.

O log registrou avisos transitórios de inicialização do ADB/ColorBuffer, mas ambos os jobs concluíram e emitiram as verificações `PASS` de OTA, autenticação, abertura de Recebimentos e exibição do marcador.
