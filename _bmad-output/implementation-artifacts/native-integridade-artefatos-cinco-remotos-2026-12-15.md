# Integridade dos artefatos Native Federation — 15/12/2026

## Objetivo

Aumentar a verificabilidade da CI experimental dos cinco remotos. Cada pacote continua fixado a uma execução e a um commit. A mudança adiciona o ID imutável do artefato do GitHub Actions e o SHA-256 do arquivo ZIP, verifica esses metadados antes do download e confere o digest antes de extrair qualquer arquivo.

## Artefatos fixados

| Remoto | Execução | Commit | Artefato | SHA-256 do ZIP |
| --- | ---: | --- | ---: | --- |
| Dashboard | 47149159798 | `a5c842107308a868d6bc3a30a65f5cb4b69353c1` | 15746383927 | `13cb9618b90fffd3c92174400b77c4b9d20db197f353c3a3a98c68c3a4317727` |
| Pacientes | 47649479533 | `a1a095dbf763ce8e94dbd50030bdfefb1154f2b0` | 15987447021 | `45c670a1af39e1f96e5d6f17d0115b2f3c64f08fae1b14d9084f87234393a138` |
| Perfil | 47397736629 | `25719411eb9629448bd884401918f3092803dab3` | 15876026042 | `17a5d8cc07a08c94f156530af4dd371f78c49f431a4eafdb9b81b51b95391a9b` |
| Procedimentos | 47648097136 | `f1cd543219c18e9c69f0da3f7b5e36aaa20e1272` | 15986599641 | `352462c77b085ee5571cbf859cf92f47d33b237cbc78f5f6e06351ddc513ea95` |
| Financeiro | 47650915846 | `ca78deb42ee067be7f708d0afb358e785d351164` | 15988875151 | `a54d6db24f0fbebc2357def30e1a48351addff7df391c1ae4a7264012d1a7080` |

## Validação local

- [x] Conferir via API do GitHub o nome, o ID, a validade, o run de origem, o commit e o digest publicado para cada artefato.
- [x] Baixar os cinco ZIPs pelo endpoint de artefatos do GitHub e comparar o SHA-256 calculado com o digest publicado. Os cinco valores coincidiram.
- [x] Extrair os ZIPs em uma pasta temporária e executar o verificador fixado em `19c4f5037da1a5fc824124e469a4d2bc64cf1912`. Os manifestos verificaram 317 arquivos ao todo.

## CI experimental

O [PR experimental #148](https://github.com/vyracare/vyracare-app-shell/pull/148) foi integrado à branch `experiment/native-five-remote-ci` no merge `9bbcc20d3728a69020dda4077e13a6cd77ac0128`. O [CI do head revisado](https://github.com/vyracare/vyracare-app-shell/actions/runs/49610379039) passou no build, na conferência dos cinco digests e no Chromium com sessão e APIs simuladas. A execução [pós-merge 49610777221](https://github.com/vyracare/vyracare-app-shell/actions/runs/49610777221) passou no build, na checagem dos cinco digests, na verificação dos manifestos e no Chromium sintético. A primeira execução [49609954860](https://github.com/vyracare/vyracare-app-shell/actions/runs/49609954860) detectou 404 nas chamadas REST por falta do owner no caminho. O commit `01d168e` corrigiu os dois caminhos. O fluxo não publica em ambiente.

## Limitações e continuação

Os pacotes fixados são os artefatos de desenvolvimento disponíveis nas execuções indicadas. A criação de novos artefatos Native Federation para revisões atuais dos cinco ramos `develop` ainda precisa ser automatizada e validada. A execução Chromium usa os cinco pacotes fixados e sessão/API sintéticas. Não valida autorização real, CDN, atualização OTA ou rollback em ambiente.
