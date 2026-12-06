# Piloto Native Federation — pacientes

**Estado:** experimental, sem implantação. **Data:** 06/12/2026.

## Objetivo

Preparar o MFE de pacientes para Native Federation, preservando um build Webpack para comparação e reversão. O trabalho usa uma cópia isolada da `main` no commit `6f06d86` e não altera os ambientes.

## Evidências iniciais

- A branch `experiment/native-federation-user`, commit `a1a095d`, expõe `./App` e `./Routes`, preserva `build-webpack` e adiciona CI experimental para gerar pacotes duplos sem deploy.
- Com Node 24.15.0 passaram os 38 testes unitários existentes, o build nativo `development` e o build Webpack `development`. O builder Webpack registrou avisos de descontinuação e arquivos TypeScript não usados.
- O CI sem deploy passou para [dev](https://github.com/vyracare/vyracare-app-user-mfe/actions/runs/47649479533), [hml](https://github.com/vyracare/vyracare-app-user-mfe/actions/runs/47649479532) e [produção](https://github.com/vyracare/vyracare-app-user-mfe/actions/runs/47649479529). Após download, foram conferidos commit, ambiente e 64 hashes declarados em cada pacote, além das URLs das duas APIs por meio do verificador existente; essa verificação se limita aos padrões que o script reconhece. A CI usou credenciais AWS para CodeArtifact, não comprovou OIDC de implantação.
- O shell experimental `27fc8f2` carrega pacientes sob demanda por ponteiro local e mantém a configuração nativa vazia nos três ambientes. Build development e production e 152 testes existentes passaram. No Chromium mobile, o artefato nativo dev de CI abriu a listagem e as telas de cadastro e edição; uma falha do remoto foi isolada e o login permaneceu acessível. As respostas foram simuladas, chamadas externas bloqueadas e nenhuma alteração enviada. Isso não comprova autenticação, autorização, isolamento, persistência, CDN ou dispositivo reais.

## Critérios pendentes

- [x] Confirmar os builds e testes das três configurações no CI; inspecionar a procedência e os hashes declarados e verificar URLs dos artefatos baixados.
- [ ] Ampliar a integração com testes de envio de cadastro e edição usando respostas sintéticas; as telas e a falha controlada já foram exercitadas localmente.
- [ ] Validar autorização, isolamento entre empresas, persistência, CDN, rollback, CSP e Android instalado.
- [ ] Promover somente após os gates em dev, homologação e produção, registrando as evidências.

Não mesclar nem publicar a branch experimental antes da revisão integrada.
