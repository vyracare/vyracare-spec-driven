# BMAD Method no VyraCare

O BMAD Method substitui o AI-DLC como metodo operacional adotado a partir de 02/12/2026. A especificacao central continua no `vyracare-spec-driven`; regras de seguranca, Design System, isolamento entre tenants e promocao dev -> hml -> prod continuam obrigatorias.

## Instalacao

O instalador oficial `bmad-method@6.12.0` foi executado neste repositorio com o modulo BMM e integracao Codex. A configuracao e os workflows ficam em `_bmad/` e as skills do Codex em `.agents/skills/`. A versao esta fixada no manifesto `_bmad/_config/manifest.yaml`; seguir a documentacao oficial para avaliar upgrades. O guia oficial consultado recomenda 6.12 estavel em vez da linha 7 de pre-visualizacao; verificar o estado atual antes de atualizar.

A linguagem de comunicacao e documentacao esta configurada para portugues. Saidas temporarias de planejamento e implementacao usam `_bmad-output/`; decisoes aceitas, especificacoes, arquitetura, testes e evidencias relevantes devem ser incorporados aos documentos duraveis desta base.

## Fluxo

1. Consultar as especificacoes existentes e selecionar workflow BMAD proporcional ao risco e escopo; para uma iniciativa ampla, registrar requisitos, arquitetura, epicos e historias antes da implementacao.
2. Planejar criterios de aceite, seguranca, dependencias, observabilidade e rollback, incluindo ambiente e compatibilidade.
3. Implementar e revisar com os workflows BMAD disponiveis na instalacao; testes e verificacoes nao sao substituidos pela geracao de documentos.
4. Promover e validar em dev, hml e prod nessa ordem, respeitando revisoes e protecoes dos repositorios.
5. Atualizar especificacoes e runbooks, registrar evidencias e bloqueios e realizar commits e pushes dos repositorios alterados.

A documentacao historica [AI-DLC](./ai-dlc.md) e preservada como registro do processo anterior; nao e o metodo ativo. Configuracao instalada nao implica que historias ou workflows tenham sido executados para entregas anteriores.

Referencia: https://github.com/bmad-code-org/BMAD-METHOD

## Ambiente Windows local

Nesta maquina, o Python 3.12 gerenciado pelo uv foi bloqueado pela politica de Controle de Aplicativo (erro 4551), enquanto o Python 3.11 instalado pelo uv executou corretamente. Para executar o renderizador BMAD nesta sessao, foi usada temporariamente a variavel UV_PYTHON apontando para esse Python 3.11; nenhuma politica do Windows foi alterada. O caminho e especifico da maquina e deve ser verificado antes de reutilizar. Se a politica voltar a bloquear o executavel permitido, seguir a politica local em vez de contorna-la.
