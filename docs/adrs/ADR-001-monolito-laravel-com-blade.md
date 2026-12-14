# ADR-001: Monólito Laravel com telas em Blade

- Status: Accepted
- Data: 2019-04-02

## Contexto
No kickoff técnico de 2019-04-02, a Horalis tinha um MVP de **três meses** para três clínicas parceiras, com prazo descrito como "inegociável" porque a primeira mensalidade começava em julho. O escopo era agenda por profissional, cadastro de pacientes, marcação/remarcação/cancelamento pela recepção, lembrete por e-mail e relatório simples. O time era Rafael Lima (CTO) e Juliana Prado, que dominavam PHP e Laravel. App do paciente estava fora do MVP (ata `contexto/atas/2019-04-02-kickoff-tecnico.md`, seções 1 e 2).

## Opções consideradas
1. **Monólito PHP/Laravel com telas renderizadas no servidor em Blade, sem front-end separado.** Escolhida.
2. **Back-end em Node com SPA em React.** Descartada: ninguém do time tinha experiência real com essa combinação e o prazo do MVP não comportava a curva de aprendizado nem manter dois projetos (API + front), segundo a ata.

Needs Input: a mesma ata cita Postgres, hospedagem em VPS e SMTP do provedor como "outros pontos de stack", sem alternativas nem motivos registrados. Falta saber o que foi comparado nessas escolhas, se algo foi.

## Decisão
Construir o Horalis como um monólito Laravel (criado em `c5c258b` sobre o Laravel 5.8) com as telas em Blade, sem front-end separado nem build de JavaScript. O commit `92b00f0` ("remove frontend do skeleton, vamos de blade puro") materializa a decisão um dia antes da ata, e o painel de login e agenda foi construído assim (`4cef92a`).

## Consequências
### Positivas
- O time usou o que já dominava e evitou aprender stack nova dentro do prazo de três meses (ata, seção 2).
- Um único projeto para manter, em vez de API + front (ata, seção 2).

### Negativas
- A ata registra que Rafael achou que "pode fazer sentido rever no futuro se houver app ou front mais rico". Quando o app do paciente surgiu, a API foi criada dentro do mesmo monólito, em `routes/api.php` (Slack, `contexto/slack/arquitetura.md`, 2021-02-17), o que mantém painel e API acoplados à mesma aplicação e ao mesmo deploy.

## Evidências
- Commits: `c5c258b` (2019-04-01) projeto inicial Laravel 5.8; `92b00f0` (2019-04-01) remove frontend do skeleton, vamos de blade puro; `4cef92a` (2019-04-08) login do painel
- Arquivos: `composer.json`, `routes/web.php`, `resources/views/layouts/painel.blade.php`
- Rastros: `contexto/atas/2019-04-02-kickoff-tecnico.md` (seção 2: decisão, motivos e alternativa descartada); `docs/ARQUITETURA.md` (seção "Visão geral": monólito Laravel com Blade)
- Data da decisão: 2019-04-02 = data da ata do kickoff técnico (`contexto/atas/2019-04-02-kickoff-tecnico.md`)
