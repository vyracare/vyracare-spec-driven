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

## Estado da verificação

A implementação está em andamento; não há evidências aqui de implantação ou smoke em dev, hml ou prod. O build e testes locais não substituem a verificação de gateway, persistência e runtime de cada ambiente. Antes de promover, integrar os commits às branches atuais de cada repositório e validar novamente.

## Risco preexistente de recuperacao

O endpoint legado de recuperacao de senha permite redefinicao sem comprovar identidade. O usuario foi informado e escolheu manter temporariamente o fluxo atual; o risco continua presente e exige uma entrega especifica de recuperacao com verificacao de identidade. A nova alteracao autenticada de senha exige a senha atual e nao elimina esse risco. Tokens anteriormente emitidos nao sao revogados pela troca de senha.

## Evidencias locais

Na branch atualizada da API, 33 testes .NET passaram em container Linux; um teste integrado isolado com MongoDB e duas identidades verificou autenticacao, isolamento da foto, imagem invalida, senha atual incorreta, troca de senha e login legado. O shell passou em 123 testes e limiar de cobertura antes da ultima verificacao adicional; o seletor e campo do Design System passaram em 23 testes direcionados. A promocao remota e testes de dispositivo permanecem pendentes.
