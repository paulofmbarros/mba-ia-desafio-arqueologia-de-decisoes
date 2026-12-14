# ADR-007: Migração da produção da VPS para a AWS

- Status: Accepted
- Data: 2021-06-07

## Contexto
Em 2019, a produção rodava em uma única VPS com nginx, PHP-FPM, PostgreSQL e cron no mesmo servidor, com deploy por `scripts/deploy.sh` (`docs/ARQUITETURA.md`, seção "Infraestrutura"; ata `contexto/atas/2019-04-02-kickoff-tecnico.md`, seção 2). Em 2021-06-07, Rafael Lima registrou no Slack, ao apresentar o Thiago Fonseca (infra): "a migração da VPS pra AWS terminou na sexta. RDS, ElastiCache, aplicação e worker rodando lá. a VPS desliga dia 30" (`contexto/slack/arquitetura.md`).

Needs Input: o motivo da migração. Nenhuma ata, e-mail ou conversa anterior ao aviso foi preservada; o aviso diz apenas o que foi feito.

## Opções consideradas
Needs Input: as alternativas avaliadas (outros provedores, permanecer na VPS, outros serviços gerenciados) e os critérios, incluindo custo. As fontes não as registram. O único indício de comparação é indireto: em 2020-02-12 Rafael havia dito que, se um dia fossem para a AWS, revisariam a escolha da fila (ADR-003).

## Decisão
Mover a produção para a AWS, com banco Postgres gerenciado (RDS), Redis gerenciado (ElastiCache), a aplicação e o worker rodando lá (Slack 2021-06-07). Na prática, isso aparece no repositório como:
- aplicação preparada para rodar atrás de um balanceador (`69b2887`, 2021-05-11);
- remoção do script de deploy e dos arquivos de cron/supervisor da VPS (`cad4e26`, 2021-06-08);
- scheduler em contêiner próprio (`d93c79b`, 2021-06-15) e rota de health check (`3f8c39d`, 2021-06-22).

A segunda instância da aplicação atrás do balanceador entrou em 2021-08-09 (Slack 2021-08-10). Em 2022, o postmortem descreve duas instâncias atrás de balanceador, um contêiner de worker, ElastiCache para fila e sessões, RDS e Sentry (`docs/postmortems/2022-04-12-deploy-travado.md`).

Needs Input: a data em que a decisão foi tomada. O Slack diz que a migração terminou na sexta anterior ao aviso; o primeiro registro técnico é o commit `69b2887`. A data desta ADR é a do aviso.

## Consequências
### Positivas
- Passou a ser possível rodar mais de uma instância da aplicação atrás de um balanceador (Slack 2021-08-10; postmortem de 2022).

### Negativas
- Com duas instâncias, anexos em disco local e sessões em arquivo deixaram de funcionar, o que levou às ADR-008 e ADR-009 (Slack 2021-08-10).
- O limite de conexões do RDS passou a ser uma preocupação (ata `contexto/atas/2022-05-20-reuniao-tenancy.md`, opção "um banco por clínica").

## Evidências
- Commits: `69b2887` (2021-05-11) configuração para rodar atrás do load balancer; `cad4e26` (2021-06-08) remove script de deploy da vps; `d93c79b` (2021-06-15) scheduler em contêiner próprio; `3f8c39d` (2021-06-22) rota de health check
- Arquivos: `app/Http/Middleware/TrustProxies.php`, `docker-compose.yml`, `docs/ARQUITETURA.md`
- Rastros: `contexto/slack/arquitetura.md` (2021-06-07 e 2021-08-10); `docs/postmortems/2022-04-12-deploy-travado.md` (seção "Contexto da infraestrutura")
- Data da decisão: 2021-06-07 = mensagem de Rafael no Slack anunciando a migração concluída (`contexto/slack/arquitetura.md`); o commit `cad4e26` (2021-06-08) removeu o deploy da VPS
