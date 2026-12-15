# Evidência do piloto de recuperação da API Client em .NET 11

**Data:** 15/12/2026  
**Tipo:** experimento automatizado, sem implantação  
**Repositório de origem:** `vyracare-api-client`  
**PR de teste:** [#53](https://github.com/vyracare/vyracare-api-client/pull/53)  
**Workflow:** [execução 49613387848](https://github.com/vyracare/vyracare-api-client/actions/runs/49613387848)

## Objetivo

Verificar uma recuperação limitada entre as versões .NET 10 e .NET 11 da API Client. O cenário grava pacientes sintéticos usando cada runtime, encerra o emulador .NET 11 e confirma que o runtime .NET 10 ainda lê os dois registros e continua isolando os dados por tenant.

## Ambiente e escopo

- Base .NET 10: `vyracare-api-client` no commit `c4c5262acdb94d8f6b3d0ac22a36a38cde6c9a35` (`develop` fixado no workflow).
- Candidata .NET 11: commit `a07e3b18e18b8861e3f6fc612e1dcb5d32f2caa0`, publicado na branch `experiment/dotnet11-client-recovery`.
- SDKs: .NET SDK 10.0.404 e 11.0.101.
- Runtimes publicados: .NET 10.0.16 e .NET 11.0.1; o workflow verifica os dois frameworks no `runtimeconfig` antes do teste.
- Persistência: MongoDB em imagem Docker fixada por digest, dentro de rede Docker interna efêmera.
- Emulação: Runtime Interface Emulator e bibliotecas ICU do ambiente sintético da infraestrutura, ambos sem conexão com AWS.
- Dados e credenciais: nomes, pacientes, tenants e chave JWT sintéticos; sem dados reais ou segredos de ambiente.

## Proteções contra acesso a AWS

O `appsettings.json` versionado no commit base inclui nomes de parâmetros de produção do SSM. O workflow substitui esse arquivo no diretório publicado da base .NET 10 antes de iniciar o processo, removendo a seção `Parameters` e definindo somente valores sintéticos. A publicação .NET 11 usa o script de staging sintético já versionado na infraestrutura. Os containers recebem `AWS_EC2_METADATA_DISABLED=true`, não recebem credenciais AWS e são conectados apenas a uma rede Docker interna. Portanto, este teste não consulta SSM, não acessa Mongo de ambiente, não chama APIs AWS e não cria ou altera recursos AWS.

## Cenário executado

1. Criar um paciente sintético com o .NET 10 e salvar o identificador retornado.
2. Ler esse paciente pela API executada em .NET 11.
3. Criar outro paciente com .NET 11.
4. Encerrar o emulador candidato .NET 11.
5. Ler ambos os registros pelo emulador .NET 10.
6. Tentar ler cada registro com outro tenant e exigir `404`.

## Resultado

O workflow `recovery` concluiu com **sucesso** em 1m52s. Os logs registraram que os dois emuladores escreveram pacientes sintéticos, a candidata leu o registro da base, e a base .NET 10 leu os dois registros após o encerramento da candidata. As verificações de isolamento também passaram: o segundo tenant recebeu `404` para ambos os IDs.

Validações locais adicionais: `node --check` no script e `git diff --check` concluíram sem erro.

### Integração experimental e verificação pós-merge

O PR #53 foi integrado à branch experimental em `9e8551283936f25c019349c9619adb707f84b4eb`. O workflow pós-merge [49614231026](https://github.com/vyracare/vyracare-api-client/actions/runs/49614231026) também concluiu com **sucesso** (1m28s), repetindo as etapas de publicação e o cenário sintético de compatibilidade e recuperação.

## Limites e próximos passos

Este resultado demonstra apenas interoperabilidade de leitura e recuperação de dados sintéticos entre os binários publicados e o bootstrap .NET 10 customizado sob o Runtime Interface Emulator. Ele **não** demonstra compatibilidade com o runtime Lambda gerenciado pela AWS, política IAM, integração de API Gateway, comportamento de cold start, rollback do serviço AWS ou recuperação de dados de produção. Não foi realizado deploy nem alterado nenhum ambiente.

O piloto está integrado somente à branch experimental e não promove a API para homologação ou produção. A validação em Lambda gerenciado continua pendente e requer um procedimento de implantação separado, aprovado e controlado.
