# Recheck de runtime .NET e revisão GitHub — 2026-12-21

## Runtime .NET observado

Uma consulta de somente leitura ao inventário AWS Lambda em `us-east-1` listou 18 funções correspondentes às seis APIs de Dev, HML e produção. Todas reportaram runtime gerenciado `dotnet10`; nenhuma reportou runtime .NET 11. Isso confirma o runtime implantado, mas não substitui a inspeção do SDK e das dependências em cada pacote. Nenhuma função, alias ou configuração foi alterada.

## Revisão independente

O PR [templates-angular #26](https://github.com/vyracare/templates-angular/pull/26) continua aberto e mostra `REVIEW_REQUIRED`. A consulta de colaboradores com permissão de escrita/admin retornou somente `lenin123`, que também é o autor do PR. A conta não pode aprovar o próprio PR. A API de rulesets da organização continua respondendo HTTP 403 com exigência do plano GitHub Team; nenhuma regra foi modificada.

Para destravar a revisão, um administrador deve adicionar um segundo colaborador confiável com permissão de escrita ao repositório e solicitar que essa pessoa revise o PR #26. Para restaurar a exigência de uma aprovação após o fechamento, primeiro é necessário recuperar a lista exata dos oito alvos temporários e confirmar quais proteções o plano permite configurar.

## Fontes

- [Ciclo de suporte .NET da Microsoft](https://learn.microsoft.com/en-us/dotnet/core/releases-and-support): .NET 11 é STS e .NET 10 é LTS; ambos recebem suporte até novembro de 2028.
- [Runtimes gerenciados do AWS Lambda](https://docs.aws.amazon.com/lambda/latest/dg/lambda-runtimes.html): a tabela consultada lista `dotnet10`; o piloto .NET 11 ainda exige runtime próprio ou imagem de contêiner e não está implantado.
