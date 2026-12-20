# Evidência do smoke Native Android em Dev — 20/12/2026

## Resultado da execução

- O workflow [Native Federation Android WebView diagnostic #50683973350](https://github.com/vyracare/vyracare-app-mobile/actions/runs/50683973350) foi disparado em `main` para `dev`.
- O job de build passou: conferiu run, ID, nome e SHA-256 do artefato Native; compilou e reteve o APK de diagnóstico.
- O job Android passou pela validação de formato do secret `NATIVE_DEV_TEST_JWT`, iniciou o emulador e instalou o APK.
- O teste encerrou com `Timed out waiting for the authenticated app entry point`, antes de injetar o JWT. O job não chegou a chamar as APIs nem a validar as cinco rotas. O smoke HML foi ignorado por ser uma execução selecionada para Dev.
- A execução não fez escrita de negócio nem ativou OTA. O APK ficou disponível como artefato diagnóstico, com retenção de um dia.

## Estado dos bundles Native de Dev

O APK continha o shell do artefato `native-dev-versioned-web-17b4e736deff3d99ef2d9b1218a3c637c6eaea82`, produzido pelo [run do shell #50679872948](https://github.com/vyracare/vyracare-app-shell/actions/runs/50679872948). Seu `remoteEntry.json` declara `@angular/core` versão `22.3.4`, `strictVersion: true` e singleton.

Na inspeção anterior, os cinco CloudFront de Dev serviam `pointers/dev/current.json` e entries versionadas, mas os remotes publicados declaravam `@angular/core` `22.3.0`, diferente do singleton estrito `22.3.4` do shell. O log do smoke não capturou uma exceção de versão; portanto, essa divergência era um bloqueio confirmado de composição, mas não estava demonstrada como causa única do formulário ausente.

O novo [run #50687505976](https://github.com/vyracare/vyracare-app-shell/actions/runs/50687505976) construiu cinco bundles correntes em SHAs imutáveis, passou o smoke Native em Chromium e gerou entries que declaram `@angular/core` `22.3.4`. Ainda não houve publicação AWS; os pointers de Dev não foram atualizados por esse workflow. Consulte [a evidência detalhada do build](native-five-current-bundles-build-2026-12-20.md).

O caminho sem versão `https://<remote>/native/remoteEntry.json` responde 403 porque não é o endereço publicado pelo modelo atual. O caminho válido é primeiro consultar `pointers/dev/current.json` e, então, carregar o campo `nativeEntry` versionado. Não se deve corrigir esse 403 adicionando objetos mutáveis na raiz.

## Próximos gates

1. Atualizar as esteiras Native de Dev para consumir o novo artefato validado #50687505976, incluindo criar a esteira ausente do alvo Dashboard.
2. Publicar os remotes em Dev pela esteira versionada e confirmar novamente os cinco pointers e entries.
3. Reexecutar o smoke autenticado Android Dev e verificar cinco rotas, chamadas somente de leitura e resposta da API.
4. Cadastrar o secret `NATIVE_HML_TEST_JWT` diretamente em `vyracare-app-mobile` → Settings → Environments → `native-hml-webview`, sem compartilhar o JWT no chat; depois executar o mesmo smoke com o artefato HML exato.
5. Só depois dos gates de Dev e HML, revisar a promoção para produção. Nenhuma promoção de app/OTA foi feita neste passe.

## IAM observado

A identidade local conseguiu listar as distribuições CloudFront e os objetos S3 versionados. `access-analyzer:ListAnalyzers` continua retornando `AccessDeniedException`. A trust policy consultada para o piloto de upload do MFE User exige a branch `experiment/native-federation-user`, o GitHub Environment `nf-oidc-pilot` e o workflow reutilizável fixado por SHA. A role de promoção usa condições equivalentes. Nenhuma política IAM foi alterada.
