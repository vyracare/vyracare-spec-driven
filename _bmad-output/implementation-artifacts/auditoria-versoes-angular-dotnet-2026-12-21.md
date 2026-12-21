# Auditoria de versões Angular e .NET — 2026-12-21

Esta auditoria leu os manifests e projetos no branch `main` dos sete repositórios Angular e das seis APIs. A consulta de runtime AWS também foi somente leitura.

## Angular

Em 21/12/2026, as versões declaradas em `main` são:

| Repositórios | Framework | CLI/build/SSR | Native Federation |
|---|---:|---:|---:|
| `vyracare-app-shell` | `@angular/* 22.3.4` | `22.3.2` | `@angular-architects/native-federation 22.3.2` |
| Dashboard, Finance, Proceedings, Profile e User MFEs | `@angular/* 22.3.4` | `22.3.2` | `@angular-architects/native-federation 22.3.2` |
| `vyracare-design-system` | `@angular/* 22.3.4` | `22.3.2` | não aplica |

A versão estável `@angular/core 22.3.4` estava publicada no npm e Angular 22 estava na janela ativa de suporte. Angular 22.4 aparecia apenas como pré-lançamento `next`; não foi adotado. Fontes: [Angular releases](https://angular.dev/reference/releases), [Angular version compatibility](https://angular.dev/reference/versions), [@angular/core no npm](https://www.npmjs.com/package/%40angular/core).

**Conclusão de versão:** os sete manifests estão no patch estável atual do Angular 22 observado nesta data. O intervalo de versão é coerente com a política de suporte oficial. Isso não substitui o build e smoke de cada repositório.

**Pendência arquitetural:** os cinco MFEs mantêm `@angular-builders/custom-webpack` e o builder Webpack como caminho padrão de produção. Os alvos Native Federation e os ponteiros de release já existem, porém o CD compartilhado `cd-angular.yml` ainda rejeita outros builders. O shell Native já está publicado nos três ambientes; as esteiras de MFEs precisam ser separadas/migradas antes de afirmar que a migração Native Federation acabou.

## .NET

Os seis projetos API e seus projetos de teste ainda declaram `net10.0`:

| API | Target do serviço e testes |
|---|---|
| Appointments | `net10.0` |
| Authentication | `net10.0` |
| Client | `net10.0` |
| Finance | `net10.0` |
| Proceedings | `net10.0` |
| Tenancy | `net10.0` |

A consulta somente leitura da AWS mostrou 18 Lambdas VyraCare em runtime `dotnet10`; nenhum piloto .NET 11 implantado.

Em 21/12/2026, a política oficial registrava .NET 11.0.1 como a versão corrente STS ativa e .NET 10.0.16 como LTS ativo. O .NET 11 recebe suporte até 14/11/2028; .NET 10 LTS também está suportado até 14/11/2028. Portanto, `net10.0` segue suportado, mas ainda não é a versão major mais nova. Fontes: [política de suporte .NET](https://dotnet.microsoft.com/en-us/platform/support/policy), [downloads .NET](https://dotnet.microsoft.com/en-us/download/dotnet/latest).

**Decisão registrada:** prosseguir com piloto isolado .NET 11.0.1, conforme o pedido de usar a versão mais recente. Não trocar os seis serviços de runtime simultaneamente. Primeiro aprovar estado Terraform remoto com locking, bucket versionado privado, role OIDC, SSM SecureStrings/KMS dedicados e pacote imutável; executar e observar uma API, provar rollback e, depois, promover em Dev → HML → produção.

## Limites desta auditoria

- As versões foram consultadas em `package.json`, `*.csproj`, runtimes Lambda e páginas oficiais na data indicada. Patch versions mudam; refazer a consulta antes de um próximo release.
- A auditoria não atualizou dependências, runtime, infraestrutura ou flags.
- Builds verdes não foram inferidos para todos os repositórios a partir das versões declaradas.
- O piloto .NET 11 e a migração das esteiras MFE permanecem pendentes até haver deploy e evidência real por ambiente.
