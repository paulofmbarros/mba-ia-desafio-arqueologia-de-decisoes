# ADR-008: Anexos no S3 com URL pré-assinada temporária

- Status: Accepted
- Data: 2021-08-10
- Depends on: [ADR-007](ADR-007-migracao-da-vps-para-a-aws.md)

## Contexto
Em 2021-08-09, Thiago Fonseca subiu a segunda instância da aplicação atrás do balanceador. No dia seguinte, a Clínica Movimento relatou que "o anexo sumiu": o exame que a recepção subiu pela manhã dava 404, de forma intermitente. Juliana Prado explicou a causa: os anexos iam para storage/app/anexos (disco local do servidor) e o upload caía numa instância e o download na outra (Slack `contexto/slack/arquitetura.md`, 2021-08-10). O desenho original está em `docs/ARQUITETURA.md` (seção "Anexos"): disco local, download pelo Laravel em `GET /anexos/{id}` com conferência de login.

## Opções consideradas
1. **Manter o disco local com uma única instância.** Foi o paliativo imediato ("tira a segunda instância por enquanto", Rafael), não a decisão final.
2. **Guardar os anexos no S3, com download por URL pré-assinada (`temporaryUrl`) que expira em poucos minutos, e o arquivo nunca público.** Escolhida.

Needs Input: se outras alternativas (por exemplo, disco compartilhado entre instâncias) foram consideradas. As fontes não as mencionam.

## Decisão
Os anexos passam a ser gravados em um disco `s3`. O download é feito por URL pré-assinada (`ArmazenamentoAnexos::VALIDADE_MINUTOS`, hoje 10 minutos) e o arquivo nunca fica público. Thiago criou o bucket com bloqueio de acesso público e criptografia e uma role da aplicação com apenas put/get nele; Juliana fez o código de upload e download; Thiago fez o disco s3, um serviço S3 local no compose de dev e o comando de migração dos arquivos existentes (Slack 2021-08-10 e 2021-08-12).

## Consequências
### Positivas
- Upload e download funcionam em qualquer instância: Marcos testou alternando a instância e "tudo ok" (Slack 2021-08-18).
- O arquivo nunca fica público e a URL expira em poucos minutos (Rafael, Slack 2021-08-10).

### Negativas
- Foi preciso migrar os arquivos existentes: cerca de 41 mil arquivos copiados e conferidos antes de apagar os locais (Slack 2021-08-18 e 2021-08-19), com o comando `anexos:migrar-para-s3` (`220dd2e`).
- O ambiente de desenvolvimento passou a precisar de um S3 local no `docker-compose.yml` (`72295a3`).

## Evidências
- Commits: `72295a3` (2021-08-10) disco s3 e serviço s3 local no compose; `1eec607` (2021-08-11) anexos no s3 com url temporária; `220dd2e` (2021-08-12) comando para migrar anexos locais para o s3; `e1f518b` (2021-09-14) testes de anexos com storage fake
- Arquivos: `app/Anexos/ArmazenamentoAnexos.php`, `app/Http/Controllers/AnexoController.php`, `config/filesystems.php`, `docs/ARQUITETURA.md`
- Rastros: `contexto/slack/arquitetura.md` (2021-08-10, 2021-08-12, 2021-08-18 e 2021-08-19)
- Data da decisão: 2021-08-10 = mensagem de Rafael "anexos vão pro S3" no Slack (`contexto/slack/arquitetura.md`), mesmo dia do commit `72295a3`
