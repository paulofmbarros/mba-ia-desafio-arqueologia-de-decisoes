---
name: horalis-c4-plantuml
description: Use para criar os diagramas C4 (níveis 1, 2 e 3) do Horalis em PlantUML em docs/c4/, a partir do docs/HLD.md, e compilá-los com plantuml -checkonly. Só retrata o sistema de hoje.
---

# Horalis — C4 em PlantUML

Entrada: `docs/HLD.md` (já conferido no código). Os C4 e o HLD retratam o **mesmo sistema de hoje**. Se algo do C4 não está no HLD, um dos dois está errado: corrija o HLD primeiro.

## Arquivos (um por nível, nível no nome)
- `docs/c4/horalis-c1.puml` — Contexto: pessoas (recepção, profissionais, admin da clínica, paciente) e sistemas externos que a Horalis usa hoje (provedores de mensagem/e-mail/SMS/WhatsApp, S3, Sentry, app do paciente como cliente da API…). **Só o que existe hoje**; confirme cada um no código/`.env.example`.
- `docs/c4/horalis-c2.puml` — Containers: **todos** os do compose + aplicação + armazenamento. **Toda relação com tecnologia/protocolo** (ex.: `"HTTPS/JSON"`, `"SQL/TCP 5432"`, `"Redis protocol"`, `"S3 API/HTTPS"`).
- `docs/c4/horalis-c3.puml` — Componentes **somente do container da aplicação** (controllers/middleware, serviços de domínio, jobs, eventos/listeners, canais de lembrete, tenancy, criptografia, anexos), com relações.

## Cabeçalho obrigatório
```
@startuml horalis-c1
!include <C4/C4_Context>      ' c2: <C4/C4_Container>   c3: <C4/C4_Component>
...
@enduml
```
Use as macros `Person`, `System`, `System_Ext`, `Container`, `ContainerDb`, `Container_Boundary`, `Component`, `Rel`. Descrições em português.

## Compilação (faça já no C1, não deixe para o fim)
Defina `PLANTUML_JAR` apontando para um `plantuml.jar` baixado fora do repositório (releases oficiais do PlantUML; precisa de Java). Então:
```
java -jar "$PLANTUML_JAR" -checkonly "docs/c4/*.puml"
```
O código de saída tem de ser 0. A biblioteca `<C4/...>` já vem embutida no PlantUML; se o include falhar, use a versão do jar mais nova ou a inclusão equivalente do C4-PlantUML.

## Nada do que deixou de existir
Confira contra o mapa de evidências: não desenhe MeiliSearch, canal de e-mail de lembretes, schema por clínica, mailhog, deploy por script na VPS, GraphQL.
