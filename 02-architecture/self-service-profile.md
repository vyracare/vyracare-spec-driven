# Autogerenciamento de perfil e senha

## Contrato e privacidade

Os endpoints da API de autenticação exigem JWT válido. A identidade vem exclusivamente das claims `sub` (ou identificador equivalente), `tenant_id` e `membership_id`; o cliente não informa o ID de outra conta. A consulta e as atualizações também conferem usuário ativo, tenant e vínculo no documento persistido. A foto é dado pessoal: não incluir conteúdo de foto, senha ou hash em logs, e não armazenar a foto no navegador de forma persistente. O retorno da foto usa `Cache-Control: no-store`.

- `GET /api/auth/me`: retorna `{ "photo": "..." }`, vazio se ainda não existe foto.
- `PUT /api/auth/me/photo`: recebe `{ "contentType": "image/jpeg|image/png", "base64": "..." }` e retorna a foto normalizada. Limite de 512 KiB antes de codificar e 2048 pixels por lado. A API decodifica o conteúdo, confere o formato, redimensiona até 256 pixels e regrava como PNG; entrada inválida não altera a foto.
- `PUT /api/auth/me/password`: recebe `{ "currentPassword": "...", "newPassword": "..." }`; a nova senha deve ter 6 a 1024 caracteres. O servidor verifica a senha atual e aplica atualização condicional ao hash anterior, evitando sobrescrever uma alteração concorrente. As novas credenciais usam PBKDF2 com salt e hashes SHA-256 legados permanecem verificáveis.

Requisições sem autenticação são negadas; tenant ou vínculo ausente ou incompatível não permite consultar nem alterar o perfil. O seletor no navegador oferece validação inicial e mensagens acessíveis, mas a API é responsável pela validação definitiva. As rotas de gateway são explícitas e encaminham para a API, que valida o JWT da aplicação; o autorizador Cognito existente usa emissor diferente.

## Runtime e implantação

O processamento de imagens depende do SkiaSharp e de suas bibliotecas nativas Linux no pacote de execução. Validar o pacote Lambda e a arquitetura usada em cada ambiente antes de promover. Publicar primeiro uma versão do Design System contendo o seletor e atualizar a dependência do shell; builds locais com link para `dist` não comprovam a disponibilidade do pacote publicado. Aplicar as rotas por ambiente junto à API e verificar o roteamento antes de habilitar o shell.

Sequência obrigatória: dev, hml e prod, sem remover ou copiar dados entre ambientes. Em cada etapa registrar versão implantada, execução dos testes, acesso sem token e sem tenant, isolamento entre duas identidades sintéticas, rejeição de arquivos inválidos/corrompidos/grandes, persistência da foto após novo login, senha atual incorreta, nova senha e compatibilidade de credenciais legadas. Interromper a promoção se alguma verificação falhar ou não puder ser realizada. Preservar evidências sem segredos nem dados pessoais.

## Estado da verificacao

O seletor foi publicado no Design System 2.1.0. API e shell revisados foram promovidos sucessivamente para dev, homologacao e producao. A interface e a API passaram nos testes autenticados com contas sinteticas em dev e homologacao. Em producao o deploy passou, o login web respondeu HTTP 200 e as tres rotas de perfil sem credenciais responderam HTTP 401. Nao foi executado teste autenticado de foto ou troca de senha com conta de producao; esse passo permanece pendente de validacao funcional.

## Risco preexistente de recuperacao

O endpoint legado de recuperacao de senha permite redefinicao sem comprovar identidade. O usuario foi informado e escolheu manter temporariamente o fluxo atual; o risco continua presente e exige uma entrega especifica de recuperacao com verificacao de identidade. A nova alteracao autenticada de senha exige a senha atual e nao elimina esse risco. Tokens anteriormente emitidos nao sao revogados pela troca de senha.

## Evidencias de verificacao

A API passou em 42 testes .NET em Linux. Uma integracao isolada com MongoDB e duas identidades verificou autenticacao, isolamento da foto, entrada invalida e alteracao de senha; um smoke versionado tambem verifica alteracoes concorrentes. O shell passou em 129 testes e o Design System em 23 testes direcionados. Testes moveis automatizados em dev e homologacao verificaram contas sinteticas, foto, alteracao de senha e novo login. Esses testes nao equivalem a validacao autenticada de producao.

## Revisao e plano de recuperacao

A revisao identificou que a nova senha nao invalida tokens ja emitidos: eles permanecem validos ate sua expiracao. Nao existe ainda limite distribuido por conta para tentativas de senha atual. Hashes SHA-256 antigos continuam aceitos e so sao substituidos quando o usuario altera a senha; a migracao automatica no login requer trabalho separado. O fluxo publico legado de recuperacao insegura foi mantido por escolha explicita do usuario e permanece como risco prioritario.

Como senhas novas usam PBKDF2, reverter para uma versao antiga que so verifica SHA-256 impediria o login das contas que trocaram a senha. O rollback da API deve usar uma versao que mantenha o verificador compativel com ambos os formatos; nao restaurar o runtime legado puro. A foto usa SkiaSharp com biblioteca nativa Linux x86_64 no pacote, sendo necessario validar a funcao real apos cada deploy.

Apos revisao, o shell desconsidera carregamentos antigos de foto apos um upload, preserva uma nova selecao feita enquanto um envio esta pendente e direciona sessoes sem empresa para onboarding. O servidor aplica a orientacao EXIF antes de remover metadados; testes cobrem as oito orientacoes e um JPEG real.

## Previa da foto

O seletor generico `vc-image-picker` do Design System apresenta a imagem atual ou iniciais e gera uma previa local temporaria ao selecionar um JPEG/PNG valido. A imagem so e enviada ao salvar; URLs temporarias sao liberadas ao trocar, invalidar ou destruir o componente. O servidor continua responsavel pela validacao definitiva. O layout e responsivo e o controle nativo de arquivo permanece acessivel pelo teclado.
