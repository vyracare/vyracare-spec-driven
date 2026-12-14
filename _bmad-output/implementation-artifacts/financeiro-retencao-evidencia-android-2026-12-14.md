# Retenção de evidência e preparação Android — 14/12/2026

O artefato histórico do CI de homologação, cuja expiração estava prevista para 08/03/2027, foi preservado na [pré-release privada de evidência](https://github.com/vyracare/vyracare-app-finance-mfe/releases/tag/evidence-finance-hml-20261208) do próprio repositório. O asset e a cópia obtida por download têm SHA-256 `aefad4737629983219a6dee86efbbd00df9b63ed259146c495c2383950b28a7b`, igual ao artefato original. A revisão alvo é `aa30394a360111976a804be437a72f1fe0c34853`.

O [PR #52](https://github.com/vyracare/vyracare-app-finance-mfe/pull/52) altera a esteira do ensaio para baixar essa cópia preservada e continuar exigindo a mesma soma SHA-256. A [execução 49277277554](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/49277277554) valida o acesso e o cenário. A pré-release é evidência técnica e não é uma publicação do aplicativo. A cópia não comprova igualdade byte a byte com o pacote de produção anteriormente servido.

As ferramentas oficiais Android Platform-Tools foram extraídas em pasta temporária, com `adb` versão 37.0.3. A consulta `adb devices` não encontrou dispositivos conectados. O teste do Android WebView permanece pendente de um dispositivo ou emulador disponível e autorizado, além da preparação de um ambiente de dados sintéticos. A barreira e o fluxo financeiro seguro seguem desativados.
