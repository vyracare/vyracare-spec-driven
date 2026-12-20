# Inventário de runtime .NET no Lambda — 20/12/2026

## Escopo

Consulta somente de leitura à conta AWS em `us-east-1`, executada em 20/12/2026. A verificação cobriu as seis APIs VyraCare (Authentication, Tenancy, Client, Appointments, Proceedings e Finance) nos ambientes dev, homologação e produção. Nenhuma função ou versão foi alterada.

## Estado observado

- As 18 funções que atendem às seis APIs nos três ambientes usam runtime gerenciado `dotnet10` e pacote `Zip`.
- Não foi encontrado runtime .NET 11 implantado nesse conjunto.
- O runtime gerenciado .NET 10 é a versão .NET listada pela AWS para Lambda no momento da consulta. Migrar uma API para .NET 11 exige manter e validar um runtime próprio (`provided.al2023`/bootstrap) ou uma imagem de contêiner; compilar um ZIP autocontido e iniciar no emulador não substitui essa validação em Lambda.
- A política da Microsoft lista .NET 11.0.1 (SDK 11.0.101) como STS ativo e .NET 10.0.16 como LTS ativo, ambos com patch publicado em 08/12/2026. “Versão mais recente do framework” e “runtime gerenciado disponível no Lambda” são critérios diferentes.

## PR experimental #25

O [PR #25](https://github.com/vyracare/vyracare-infra-pipes-dot-net/pull/25) foi integrado à branch piloto em 14/12/2026. Os dois checks observados passaram:

- [Push CI #49350635038](https://github.com/vyracare/vyracare-infra-pipes-dot-net/actions/runs/49350635038) — sucesso.
- [CI do pull request #49350653601](https://github.com/vyracare/vyracare-infra-pipes-dot-net/actions/runs/49350653601) — sucesso.

Esses checks validaram o workflow e a inspeção estrutural dos pacotes ELF. Não instalaram nem executaram o pacote na AWS Lambda. Portanto, a validação em Lambda do PR #25 continua pendente.

## SDK local

Na estação de trabalho, `dotnet --list-sdks` encontrou somente SDKs `8.0.421` e `10.0.301`. Os seis `global.json` das APIs pedem `10.0.404` com `rollForward: latestPatch`. Por isso, `dotnet --version` executado em cada repositório falhou com “A compatible .NET SDK was not found”. O SDK 11.0.101 também não está instalado localmente.

O SDK 10.0.404 precisa ser disponibilizado no ambiente de desenvolvimento para reabrir validações locais das seis APIs. A tentativa anterior de instalar o SDK .NET 11 localmente foi bloqueada pela revisão automática da ferramenta; não foi tentada uma rota alternativa. CI hospedado que instala SDKs explicitamente continua sendo uma fonte distinta de evidência.

## Próximas condições para fechar o piloto .NET 11

1. Disponibilizar um ambiente reproduzível com os SDKs suportados necessários, sem alterar os `global.json` para uma versão mais antiga.
2. Criar/usar Lambda isolado para uma API piloto com runtime próprio, dados sintéticos e permissões mínimas; validar inicialização, endpoints, integrações e isolamento.
3. Confirmar logs, alarmes, artefato e procedimento de rollback que restaure a versão anterior e os dados.
4. Só então repetir o piloto nas demais APIs e considerar promoção sequencial dev → homologação → produção.

## Referências oficiais

- [Política de suporte do .NET](https://dotnet.microsoft.com/en-us/platform/support/policy), consultada em 20/12/2026.
- [Downloads do .NET 11](https://dotnet.microsoft.com/en-us/download/dotnet/11.0), SDK 11.0.101 / runtime 11.0.1.
- [Runtimes do AWS Lambda](https://docs.aws.amazon.com/lambda/latest/dg/lambda-runtimes.html), tabela de runtimes gerenciados.

## Rechecagem do SDK local em 20/12/2026

Depois do inventário inicial, o SDK oficial .NET 10.0.405 foi instalado em diretório temporário. O checksum SHA-512 foi conferido contra os metadados oficiais da Microsoft. As seis APIs compilaram e os testes locais passaram com essa versão. Não foi necessário reduzir os global.json; os seis PRs de servicing foram publicados em Dev, HML e produção.

A tentativa de instalar o SDK .NET 11.0.101 foi bloqueada pela revisão automática do ambiente. Portanto, a pendência local agora se limita à validação do piloto .NET 11/runtime próprio. Não confundir esse bloqueio com a disponibilidade do SDK .NET 10 usado no build reproduzível desta atualização.