# ADR-005: API REST versionada na URL (/api/v1) dentro do monólito

- Status: Accepted
- Data: 2021-02-17
- Depends on: [ADR-001](ADR-001-monolito-laravel-com-blade.md)

## Contexto
Em 2021-02-17, Rafael Lima e Beatriz Nogueira fecharam o escopo do app do paciente: ver horários livres, marcar, ver os agendamentos e cancelar. Até ali "tudo é Blade" (Slack `contexto/slack/arquitetura.md`, 2021-02-17), então era preciso criar uma API. O ponto central levantado por Beatriz: app de loja não se força a atualizar, "tem paciente que vai ficar meses com a versão velha instalada", então o contrato não pode quebrar.

## Opções consideradas
1. **REST com a versão na URL (`/api/v1/...`), no mesmo monólito, em `routes/api.php`.** Escolhida. Se mudar muito, vira `/api/v2` e a v1 continua viva até o pessoal atualizar.
2. **Versão no header**, sugerida por Marcos Teixeira como "mais correto". Descartada: Beatriz achou que na URL é mais fácil de ver no log e de rotear, e no app é só a base url; Rafael decidiu "vai de URL. simples".
3. **API GraphQL.** Aparece só como plano em `docs/ARQUITETURA.md` ("Próximos passos": "App do paciente em React Native, consumindo uma API GraphQL"). Não foi discutida em nenhuma fonte de 2021.

Needs Input: por que o GraphQL planejado em 2019 foi abandonado. As fontes não registram essa mudança.

## Decisão
Expor a API do app do paciente como REST, com a versão no caminho (`/api/v1`), hospedada no monólito Laravel existente. As rotas ficam em `routes/api.php`; a v1 entrou em produção em 2021-03-24 (Slack). Os endpoints foram entregues entre março e abril de 2021 (`c1f87bc` horários livres, `5d1b376` agendamentos, `b267361` cancelamento).

## Consequências
### Positivas
- O contrato da v1 se manteve: em 2023-08-01, Beatriz registrou que o app 3.0 "continua usando /api/v1, não precisou de v2" (Slack 2023-08-01).

### Negativas
- A v1 precisa continuar viva enquanto houver app antigo instalado (Slack 2021-02-17).
- Como a API mora no monólito, ela sofre dos mesmos problemas do painel: no incidente de 2022-04-12, `GET /api/v1/agendamentos` retornou erro 500 nas clínicas não migradas (`docs/postmortems/2022-04-12-deploy-travado.md`).

## Divergências entre fontes
`docs/ARQUITETURA.md` (jul/2019) previa uma API GraphQL; o Slack de 2021-02-17 e o código (`routes/api.php`) mostram REST. **Fonte adotada:** Slack de 2021 e o código, porque são posteriores, registram uma decisão tomada por quem implementou e coincidem com as rotas do repositório; o GraphQL era um plano sem discussão.

## Evidências
- Commits: `4381c6b` (2021-03-02) instala sanctum; `c1f87bc` (2021-03-09) horários livres do profissional; `5d1b376` (2021-03-11) agendamentos do paciente; `b267361` (2021-03-17) cancelamento pelo app; `4f09b9c` (2021-03-23) testes dos endpoints da v1
- Arquivos: `routes/api.php`, `app/Http/Controllers/Api/V1/AgendamentoController.php`, `docs/ARQUITETURA.md`
- Rastros: `contexto/slack/arquitetura.md` (2021-02-17, 2021-03-24 e 2023-08-01); `docs/postmortems/2022-04-12-deploy-travado.md`
- Data da decisão: 2021-02-17 = mensagem "vai de URL. simples" e "fechado: REST, /api/v1, Sanctum" no Slack (`contexto/slack/arquitetura.md`)
