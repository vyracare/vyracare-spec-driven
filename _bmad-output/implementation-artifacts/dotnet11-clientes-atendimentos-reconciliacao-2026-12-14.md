# Reconciliação dos pilotos .NET 11 de clientes e atendimentos — 14/12/2026

As branches experimentais receberam a base develop e seus conflitos foram resolvidos nos arquivos de projeto, preservando JwtBearer e Bcl.Cryptography 11.0.1 no piloto. As branches de desenvolvimento mantêm suas versões para .NET 10.

- [Atendimentos PR #9](https://github.com/vyracare/vyracare-api-appointments/pull/9), commit b3b4fecc9972653bdd91ed9a22ca8cb56d2530ae: [CI aprovado](https://github.com/vyracare/vyracare-api-appointments/actions/runs/49282123531), com auditoria, testes, ensaio de isolamento e notificações com MongoDB descartável e pacote sintético.
- [Clientes PR #43](https://github.com/vyracare/vyracare-api-client/pull/43), commit a6a8b54f9a447a4c199314735cf0ccdceebfe291: [CI aprovado](https://github.com/vyracare/vyracare-api-client/actions/runs/49282123270), com auditoria, testes, isolamento autenticado com MongoDB descartável e pacote sintético.

Não houve publicação de ambiente. Os resultados não comprovam operação em Lambda, integração completa, observabilidade ou rollback. Os pilotos continuam sujeitos à revisão e à validação em dev, homologação e produção, nessa ordem, após a conclusão da estratégia de runtime e infraestrutura.