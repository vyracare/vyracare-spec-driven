# Smoke autenticado da WebView Android em homologação — 20/12/2026

## Resultado

O smoke autenticado de homologação passou em 20/12/2026 na execução [50597652249](https://github.com/vyracare/vyracare-app-mobile/actions/runs/50597652249). A esteira confirmou o shell atual publicado em HML, montou um APK diagnóstico e executou no emulador Android API 35:

- Formulário de login visível na WebView.
- Criação de uma organização e usuário sintéticos de HML: HTTP 201.
- Login da sessão sintética pela WebView: HTTP 200.
- Consulta `GET /api/finance/entries` autenticada: HTTP 200, lista vazia.
- Conclusão `PASS` do script de smoke.

A validação usou o APK debug `1.0.3-hml-ci-smoke`, `versionCode 10304`, composto com o artefato `mobile-shell-dist` da execução HML do Shell [50593020070](https://github.com/vyracare/vyracare-app-shell/actions/runs/50593020070), branch `release/v2026.12.20.25`, SHA `7019e426010a7f98262973a9ddd073ddd3442bcb`. O artefato tinha ID `17352273786` e digest `sha256:c716a61b7027cb252a79407e1c280e92da85789ff9e53393f351238c2bfa8033`.

## Correções na esteira

- [PR mobile #10](https://github.com/vyracare/vyracare-app-mobile/pull/10): tornou selecionável a execução do Shell HML, validando que a execução veio do workflow `PR TO MAIN` e que o deploy HML passou. Integrado após CI Android, iOS e contrato.
- [PR mobile #11](https://github.com/vyracare/vyracare-app-mobile/pull/11): substituiu uma falha rígida de `/dev/kvm` por fallback de aceleração. Integrado após CI Android, iOS e contrato. O teste mostrou que o fallback de software demorou demais para esse emulador; a execução foi cancelada antes da autenticação.
- [PR mobile #12](https://github.com/vyracare/vyracare-app-mobile/pull/12): aplica a regra `udev` antes de verificar acesso ao KVM e escolhe a aceleração depois dessa verificação. Integrado após CI Android, iOS e contrato. Na execução aprovada, `/dev/kvm` ficou acessível e a action registrou `disable Linux hardware acceleration: false`.

## Dado sintético criado

A execução criou uma organização sintética em HML com o marcador `smokefin-android-hml-50597652249-9f16fd1d` e e-mail `smokefin-android-hml-50597652249-9f16fd1d@example.invalid`. A esteira não remove esse cadastro; manter o marcador no inventário facilita a limpeza ou reconciliação futura. Nenhuma senha ou token foi registrado nesta evidência.

## Limites

Este resultado confirma o login e a leitura da lista vazia no APK diagnóstico WebView contra HML. Não confirma escrita financeira, isolamento entre múltiplas empresas, versão antiga do APK, mudanças de rede, recuperação/rollback nem produção. Também não publica ou promove o APK na Play Store. A matriz Android e a ativação gradual permanecem abertas no checklist.