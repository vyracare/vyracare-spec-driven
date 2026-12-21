# Reconciliação dos PRs de promoção de front-end — 21/12/2026

## Shell

Os PRs [#178](https://github.com/vyracare/vyracare-app-shell/pull/178), [#180](https://github.com/vyracare/vyracare-app-shell/pull/180), [#182](https://github.com/vyracare/vyracare-app-shell/pull/182), [#184](https://github.com/vyracare/vyracare-app-shell/pull/184) e [#190](https://github.com/vyracare/vyracare-app-shell/pull/190) tinham os mesmos SHAs de head (`028f14381f8d8748ff360a65d7e9378c9179009c`) e base (`60fb80f65d4c3c78d96d213d3914f08a679c57f6`), 18 commits e 23 arquivos. Os quatro PRs antigos foram fechados como duplicados; o #190 é o único candidato mantido.

O workflow do #190 passou, incluindo `publish-dev` no run [50708596146](https://github.com/vyracare/vyracare-app-shell/actions/runs/50708596146). Isso comprova o deploy Dev pelo pipeline, mas não o smoke autenticado: o smoke Android subsequente recebeu HTTP 401 nas APIs. O #190 segue aberto e não foi mesclado. A configuração atual de `pr-to-main.yml` publica HML quando um branch `release/**` recebe push; portanto não houve promoção a HML por fechar os duplicados.

## Outros MFEs

Permanecem abertos os PRs de promoção para branches versionados: [Proceedings #52](https://github.com/vyracare/vyracare-app-proceedings-mfe/pull/52), [Profile #57](https://github.com/vyracare/vyracare-app-profile-mfe/pull/57), [User #64](https://github.com/vyracare/vyracare-app-user-mfe/pull/64) e [Dashboard #73](https://github.com/vyracare/vyracare-app-dashboard-mfe/pull/73). Nenhum foi mesclado nesta rodada. Os smokes autenticados Dev devem ser válidos antes da promoção sequencial a HML e produção.

Nenhum ambiente foi alterado nesta reconciliação, além do deploy Dev já efetuado pelo workflow mencionado. Nenhuma promoção para HML ou produção foi iniciada.