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

## 🚀 Como Executar o Projeto

### Pré-requisitos
* Java 17 ou superior.
* Maven instalado.

### Forma recomendada (script automático)

Na raiz do projeto, execute:

```bash
./start-projects.sh
```

O script inicia os dois serviços, aguarda até estarem prontos e exibe os links. Logs ficam salvos em `logs/`.

### Forma manual

### Passo 1: Iniciar o Vehicle-Service (Porta 8081)
1. Navegue até a pasta `vehicle-service`.
2. Execute o comando: `mvn spring-boot:run`
3. Swagger disponível em: `http://localhost:8081/swagger-ui/index.html`

### Passo 2: Iniciar o Quotation-Service (Porta 8082)
1. Navegue até a pasta `quotation-service`.
2. Execute o comando: `mvn spring-boot:run`
3. Swagger disponível em: `http://localhost:8082/swagger-ui/index.html`

## 🧪 Roteiro de Testes para a Faculdade (Exemplo de Fluxo SOA)

1.  **Consulta de Veículo Existente:**
    *   No Swagger do `vehicle-service`, execute `GET /api/vehicles`. Você verá o VIN `9BF1234567890ABCD` pré-cadastrado.
2.  **Geração de Orçamento Integrado:**
    *   No Swagger do `quotation-service`, use o endpoint `POST /api/quotes`.
    *   Informe o VIN `9BF1234567890ABCD` e o serviço `TROCA_OLEO`.
    *   O sistema retornará o orçamento com o preço de R$ 250,00, provando que o serviço consultou o VIN no outro sistema.
3.  **Teste de Tratamento de Erro (404):**
    *   No Swagger do `quotation-service`, tente gerar um orçamento para o VIN `NAO_EXISTE`.
    *   O sistema retornará um erro `404 Not Found` amigável com a mensagem: *"O VIN informado não foi localizado no serviço de frota da Ford"*
