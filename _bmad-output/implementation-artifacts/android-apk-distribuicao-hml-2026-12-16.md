# APK de distribuição Android em homologação — 16/12/2026

O emulador Android API 35 instalou o APK assinado 1.0.3, build 4, e abriu a tela de login. O teste conferiu o SHA-256 `9b7d8a7112a2db79878f4183b53090e94b6374f3f411238d7d7620fc7f25c6d9` antes de instalar. O arquivo de 5.360.089 bytes foi preservado em um release rascunho do repositório privado do app, para repetir o teste com o mesmo binário. [Execução no emulador](https://github.com/vyracare/vyracare-app-mobile/actions/runs/49961741111) e [PR mobile #4](https://github.com/vyracare/vyracare-app-mobile/pull/4).

O APK contém a configuração do canal HML e a URL de autenticação de homologação. O manifesto de HML retornou HTTP 200 e anunciou o bundle `b5477356e226-49525988351` para builds Android 1 a 4. O ZIP tinha `index.html` na raiz. O SHA-256 do ZIP e a assinatura RSA conferiram com o manifesto e com a chave pública extraída do APK. [Manifesto HML](https://d2jn6zv1s8t2bh.cloudfront.net/channels/hml.json).

A execução encontrou a tela de login, mas não localizou o bundle OTA selecionado no armazenamento do aplicativo em até 100 segundos. O resultado comprova a instalação e a abertura e deixa a ativação OTA em aberto. O primeiro ensaio exigiu ajuste de acesso ao KVM no runner. O segundo identificou um erro no script que descartava nós de acessibilidade sem filhos. Depois dessas correções, a CI Android/iOS e do contrato mobile passou no mesmo commit da execução. [CI padrão](https://github.com/vyracare/vyracare-app-mobile/actions/runs/49961749156).

O ensaio usa um emulador descartável. A revisão do script é experimental. O APK foi mantido como artefato privado de teste e a Play Store não recebeu uma versão nova.
