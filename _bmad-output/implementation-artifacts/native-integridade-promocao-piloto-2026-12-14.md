# Integridade da promoção Native Federation — 14/12/2026

O piloto de entrega versionada comparava os objetos CDN com arquivos locais relidos após o planejamento. Uma alteração concorrente dos arquivos locais e dos objetos publicados poderia passar por essa comparação e divergir da proveniência validada.

O [PR experimental #16](https://github.com/vyracare/vyracare-infra-pipes-angular/pull/16), commit `9659036`, fixa a verificação no hash da proveniência e compara os objetos CDN aos hashes nela registrados. Um teste reproduziu o problema antes da correção; os 41 testes do piloto passaram após a alteração. O PR foi integrado à branch experimental, no commit `4da41c6`; a validação real na AWS segue pendente e não houve promoção de ambiente com essa correção.

A integração completa, controles de entrega, permissões efetivas, testes autenticados e rollback permanecem sujeitos ao checklist de fechamento.
