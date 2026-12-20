# Reexecução da prova de persistência atômica financeira — 20/12/2026

## Execução

- Workflow [Atomic invoice persistence pilot (no deployment)](https://github.com/vyracare/vyracare-api-finance/actions/runs/50571661334), acionado manualmente na branch `main`.
- Conclusão: `success`, em 20/12/2026, 02:42 UTC. O job executou com o SDK .NET 10.0.404 configurado pelo workflow.
- MongoDB replica set e instância standalone descartáveis, sem conexão com a AWS ou com dados de tenants reais; foram removidos ao final.

## Etapas aprovadas

- Testes da API e do repositório atômico com MongoDB sintético.
- Smoke HTTP do endpoint atômico e gate de versão do cliente.
- Rejeição de transações não suportadas sem gravação parcial.
- Retry de commit ambíguo com servidor isolado de failpoint.
- Recuperação quando a resposta é perdida depois do commit confirmado.

O workflow não publicou código, não acessou Dev/HML/produção e não integrou o frontend Angular. A evidência completa a prova isolada da API; a validação conjunta do cliente publicado com API autenticada e a matriz de permissões/tenant permanecem abertas.
