# OIDC e pacotes Native Federation por ambiente

O Dashboard verificou um JWT OIDC real em cada environment do GitHub, com identificação do repositório, branch autorizada, nome do environment, audiência, assinatura e commit exato do workflow reutilizável. Os JWTs foram usados apenas em memória. [Verificador](https://github.com/vyracare/vyracare-infra-pipes-angular/pull/24), [workflow do Dashboard](https://github.com/vyracare/vyracare-app-dashboard-mfe/pull/66).

| Environment | Restrição observada | Execução |
| --- | --- | --- |
| dev | develop | [50132039287](https://github.com/vyracare/vyracare-app-dashboard-mfe/actions/runs/50132039287) |
| hml | release/*, teste no release/v2026.12.17.16 | [50132587683](https://github.com/vyracare/vyracare-app-dashboard-mfe/actions/runs/50132587683) |
| production | main | [50133463008](https://github.com/vyracare/vyracare-app-dashboard-mfe/actions/runs/50133463008) |

As permissões e regras de revisão do GitHub permanecem em avaliação. Os testes verificaram os claims e a assinatura. A validação das roles de entrega e de suas permissões combinadas em homologação e produção continua pendente. Os nomes `ref` e `job_workflow_ref` podem ser usados nas condições IAM de confiança para tokens do GitHub. [Referência da AWS](https://docs.aws.amazon.com/IAM/latest/UserGuide/reference_policies_iam-condition-keys.html).

A [compilação de todas as revisões de dev](https://github.com/vyracare/vyracare-app-shell/actions/runs/50129855648) passou pelos smokes Native e Webpack. Os 317 hashes individuais do [artefato 17150059340](https://github.com/vyracare/vyracare-app-shell/actions/runs/50129855648/artifacts/17150059340) conferiram localmente. O módulo financeiro veio da revisão `f4e40cf06125332181aa2e6608e4cd2e93a89177`. O ensaio autenticado repetiu as cinco rotas e os GETs reais de dev com os artefatos novos. O Dashboard continuou usando o CloudFront isolado e os outros quatro pacotes foram carregados pelo perfil de teste. A entrega coordenada e o rollback pelo CloudFront seguem em aberto.

