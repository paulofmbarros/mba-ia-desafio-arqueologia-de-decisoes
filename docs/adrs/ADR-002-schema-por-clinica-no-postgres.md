# ADR-002: Isolamento dos dados por schema Postgres por clínica

- Status: Superseded
- Data: 2019-04-02
- Superseded by: [ADR-011](ADR-011-tenancy-por-tenant-id.md)

## Contexto
O sistema guardaria dados de saúde de pacientes, que a LGPD trata como sensíveis. Na ata do kickoff de 2019-04-02, a Helena Duarte (CEO) trouxe a orientação do advogado da empresa: isolar os dados de cada clínica "da forma mais forte que for viável", para que um erro de programação não expusesse pacientes de uma clínica a outra (ata `contexto/atas/2019-04-02-kickoff-tecnico.md`, seção 3). O `docs/ARQUITETURA.md` (jul/2019) repete esse motivo.

## Opções consideradas
1. **Um schema por clínica (`clinica_<slug>`) no mesmo banco Postgres**, com as mesmas tabelas em cada um. Escolhida.
2. **Banco único com coluna `clinica_id` em cada tabela, filtrando nas consultas.** Descartada "pelo risco de vazamento de dados entre clínicas": basta uma consulta sem o filtro para mostrar dados de outra clínica (ata, seção 3).

## Decisão
Cada clínica ganha um schema próprio `clinica_<slug>`. O schema `public` guarda só o que é comum (`tenants` e `users`). A aplicação identifica a clínica pelo usuário logado e troca o `search_path` da conexão a cada requisição, por middleware. Isso foi implementado em `7a4da6a` (middleware `DefinirSchemaTenant`, migrations da clínica separadas), com os comandos `tenants:migrate` (`797ec44`) e `tenants:criar` (`47031f4`). As migrations das tabelas da clínica ficavam em `database/migrations/tenant`.

## Consequências
### Positivas
- Uma consulta esquecida sem filtro não enxerga outra clínica (ata, seção 3; `docs/ARQUITETURA.md`).

### Negativas
- Rafael observou na própria ata que seria preciso um jeito de rodar as migrations em todos os schemas e de criar o schema para clínica nova (ata, seção 3); isso virou os comandos `tenants:migrate` e `tenants:criar`.
- O tempo de migration passou a crescer com o número de clínicas. No incidente de 2022-04-12, o `tenants:migrate` levou cerca de 5h30 em 380 schemas, com estado misto durante o deploy e erro 500 nas clínicas ainda não migradas (`docs/postmortems/2022-04-12-deploy-travado.md`). Essa consequência levou à decisão registrada na ADR-011.

## Evidências
- Commits: `7a4da6a` (2019-05-08) schema por clínica: migrations da clínica separadas e search_path no middleware; `797ec44` (2019-05-10) comando tenants:migrate; `47031f4` (2019-05-17) comando tenants:criar; `827b1b7` (2022-06-28) remove schema por clínica
- Arquivos: `app/Http/Middleware/DefinirSchemaTenant.php`, `app/Console/Commands/TenantsMigrate.php`, `database/migrations/tenant`, `docs/ARQUITETURA.md`
- Rastros: `contexto/atas/2019-04-02-kickoff-tecnico.md` (seção 3); `docs/postmortems/2022-04-12-deploy-travado.md`
- Data da decisão: 2019-04-02 = data da ata do kickoff técnico (`contexto/atas/2019-04-02-kickoff-tecnico.md`)
