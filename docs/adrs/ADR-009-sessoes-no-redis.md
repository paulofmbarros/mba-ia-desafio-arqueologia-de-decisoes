# ADR-009: Sessões no Redis

- Status: Accepted
- Data: 2021-08-10
- Depends on: [ADR-007](ADR-007-migracao-da-vps-para-a-aws.md)

## Contexto
No mesmo dia da falha dos anexos (ADR-008), usuários reclamaram de serem "deslogados do nada" depois que a segunda instância entrou atrás do balanceador. A sessão estava em arquivo (diretório storage/framework/sessions), então trocar de instância perdia a sessão (Slack `contexto/slack/arquitetura.md`, 2021-08-10). O desenho de 2019 previa exatamente isso: "A sessão é a padrão do Laravel, em arquivo" (`docs/ARQUITETURA.md`, seção "Autenticação").

## Opções consideradas
1. **Sessão em arquivo**, a configuração existente. Não funciona com mais de uma instância.
2. **Sessão no Redis**, aproveitando o Redis que já existia no ElastiCache. Escolhida: "sessão é só `SESSION_DRIVER=redis`, usa a conexão que já existe" (Rafael, Slack 2021-08-10).

Needs Input: outras alternativas (sessão em banco, afinidade de sessão no balanceador) não aparecem nas fontes.

## Decisão
Passar o driver de sessão para o Redis, reaproveitando a conexão existente. O commit `4e96d46` (2021-08-17) altera `config/session.php`, `config/cache.php` e `.env.example`; ou seja, o driver de cache também passou a ser Redis nesse mesmo commit.

Needs Input: se a troca do cache para Redis foi decidida junto ou apenas acompanhou a sessão; a conversa do Slack só fala da sessão.

## Consequências
### Positivas
- As sessões sobrevivem à troca de instância: em 2021-08-18, as duas instâncias voltaram ao balanceador (Slack 2021-08-18).

### Negativas
- O Redis passa a guardar também a sessão, além da fila (ADR-003); o `.env.example` atual usa Redis para `SESSION_DRIVER`, `CACHE_DRIVER` e `QUEUE_CONNECTION`.

## Evidências
- Commits: `4e96d46` (2021-08-17) sessões no redis
- Arquivos: `config/session.php`, `config/cache.php`, `docs/ARQUITETURA.md`
- Rastros: `contexto/slack/arquitetura.md` (2021-08-10 e 2021-08-18)
- Data da decisão: 2021-08-10 = mensagem de Rafael "no mesmo movimento a sessão vai pro Redis" no Slack (`contexto/slack/arquitetura.md`); implementada em `4e96d46` (2021-08-17)
