# ADR-004: Lembretes por SMS (Twilio) atrás da interface CanalLembrete

- Status: Accepted
- Data: 2020-03-10
- Depends on: [ADR-003](ADR-003-fila-redis-e-worker-para-lembretes.md)
- Amended by: [ADR-012](ADR-012-whatsapp-principal-com-fallback-sms.md)

## Contexto
Em 2020-03-10, a Helena Duarte relatou que, em conversas com seis clínicas, todas diziam que "paciente não lê e-mail"; a Odonto Vila Mariana mediu faltas de 22% em fevereiro. As clínicas pediam SMS e, muitas, WhatsApp (Slack `contexto/slack/arquitetura.md`, 2020-03-10). Até então o único canal era o e-mail (ata `contexto/atas/2019-04-02-kickoff-tecnico.md`; `docs/ARQUITETURA.md`).

## Opções consideradas
1. **Continuar só com e-mail e melhorar texto e horário** (por exemplo, enviar 24h e 2h antes), proposta do Marcos Teixeira. Descartada por Helena e Rafael: o paciente não abre o e-mail, "não é questão de horário".
2. **WhatsApp.** Adiado: Juliana apontou que o WhatsApp oficial era "bem burocrático" e que SMS "dá pra fazer rápido". Helena pediu que ficasse preparado para um dia ter WhatsApp.
3. **SMS por provedor externo (Twilio), com o job falando com uma interface de canal.** Escolhida.

Needs Input: por que o Twilio e não outro provedor de SMS. A única justificativa nas fontes é Rafael ter "olhado o Twilio", com "API simples e número brasileiro"; não há comparação com outros provedores.

## Decisão
Enviar lembretes por SMS via Twilio, sem inventar provedor próprio. O job deixa de chamar o provedor diretamente: cria-se a interface `CanalLembrete` com `enviar($paciente, $mensagem)`, o e-mail passa a ser uma de suas implementações (`850b301`) e o SMS é outra (`8aad430`). O canal usado é um só para todas as clínicas, escolhido no `.env` (Slack 2020-03-10; `ecca671`).

## Consequências
### Positivas
- Novos canais viram "só mais uma implementação": quando o WhatsApp entrou em 2023, "quase não mexemos no job" e a interface "se pagou" (Slack `contexto/slack/geral.md`, 2023-09-12).

### Negativas
- Custo por mensagem e dependência de um provedor externo. Marcos descreveu o custo como "uns centavos" por SMS (Slack 2020-03-11); Rafael o chamou de "caro por mensagem" em 2023-09-12.
- A clínica não escolhe o canal: Juliana perguntou se seria nas configurações e Rafael respondeu "por enquanto simples: um canal pra todo mundo, configurado no .env" (Slack 2020-03-10).
- Em 2024-03-11, a instabilidade do Twilio (timeouts) expôs jobs de lembrete presos e repetidos (Slack `contexto/slack/arquitetura.md`, 2024-03-12).

## Evidências
- Commits: `850b301` (2020-03-10) interface de canal pros lembretes; `8aad430` (2020-03-12) canal de sms (twilio); `ecca671` (2020-03-16) config dos lembretes no env; `4c4d6a8` (2020-05-06) testes dos canais de lembrete
- Arquivos: `app/Lembretes/CanalLembrete.php`, `app/Lembretes/Canais/SmsTwilio.php`, `config/lembretes.php`
- Rastros: `contexto/slack/arquitetura.md` (2020-03-10 e 2020-03-11); `contexto/slack/geral.md` (2023-09-12, sobre o efeito da interface)
- Data da decisão: 2020-03-10 = mensagens "vamos de SMS" e criação da interface no Slack (`contexto/slack/arquitetura.md`), mesmo dia do commit `850b301`
