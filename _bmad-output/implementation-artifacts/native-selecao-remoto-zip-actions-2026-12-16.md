# Selecao local de um MFE do artefato agregado Native Federation

## Objetivo

Validar um passo local para separar um unico microfrontend do artefato agregado gerado pela esteira Native Federation, mantendo a relacao verificavel entre o ZIP recebido, o SHA de origem, a proveniencia dos arquivos e o plano versionado de Dev. Este passo prepara material revisavel; nao publica nem promove uma versao.

## Implementacao

O shell adicionou `experiments/native-federation/prepare-single-remote-release.cjs` no PR [vyracare-app-shell #157](https://github.com/vyracare/vyracare-app-shell/pull/157), commit `1a6715f2bb79fb57dceedc5ceba8e2b2ce2a6254`. O codigo le o ZIP original e extrai o remoto solicitado diretamente do arquivo. Ele nao aceita uma pasta extraida independente, para impedir que uma arvore diferente, com manifestos e hashes recalculados, seja confundida com o ZIP validado.

O adaptador exige o SHA-256 esperado do ZIP e o SHA completo de `develop`. Ele valida o manifesto de origem, os hashes declarados em `artifact-provenance.json`, o digest que compoe o plano de release, o prefixo `releases/dev/<commit>/<digest>` e a lista exata de arquivos daquele plano. A saida local contem o pacote selecionado em `bundle/`, o `publication-plan.json`, o `source-heads.json` e um `selection.json` de evidencia.

## Evidencia executada

- Artefato GitHub Actions: ID `17014480585`, run `49825644621`, nome `dual-five-current-develop-49825644621`.
- Tamanho do ZIP baixado: `18,108,932` bytes.
- SHA-256 do ZIP: `aa2bf3b9222cf5cd8c4674797412cd695075322f14a6268ee756c2debc581cd1`.
- Remoto selecionado: Dashboard, repositorio `vyracare-app-dashboard-mfe`.
- Commit `develop` capturado no manifesto do artefato: `acda6282b8b0d4870272cb5fea2e16db8c322372`.
- Arquivos do bundle verificados pelo manifesto: `64`; arquivos declarados no plano Dev, incluindo a proveniencia: `65`.
- `artifactDigest` do plano: `197f8beb7c8ca04d1709e3659104c05b5d35f5175ad6bc8f5d4dc65c1bdbf33d`, igual ao SHA-256 de `artifact-provenance.json`.
- A extracao foi feita no diretorio temporario local `native-dashboard-release-17014480585-v8`; nao houve upload nem escrita em AWS.
- Testes locais do adaptador: `7/7`; conjunto Node Native Federation: `23/23`.
- CI do PR #157: run `49839567189`, job `package-tests` aprovado.

Os testes cobrem selecao de um remoto, incompatibilidade de digest e SHA, arquivo adulterado, plano incompleto, proveniencia historica sem os campos adicionados posteriormente, ZIP truncado, caminho inseguro, entradas duplicadas, offset local invalido e compressao DEFLATE. Um caso com ZIP valido e arvore extraida coerente mas alterada e recusado como entrada separada; o adaptador trabalha somente com os bytes do ZIP validado.

## Limites do leitor ZIP

O leitor foi delimitado ao formato atual do artefato do GitHub Actions: ZIP classico, de um volume, com arquivos armazenados ou DEFLATE. ZIP64, criptografia e outros metodos sao rejeitados. Ha limites de 20.000 entradas, 128 MiB expandidos por arquivo e 512 MiB expandidos por artefato.

## O que esta evidenciado e o que falta

Concluido: integridade local do ZIP do Actions, selecao de um remoto, comprovacao do commit capturado, hashes de arquivos e correspondencia do plano sintetico de Dev.

Pendente: validar permissao de escrita no S3, CORS e CDN reais, executar uma publicacao isolada de um remoto em Dev, conferir o ponteiro efetivo, exercitar rollback em ambiente e entao seguir os gates de homologacao e producao. Este PR nao altera os gates nem marca publicacao como concluida.
