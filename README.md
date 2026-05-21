# Ford Service Flow - Plataforma Inteligente de Pós-Venda

### Equipe (Turma 3ESPZ)
* **Albert Katri** - RM556544
* **Bruno Leão** - RM555563
* **Bruno Biletsky** - RM554739
* **Paulo Akira** - RM556840

---

## 🚗 Visão do Projeto
O **Ford Service Flow** é um recorte técnico da "Plataforma Inteligente de Pós-Venda para Ford Motor Company". O objetivo deste sistema é demonstrar a viabilidade de uma arquitetura orientada a serviços (SOA) para gerenciar o ciclo de vida de manutenção de veículos, focando em transparência de preços, histórico digital certificado e valorização do ativo.

## 🏗️ Arquitetura SOA
O sistema foi desenhado seguindo os princípios de **Microservices/SOA**, garantindo modularidade, independência de implantação e escalabilidade.

```
┌─────────────────────────────────────────────────────────────────┐
│                         CLIENT / SWAGGER UI                     │
│         (http://localhost:8081 | 8082 /swagger-ui/index.html)   │
└───────────────────────┬─────────────────────────────────────────┘
                        │ HTTP / REST (JSON)
          ┌─────────────┴──────────────┐
          │                            │
          ▼                            ▼
┌─────────────────────┐     ┌──────────────────────────┐
│   vehicle-service   │     │    quotation-service      │
│    (porta 8081)     │     │      (porta 8082)         │
│                     │     │                           │
│  ┌───────────────┐  │     │  ┌────────────────────┐  │
│  │  Controller   │  │     │  │     Controller     │  │
│  └──────┬────────┘  │     │  └────────┬───────────┘  │
│         │           │     │           │               │
│  ┌──────▼────────┐  │     │  ┌────────▼───────────┐  │
│  │    Service    │  │     │  │      Service       │◄─┼─── Feign Client
│  └──────┬────────┘  │     │  └────────┬───────────┘  │  GET /api/vehicles/{vin}
│         │           │◄────┼───────────┘               │
│  ┌──────▼────────┐  │     │  ┌────────▼───────────┐  │
│  │  Repository   │  │     │  │     Repository     │  │
│  └──────┬────────┘  │     │  └────────┬───────────┘  │
│         │           │     │           │               │
│  ┌──────▼────────┐  │     │  ┌────────▼───────────┐  │
│  │  H2 Database  │  │     │  │    H2 Database     │  │
│  │   (Flyway)    │  │     │  │     (Flyway)       │  │
│  └───────────────┘  │     │  └────────────────────┘  │
└─────────────────────┘     └──────────────────────────┘
```

### 1. Vehicle-Service (Gestão de Veículos)
* **Responsabilidade:** Fonte única da verdade para dados do veículo e registros de manutenção.
* **Principais Funcionalidades:** Cadastro de veículos (VIN), atualização de quilometragem e consulta de histórico digital.
* **Tecnologias:** Java, Spring Boot, Spring Data JPA, H2/PostgreSQL, Flyway.

### 2. Quotation-Service (Orçamentação e Agendamento)
* **Responsabilidade:** Motor de cálculo de preços e orçamentos baseados em dados reais do veículo.
* **Integração:** Consome o `Vehicle-Service` via REST para obter dados de quilometragem e validar a existência do VIN antes de gerar orçamentos.
* **Tecnologias:** Java, Spring Boot, Spring Data JPA, H2/PostgreSQL, Flyway, WebClient/Feign.

## 🛠️ Tecnologias e Padrões
* **Linguagem:** Java 17+
* **Framework:** Spring Boot 3.x
* **Integração:** Web Services RESTful (JSON)
* **Documentação:** Swagger/OpenAPI (Contrato de API)
* **Banco de Dados:** H2 Database (In-memory) / PostgreSQL
* **Migrações:** Flyway
* **Tratamento de Erros:** Global Exception Handler com Status Codes HTTP padronizados.
* **Frontend:** Angular 21 + Angular Material (pasta `ford-ui/`)

## 🚀 Como Executar o Projeto

### Pré-requisitos
* Java 17 ou superior.
* Maven instalado.
* Node.js 18+ e npm (para o frontend Angular).

### Forma recomendada (script automático)

Na raiz do projeto, execute:

```bash
./start-projects.sh
```

O script inicia os três serviços (backends + Angular UI), aguarda até os backends estarem prontos e exibe os links. Logs ficam salvos em `logs/`.

### Forma manual

### Passo 1: Iniciar o Vehicle-Service (Porta 8081)
1. Navegue até a pasta `vehicle-service`.
2. Execute o comando: `mvn spring-boot:run`
3. Swagger disponível em: `http://localhost:8081/swagger-ui/index.html`

### Passo 2: Iniciar o Quotation-Service (Porta 8082)
1. Navegue até a pasta `quotation-service`.
2. Execute o comando: `mvn spring-boot:run`
3. Swagger disponível em: `http://localhost:8082/swagger-ui/index.html`

### Passo 3: Iniciar a Interface Angular (Porta 4200)
1. Navegue até a pasta `ford-ui`.
2. Instale as dependências (apenas na primeira vez): `npm install`
3. Execute o servidor de desenvolvimento: `npm start`
4. Acesse a UI em: `http://localhost:4200`

> O servidor de desenvolvimento usa um proxy reverso que roteia automaticamente as chamadas de API para os microserviços corretos, sem necessidade de configuração adicional de CORS.

## 🧪 Roteiro de Testes para a Faculdade (Exemplo de Fluxo SOA)

### Teste automatizado via script (recomendado)

Com os serviços já em execução, rode na raiz do projeto:

```bash
# Linux/Mac
./test-application.sh

# Windows
test-application.bat
```

O script executa **17 passos** em sequência, exibindo cada requisição, a resposta da API e um resumo final de passou/falhou:

| Passo | O que é testado |
|---|---|
| 0 | Conectividade com ambos os serviços |
| 1 | Listagem inicial de veículos |
| 2 | Cadastro de novo veículo |
| 3 | Consulta por VIN |
| 4–5 | Edição e confirmação de quilometragem |
| 6–7 | Remoção e erro 404 esperado |
| 8 | Re-cadastro do veículo |
| 9–11 | Criação e listagem de orçamentos (dois tipos) |
| 12–13 | Atualização de status (APPROVED / EXPIRED) |
| 14 | Remoção de orçamento |
| 15 | Validação SOA: VIN inválido recusado com 404 |
| 16–17 | Estado final do sistema |

> **Pré-requisito:** execute `./start-projects.sh` (ou `.bat`) primeiro e aguarde todos os serviços subirem antes de rodar o script de testes.

### Teste manual via Swagger

1.  **Consulta de Veículo Existente:**
    *   No Swagger do `vehicle-service`, execute `GET /api/vehicles`. Você verá o VIN `9BF1234567890ABCD` pré-cadastrado.
2.  **Geração de Orçamento Integrado:**
    *   No Swagger do `quotation-service`, use o endpoint `POST /api/quotes`.
    *   Informe o VIN `9BF1234567890ABCD` e o serviço `TROCA_OLEO`.
    *   O sistema retornará o orçamento com o preço de R$ 250,00, provando que o serviço consultou o VIN no outro sistema.
3.  **Teste de Tratamento de Erro (404):**
    *   No Swagger do `quotation-service`, tente gerar um orçamento para o VIN `NAO_EXISTE`.
    *   O sistema retornará um erro `404 Not Found` amigável com a mensagem: *"O VIN informado não foi localizado no serviço de frota da Ford"*
