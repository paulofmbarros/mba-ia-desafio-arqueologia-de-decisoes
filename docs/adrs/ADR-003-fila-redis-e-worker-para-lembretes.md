# ADR-003: Envio de lembretes por fila Redis com worker dedicado

- Status: Accepted
- Data: 2020-02-12

## Contexto
Até então, o comando `lembretes:enviar` rodava no cron a cada 10 minutos e enviava os e-mails de forma síncrona, uma conexão SMTP por e-mail (`docs/ARQUITETURA.md`, seção "Lembretes"; Slack 2019-06-03: "por enquanto síncrono mesmo, são 3 clínicas"). Em 2020-02-11, uma clínica reclamou de lembretes duplicados: a execução de 18h levou 14 minutos e a próxima começou antes de a anterior terminar, e as duas pegaram os mesmos agendamentos. O SMTP da VPS ficava lento à tarde (Slack `contexto/slack/arquitetura.md`, 2020-02-11).

## Opções consideradas
1. **Fila com driver `database`.** Descartada por Rafael: o worker faria polling e lock na tabela `jobs` o tempo todo, o que pesaria no Postgres, "que já fica apertado na VPS de tarde", e havia dúvida de em qual schema a tabela ficaria.
2. **Fila SQS.** Descartada: "a gente nem tá na aws"; Rafael não abriria conta na AWS só para ter fila, e disse que reveria se um dia migrassem.
3. **Fila Redis com worker em contêiner separado.** Escolhida.
4. **Apenas `withoutOverlapping` no schedule**, proposto por Rafael como paliativo. Juliana observou que isso resolve a duplicação mas não o tempo, e os lembretes atrasariam. Ficou como complemento, não como solução.

## Decisão
Tirar o envio de dentro do comando. O comando passa a se chamar `lembretes:enfileirar`, apenas seleciona o que deve sair e despacha **um job por lembrete** (`EnviarLembreteAgendamento`) na fila `notificacoes`, separada da `default`. Um contêiner `worker` com Redis processa a fila, com um lock em cache por agendamento para não despachar o mesmo lembrete duas vezes (Slack 2020-02-12).

## Consequências
### Positivas
- O `lembretes:enfileirar` passou a rodar em cerca de 3 segundos (Slack 2020-02-17) e não houve reclamação de duplicados desde então (Slack 2020-02-18).
- Os jobs ficam no Redis e podem ser reprocessados após falhas (postmortem de 2022-04-12, "O que funcionou").

### Negativas
- Passou a existir mais um serviço para operar (Redis e o worker), com supervisor para reiniciar o worker (Slack 2020-02-17).
- Em 2024-03-11, uma instabilidade do provedor de SMS deixou jobs presos e alguns repetidos, porque os timeouts do job e do worker estavam incompatíveis; isso foi ajustado em `83763e2` (Slack 2024-03-12).

## Evidências
- Commits: `e4cf1d5` (2020-02-12) redis e worker no docker-compose; `2fb26b9` (2020-02-13) job de envio do lembrete; `d79772d` (2020-02-17) lembretes:enviar vira lembretes:enfileirar; `6252025` (2020-02-19) tabela de failed jobs; `8142e75` (2020-02-27) evita lembrete duplicado na fila
- Arquivos: `app/Jobs/EnviarLembreteAgendamento.php`, `app/Console/Commands/EnfileirarLembretes.php`, `docker-compose.yml`, `docs/ARQUITETURA.md`
- Rastros: `contexto/slack/arquitetura.md` (threads de 2020-02-11, 2020-02-12 e 2020-02-17); `docs/postmortems/2022-04-12-deploy-travado.md`
- Data da decisão: 2020-02-12 = mensagem "fechado: redis + worker dedicado" no Slack (`contexto/slack/arquitetura.md`), mesmo dia do commit `e4cf1d5`
