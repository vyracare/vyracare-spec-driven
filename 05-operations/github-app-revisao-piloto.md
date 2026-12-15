# Piloto de revisão de PR por GitHub App

O conector do Codex e o GitHub CLI atuam como `lenin123`. Essa identidade pode revisar PRs de outros autores quando possui acesso, mas o GitHub recusa a aprovação do próprio PR. Um merge administrativo aparece no histórico sem criar uma aprovação. A correção do shell chegou à produção por esse mecanismo, sem review registrado no PR #145.

1. Registrar uma GitHub App privada em `vyracare`, com escrita em pull requests. O piloto usa a página de cadastro por manifesto do GitHub com webhook desativado.
2. Instalar inicialmente em `vyracare-spec-driven` por meio da opção de repositórios selecionados. A organização confirma o cadastro e a instalação no navegador. O utilitário local protege a chave com a criptografia do usuário Windows.
3. Validar a atribuição da revisão em um PR de teste com um destino experimental. Emitir um token temporário para o repositório alvo e enviar a revisão vinculada ao SHA revisado. Conferir a aprovação registrada e, separadamente, se ela satisfaz a regra de proteção.
4. Ampliar o escopo apenas após confirmar o resultado esperado no piloto. A revisão automatizada deve ser identificável no histórico. Os critérios de revisão humana para produção dependem das regras da organização.

Referências: [registro por manifesto](https://docs.github.com/en/apps/sharing-github-apps/registering-a-github-app-from-a-manifest), [instalação](https://docs.github.com/en/apps/using-github-apps/installing-your-own-github-app) e [API de revisões](https://docs.github.com/en/rest/pulls/reviews).
