# Piloto de conclusão da migração de pendências — 14/12/2026

O [PR experimental em rascunho #61](https://github.com/vyracare/vyracare-app-finance-mfe/pull/61) propõe um adaptador de armazenamento que copia uma pendência legada ao armazenamento durável, confirma a cópia e detecta registros inválidos ou divergentes. Após o coordenador confirmar o resultado no servidor, remove primeiro a cópia legada e depois a durável. Se a segunda remoção falhar, a cópia durável permanece para reconciliação, evitando ressuscitar a origem após a conclusão.

Quatro testes locais com armazenamentos simulados cobrem migração e conclusão, divergência, limpeza interrompida e gravação não confirmada. Um ensaio em Chrome com oito abas, localStorage, IndexedDB e Web Locks reais também passou. A esteira do PR deve ser consultada para verificar CI. Não houve chamadas à API nem ativação da funcionalidade.

O adaptador exige que cada operação ocorra sob o Web Lock compartilhado e que escritores de clientes antigos sejam efetivamente bloqueados antes do corte. A classe não consegue impor essa barreira no servidor e não está conectada ao formulário. Continuam pendentes testes de falha abrupta, integração API/navegador e Android, recuperação de dados corrompidos, estratégia de coexistência e rollback. A opção segura e a barreira V2 permanecem desativadas.

O workflow pontual `Verify restricted native OIDC STS in dev`, que apontava para uma role temporária já removida, foi desativado no GitHub Actions após nova consulta confirmar ausência da role. O arquivo e as evidências históricas continuam versionados; uma nova execução exige preparar outro piloto e reabilitar o workflow de modo controlado.

A [esteira 49330016486](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/49330016486) passou nos testes de armazenamento e navegador. O PR permanece em rascunho; isso não comprova integração ou segurança para ativação.
