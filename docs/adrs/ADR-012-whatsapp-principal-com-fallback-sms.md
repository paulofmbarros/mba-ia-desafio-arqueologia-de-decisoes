# ADR-012: WhatsApp (Cloud API) como canal principal dos lembretes, com fallback para SMS

- Status: Accepted
- Data: 2023-09-12
- Amends: [ADR-004](ADR-004-sms-twilio-atras-da-interface-canal-lembrete.md)

## Contexto
Desde 2020 as clínicas pediam WhatsApp, e a decisão de 2020-03-10 deixou a interface `CanalLembrete` preparada para ele (ADR-004). Em 2023-09-12, Rafael Lima anunciou no Slack que o WhatsApp passava a ser o canal principal de lembretes em todas as clínicas, com SMS de fallback. Segundo ele, num piloto com 40 clínicas em julho e agosto, as faltas caíram de 18% para 11% (`contexto/slack/geral.md`, 2023-09-12).

## Opções consideradas
1. **Ficar só no SMS**, que já funcionava. Descartada por Rafael: o SMS é "o 18% do piloto", é caro por mensagem e o paciente lê muito menos que no WhatsApp.
2. **WhatsApp por um BSP (intermediário).** Descartada: Juliana Prado disse que olharam dois BSPs, que cobram por mensagem em cima do que a Meta já cobra, e que seria mais um intermediário guardando dado de paciente.
3. **WhatsApp direto pela Cloud API da Meta.** Escolhida: "template aprovado no gerenciador da Meta e uma chamada HTTP por lembrete" (Rafael).

## Decisão
O WhatsApp passa a ser o canal principal, via Cloud API da Meta, e o SMS fica como fallback. O WhatsApp só é usado para paciente com `aceita_whatsapp` marcado; sem aceite, ou se a mensagem falhar, sai SMS como antes (Slack 2023-09-12). Implementado como mais uma implementação de `CanalLembrete`, com uma cadeia que tenta o WhatsApp e cai para o SMS (`CanalComFallback`, `16d93d2`). A configuração atual lista os canais como `['whatsapp', 'sms']` (`config/lembretes.php`). O aceite fica no cadastro do paciente no painel (`e1dc55f`); no app entraria na versão seguinte (Beatriz Nogueira, Slack 2023-09-12).

Needs Input: como o piloto de julho e agosto de 2023 rodou, já que o primeiro commit do canal de WhatsApp é de 2023-09-05 (`174d1ba`) e não há registros anteriores no repositório.

## Consequências
### Positivas
- No piloto, as faltas caíram de 18% para 11% (Rafael, Slack 2023-09-12).
- A interface de 2020 permitiu entrar com pouca mudança no job: "quase não mexemos no job" (Marcos Teixeira) e "a interface de 2020 se pagou" (Juliana).

### Negativas
- Depende de aprovação de templates no gerenciador da Meta e do aceite do paciente (`aceita_whatsapp`); quem não aceitou continua no SMS (Slack 2023-09-12).
- O aceite não estava disponível no app, apenas no painel, até a versão seguinte (Beatriz, Slack 2023-09-12).

## Evidências
- Commits: `174d1ba` (2023-09-05) canal de whatsapp pela cloud api; `e1dc55f` (2023-09-06) opt-in de whatsapp no cadastro do paciente; `16d93d2` (2023-09-12) whatsapp como canal principal com fallback para sms; `0e38e8f` (2023-09-19) testes do fallback dos canais de lembrete
- Arquivos: `app/Lembretes/CanalComFallback.php`, `app/Lembretes/FabricaDeCanais.php`, `app/Lembretes/Canais/WhatsAppCloud.php`, `config/lembretes.php`
- Rastros: `contexto/slack/geral.md` (2023-09-12); `contexto/slack/arquitetura.md` (2020-03-10, WhatsApp "deixa preparado")
- Data da decisão: 2023-09-12 = anúncio de Rafael no Slack (`contexto/slack/geral.md`), mesmo dia do commit `16d93d2`
