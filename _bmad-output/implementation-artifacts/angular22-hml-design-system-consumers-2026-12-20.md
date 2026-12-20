# Consumidores do Design System na promoção HML — 20/12/2026

## Resultado

A publicação do Design System em HML foi concluída, mas os bundles das aplicações em HML não estão equalizados com esse pacote. O pacote HML publicado é @vyracare/design-system@2.2.0-hml.8.1 (workflow https://github.com/vyracare/vyracare-design-system/actions/runs/50610751651). Os manifests e locks das releases atuais mostram:

| Aplicação | Release HML | Dependência declarada | Versão travada |
| --- | --- | --- | --- |
| Shell | release/v2026.12.20.25 | ^2.2.0 | 2.2.0 |
| Dashboard | release/v2026.12.20.17 | ^2.0.1 | 2.0.1 |
| Usuários | release/v2026.12.20.16 | ^2.0.1 | 2.0.1 |
| Procedimentos | release/v2026.12.20.13 | ^2.0.1 | 2.0.1 |
| Perfil | release/v2026.12.20.12 | ^2.0.1 | 2.0.1 |
| Financeiro | release/v2026.12.20.44 | ^2.0.1 | 2.0.1 |

Os logs de build, teste e deploy de Dashboard, Usuários, Perfil e Financeiro confirmam @vyracare/design-system@2.0.1; as branches de release foram consultadas diretamente para as seis versões travadas. O Shell usa 2.2.0, mas não 2.2.0-hml.8.1.

npm ci respeita o lockfile. Além disso, a faixa estável ^2.0.1 não seleciona uma versão prerelease como 2.2.0-hml.8.1. Por isso, publicar o Design System no canal HML não atualizou os bundles dos MFEs.

O candidato de produção do Design System, PR #5 (head b7908dd), está seis commits atrás do commit validado em HML, 1f0a419. A comparação GitHub indica que o workflow HML #50610751651 partiu de um histórico seis commits à frente. Portanto, integrar apenas o PR #5 não publicaria o mesmo código validado em HML.

## Próxima sequência segura

1. Preparar um candidato estável a partir do código validado em HML (commit 1f0a419 ou equivalente), revisar a diferença de seis commits contra o PR #5 e confirmar que o pacote estável preserva os componentes e correções testados.
2. Atualizar dependência e lockfile em develop para os cinco MFEs que ainda travam 2.0.1; testar cada aplicação e o shell em Dev.
3. Criar releases HML somente depois dos gates de Dev e confirmar a versão instalada nos seis logs de build, além dos smokes autenticados.
4. Promover para produção somente após HML passar e confirmar a mesma versão estável incorporada nos bundles.
5. Atualizar este checklist com os hashes, runs e versões efetivamente implantadas.

Não atualizar diretamente as branches de produção com o prerelease HML: isso faria a produção depender de uma versão marcada como prerelease. Até concluir a sequência acima, o item de equalização entre Design System e aplicações permanece pendente.