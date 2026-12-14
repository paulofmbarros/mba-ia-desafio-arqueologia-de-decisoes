# ADR-006: Autenticação da API com Laravel Sanctum (token opaco por dispositivo)

- Status: Accepted
- Data: 2021-02-17
- Depends on: [ADR-005](ADR-005-api-rest-versionada-na-url.md)

## Contexto
A API do app do paciente (ADR-005) precisava de autenticação. O paciente pode perder o celular ou a clínica pode bloquear o paciente, então era preciso poder derrubar tokens (Slack `contexto/slack/arquitetura.md`, 2021-02-17).

## Opções consideradas
1. **JWT com tymon/jwt-auth (pacote)**, proposto por Beatriz Nogueira, que o usava no emprego anterior. Questionado por Juliana Prado: JWT stateless é chato de revogar. Beatriz sugeriu blacklist no cache ou token curto com refresh; Rafael respondeu que isso é "reinventar sessão em cima de JWT".
2. **Laravel Sanctum**, com token opaco guardado no banco, em que "revogar é apagar a linha". Escolhida. Beatriz concordou: "é oficial do laravel, menos uma dependência de terceiro".

## Decisão
Autenticar a API com Sanctum, com **um token por dispositivo**. O Sanctum foi instalado em `4381c6b` e o login do paciente por token em `e75f608`, com a rota `POST /api/v1/auth/token` e o middleware `auth:sanctum` em `routes/api.php`.

## Consequências
### Positivas
- Revogar um token é apagar uma linha do banco (Rafael, Slack 2021-02-17).
- Uma dependência de terceiro a menos, por ser pacote oficial do Laravel (Beatriz, Slack 2021-02-17).

### Negativas
- A tabela `personal_access_tokens` precisava existir antes de se saber a clínica do paciente (Beatriz, Slack 2021-02-18). Com o schema por clínica (ADR-002), a solução inicial foi o app mandar o slug da clínica no login e o header `X-Clinica`, e o middleware ajustar o `search_path` antes do Sanctum. Depois da unificação (ADR-011), o commit `9356b12` ("tenant identificado pelo dono do token") mudou esse caminho.

## Evidências
- Commits: `4381c6b` (2021-03-02) instala sanctum; `e75f608` (2021-03-04) login do paciente por token; `7e10085` (2021-04-20) senha do app na ficha do paciente; `9356b12` (2022-07-12) tenant identificado pelo dono do token
- Arquivos: `config/sanctum.php`, `routes/api.php`, `app/Http/Controllers/Api/V1/AuthController.php`
- Rastros: `contexto/slack/arquitetura.md` (2021-02-17 e 2021-02-18)
- Data da decisão: 2021-02-17 = mensagem "fechado: REST, /api/v1, Sanctum com um token por dispositivo" no Slack (`contexto/slack/arquitetura.md`)
