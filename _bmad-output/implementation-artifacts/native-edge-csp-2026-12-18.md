# Política de segurança do shell no CloudFront

O shell Native do VyraCare aplica uma Content Security Policy (CSP) com origens específicas para os cinco remotos Native Federation, as cinco entradas Webpack de recuperação, as seis APIs e as fontes de cada ambiente. O `script-src` autoriza os scripts inline pelos hashes SHA-256 do bootstrap e das folhas de estilo. A política restringe também enquadramento, objetos, destinos de formulários e URL base.

A conta AWS atingiu a cota de políticas de cabeçalho do CloudFront. A implementação usa uma CloudFront Function de roteamento compartilhada e uma função de resposta por ambiente. A primeira encaminha os caminhos de navegação sem extensão ao índice e preserva os caminhos de recursos, métodos e parâmetros. A segunda aplica CSP, `X-Content-Type-Options` e `Referrer-Policy` ao HTML nas rotas usuais e nos releases imutáveis. Um JavaScript ausente retorna o erro da origem. [Implementação](https://github.com/vyracare/vyracare-infra-pipes-angular/pull/33), [restrições das funções de borda](https://docs.aws.amazon.com/AmazonCloudFront/latest/DeveloperGuide/edge-function-restrictions-all.html).

## Evidências

| Ambiente | Chromium autenticado sob CSP real | Esteira de release |
| --- | --- | --- |
| Dev | Cinco rotas Native e as mesmas cinco no índice Webpack de reversão | [Reversão](https://github.com/vyracare/vyracare-infra-pipes-angular/actions/runs/50295945127) e [reativação Native](https://github.com/vyracare/vyracare-infra-pipes-angular/actions/runs/50296149199) |
| Homologação | Cinco rotas Native | [Republicação com o mesmo índice](https://github.com/vyracare/vyracare-infra-pipes-angular/actions/runs/50343979795) |
| Produção | Cinco rotas Native | [Republicação com o mesmo índice](https://github.com/vyracare/vyracare-infra-pipes-angular/actions/runs/50344797679) |

Dashboard, Pacientes, Funcionários, Procedimentos e Financeiro carregaram os remotos esperados, receberam HTTP 200 das APIs autenticadas e passaram sem violações CSP observadas. Os 39 objetos imutáveis do shell de cada ambiente corresponderam aos hashes do build. A raiz, o login, os links diretos verificados e o índice imutável responderam HTTP 200 com a política esperada. Um JavaScript inexistente respondeu HTTP 403 sem devolver o shell.

O Terraform aplicou somente a troca do SHA do workflow reutilizável nas relações de confiança das três roles. Depois da promoção sequencial, o plano completo retornou zero diferenças. Os 11 testes da infraestrutura passaram. [CI do PR](https://github.com/vyracare/vyracare-infra-pipes-angular/actions/runs/50295316183).

## Publicação e reversão

A esteira do shell compara o índice candidato à CSP pública antes de trocar o índice. A comparação valida os hashes dos scripts inline e rejeita atributos de evento inline. Se um release exigir outro script inline ou outro domínio, publique e valide a política correspondente antes de promover o índice.

O [operador de borda](https://github.com/vyracare/vyracare-infra-pipes-angular/blob/main/scripts/native-shell-csp-apply.cjs) salva a configuração anterior da distribuição e atualiza as associações com o ETag vigente. A operação `detach` restaura o tratamento anterior de 403 e 404 e remove as associações de borda do shell. Para reverter um release com a CSP ativa, use a operação `rollback` da esteira. A troca do índice preserva a política em vigor. [Procedimento do shell](native-esteira-shell-e-retencao-2026-12-18.md#publicação-e-reversão).

Os testes mediram a CSP do portal servido pelo CloudFront. A compatibilidade de bundles OTA e APKs distribuídos é verificada separadamente no [checklist](checklist-fechamento-migracao.md).

A verificação HTTP adicional cobriu os 15 ponteiros e manifestos Native e dois JavaScripts de cada remoto com a origem web do respectivo ambiente. Todos responderam HTTP 200 com MIME e CORS compatíveis. Os 15 manifestos declaram Angular core 22.3.0 como singleton com versão estrita. Na primeira consulta, os JavaScripts e manifestos versionados anunciavam `Cache-Control: no-cache`, assim como os ponteiros. O cache dos arquivos imutáveis foi aplicado depois nas 15 distribuições e a revisão anterior do Dashboard continuou acessível. [Cache e retenção](native-cache-retencao-iam-2026-12-18.md).
