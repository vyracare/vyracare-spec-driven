---
title: Previa e layout da foto de perfil
created: 2026-12-03
status: done
---

## Objetivo

Melhorar a selecao de foto em desktop e mobile e mostrar imediatamente a previa local antes de salvar. O seletor reutilizavel pertence ao Design System; o shell utiliza o componente e apresenta a foto atual ou iniciais quando nao ha selecao.

## Aceite

- [x] Mostrar a foto escolhida antes do envio e a imagem salva quando nao houver selecao.
- [x] Aceitar JPEG/PNG ate 512 KiB, comunicar erros e permitir selecionar novamente o mesmo arquivo.
- [x] Liberar URL temporaria ao substituir, invalidar ou destruir a previa; nao transmitir imagem antes de salvar.
- [x] Manter controle de arquivo acessivel pelo teclado e layout responsivo.
- [x] Validar componente e pagina, publicar Design System e promover shell em dev, hml e prod nessa ordem.

A foto continua sendo validada no servidor. Os testes devem distinguir previa local de persistencia e nao substituir validacao do fluxo autenticado.

## Evidencias

Design System 2.2.0 publicado apos CI; oito testes direcionados verificam selecao, troca, erro e liberacao da URL temporaria. O shell passou no build e testes de CI. Em dev e hml, teste automatizado em navegador com viewport mobile confirmou previa antes do envio, salvamento e persistencia apos novo login; uma captura de homologacao foi inspecionada. Producao publicada com sucesso; a pagina de login respondeu HTTP 200. Nao foi realizado teste autenticado em producao. Runs do shell: dev 47090280163, hml 47090631294 e prod 47091260674.
