# Verificação autenticada de leitura em desenvolvimento

Execute `powershell -File .\05-operations\smoke-autenticado-dev.ps1` a partir da raiz deste repositório e informe, na janela local, uma conta de teste de desenvolvimento vinculada a uma empresa e com acesso às três áreas. Não compartilhe senha ou token. A ferramenta mostra apenas códigos HTTP e não grava respostas em arquivos; não segue redirecionamentos.

O script autentica na API de dev e consulta as listas de atendimentos, pacientes e lançamentos financeiros usando GET. Uma resposta 403 pode indicar falta de permissão da conta. O login pode atualizar o vínculo de empresa do usuário quando há um único vínculo legado disponível. Mesmo que todas as consultas retornem sucesso, isso não comprova criação, edição, isolamento entre empresas, desempenho nem operação de homologação ou produção. Use uma conta sintética e permissões apropriadas.
