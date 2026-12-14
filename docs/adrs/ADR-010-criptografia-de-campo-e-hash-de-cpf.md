# ADR-010: Criptografia de campo para CPF e notas clínicas, com `cpf_hash` para busca

- Status: Accepted
- Data: 2022-05-04

## Contexto
A equipe avaliava deixar de separar cada clínica em um schema e unificar os dados identificando a clínica em cada registro. Consultada, a DPO Paula Mendes respondeu por e-mail em 2022-05-03 que isso "não é proibido" pela LGPD, mas tira a proteção que hoje "vem de graça" da separação (`contexto/emails/2022-05-03-dpo-criptografia.md`). A busca por CPF é usada o tempo todo pela recepção.

## Opções consideradas
1. **Confiar só na criptografia de disco do banco gerenciado (RDS).** Descartada pela DPO: protege contra levar o disco ou um backup, mas não contra acesso pela aplicação nem contra uma consulta mal escrita que traga registros de outra clínica em texto claro.
2. **Criptografia em nível de campo para `cpf` e `notas_clinicas`, mais um hash com chave do CPF para a busca.** Escolhida, como recomendado pela DPO.

## Decisão
Em 2022-05-04, Rafael Lima respondeu: "vamos fazer a criptografia de CPF e notas clínicas antes de qualquer unificação, com o hash para a busca por CPF do jeito que você descreveu" (e-mail). Concretamente (ata `contexto/atas/2022-05-20-reuniao-tenancy.md`):
- `cpf` e `notas_clinicas` com o cast `encrypted` do Laravel (`1be1d22`);
- coluna `cpf_hash` (HMAC-SHA256 com chave própria) para a busca por CPF (`98ff77d`, `app/Criptografia/HashCpf.php`);
- conversão dos dados existentes em todos os schemas (`1896d92`, comando de criptografia).
A ata registra que os casts e o `cpf_hash` estavam em produção desde 2022-05-17 e condiciona a unificação dos dados a isso (ADR-011).

Needs Input: onde a chave de criptografia e a chave do HMAC ficam guardadas, e se há rotação. A DPO pede que a chave do hash fique separada do banco; as fontes não dizem como foi feito. O `.env.example` e `config/app.php` foram alterados em `98ff77d`, mas isso não responde à pergunta.

## Consequências
### Positivas
- Quem olhar a tabela diretamente vê apenas texto embaralhado; só a aplicação, com a chave, lê (e-mail da DPO, item 1).
- A busca por CPF continua funcionando, comparando o `cpf_hash` (e-mail, item 3).
- É a condição que permitiu unificar os dados (ata 2022-05-20, "Condição para a migração").

### Negativas
- O CPF criptografado não pode ser pesquisado diretamente, então foi preciso manter uma coluna adicional e uma chave adicional (e-mail, item 3); a coluna `cpf` teve de virar `text` (`1be1d22`).
- Foi preciso converter os dados já existentes em todos os schemas (ata 2022-05-20; `1896d92`).

## Evidências
- Commits: `1be1d22` (2022-05-10) criptografia de cpf e notas clínicas; `98ff77d` (2022-05-12) busca de paciente por cpf com hash; `1896d92` (2022-05-17) comando para criptografar dados existentes; `0b019de` (2022-05-24) testes de criptografia e busca por cpf
- Arquivos: `app/Models/Paciente.php`, `app/Criptografia/HashCpf.php`, `app/Console/Commands/CriptografarDadosPacientes.php`
- Rastros: `contexto/emails/2022-05-03-dpo-criptografia.md` (orientação da DPO e resposta de Rafael em 2022-05-04); `contexto/atas/2022-05-20-reuniao-tenancy.md` (seção "Condição para a migração")
- Data da decisão: 2022-05-04 = resposta de Rafael Lima à DPO aceitando a recomendação (`contexto/emails/2022-05-03-dpo-criptografia.md`)
