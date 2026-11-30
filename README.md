# Pipeline ELT completo para dados da API do universo Tolkien.

## Ainda em construção

## 1. Sobre o projeto

Esse projeto implementa uma pipeline de ELT (Extract - Load - Transform) completo dos dados da [The One API](https://the-one-api.dev/) do universo Tolkien. Toda infraestrutura é orquestrada via Docker, garantindo reprodutibilidade do projeto.

O fluxo é organizado pela ferramenta Apache Airflow, que inicia a pipeline executando um script python de extração dos dados da API. Em seguida os dados crus são carregados em um banco de dados Postgres SQL. Dentro do banco são executadas transformações de acordo com a Arquitetura Medalhão (camadas bronze, prata e ouro) efetuadas pelo dbt, perfeitamente integrado ao Airflow através do Astronomer Cosmos. 

## 2. Arquitetura e tecnologias utilizadas

Este projeto foi criado utilizando as seguintes ferramentas: 

- Orquestração: Apache Airflow (com Astronomer Cosmos)

- Transformação: dbt Core / dbt-postgres

- Armazenamento: PostgreSQL

- Infraestrutura: Docker e Docker Compose

- Linguagens: Python 3.11 e SQL 

## 3. Arquitetura Medalhão

Nessa arquitetura de organização, os dados fluem através de três camadas (bronze, prata e ouro), cada uma com sua respectiva responsabilidade. 

Dentre as vantagens da Arquitetura Medalhão, é possível destacar o isolamento dos erros, a divisão de responsabilidades entre os times, a possibilidade de rastrear com clareza a linhagem dos dados.

Essa arquitetura implementa o conceito de ELT (Extract, Load, Transform) no qual primeiramente os dados são carregados no ambiente de destino. Em seguida, sofrem transformações, finalizando com a preparação para os usuários finais (analistas de dados, de negócios, etc). Dentre outras vantagens, o modelo ELT permite preservação do histórico bruto dos dados e ingestão mais veloz. 

Destacamos abaixo a responsabilidade de cada uma das camadas da Arquitetura Medalhão

- Bronze: camada responsável por armazenar os dados brutos extraídos diretamente da The One API. Nessa camada não são feitas transformações para que os dados em sua forma original permaneçam preservados.

- Silver: camada responsável por efetuar as transformações necessárias, a saber remoção de duplicados, normalização, padronização dos nomes das colunas, e definição correta da tipagem.

- Gold: camada responsável por agregar e modelar os dados de forma adequada para os usuários finais, sejam outros analistas de dados ou de negócios. 


## 4. Estrutura do repositório 

```
tolkien_data_pipeline/
├── dags/
│   └── tolkien_cosmos_dag.py           # Definição das DAGs do Airflow (Extração e Transformação via Cosmos)
├── dbt_tolkien/                        # Diretório raiz do projeto dbt
│   ├── macros/
│   │   └── criar_funcoes.sql           # Macro SQL utilizado sobretudo para transformar a tabela de personagens
│   ├── models/
│   │   ├── bronze/
│   │   │   ├── bronze_char.sql         # Modelo de extração/espelhamento de personagens (Raw)
│   │   │   ├── bronze_movie.sql        # Modelo de extração/espelhamento de filmes (Raw)
│   │   │   ├── bronze_quote.sql        # Modelo de extração/espelhamento de citações (Raw)
│   │   │   └── schema.yml              # Definição de fontes, testes de qualidade e documentação da Bronze
│   │   ├── silver/
│   │   │   ├── silver_char.sql         # Modelo de limpeza, tipagem e padronização de personagens
│   │   │   ├── silver_movie.sql        # Modelo de limpeza, tipagem e padronização de filmes
│   │   │   ├── silver_quote.sql        # Modelo de limpeza, tipagem e padronização de citações
│   │   │   └── schema.yml              # Definição de testes e documentação da Silver
│   │   ├── gold/
│   │   │   ├── dimensions/
│   │   │   │   ├── dim_char.sql        # Dimensão de personagens (modelagem dimensional)
│   │   │   │   └── dim_movie.sql       # Dimensão de filmes (modelagem dimensional)
│   │   │   ├── facts/
│   │   │   │   └── fact_quote.sql      # Tabela Fato contendo as citações e chaves estrangeiras
│   │   │   └── metrics/                # Diferentes métricas criadas para facilitar as análises 
│   │   │       ├── mart_birth_char.sql                 
│   │   │       ├── mart_birth_death_status_char.sql   
│   │   │       ├── mart_birth_race_death_status.sql    
│   │   │       ├── mart_gender_char.sql               
│   │   │       ├── mart_movie.sql                     
│   │   │       ├── mart_quote_birth_char.sql           
│   │   │       ├── mart_quote_char_movie.sql           
│   │   │       ├── mart_quote_char.sql                 
│   │   │       ├── mart_quote_gender_char.sql         
│   │   │       ├── mart_quote_movie.sql                
│   │   │       ├── mart_quote_race_char.sql            
│   │   │       ├── mart_race_char.sql                 
│   │   │       ├── mart_race_gender_char.sql           
│   │   │       ├── mart_realm_char.sql                
│   │   │       ├── mart_trilogy_movies.sql             
│   │   │       └── schema.yml                          # Testes e documentação de toda a camada Gold
│   │   └── sources.yml                 # Declaração das tabelas de origem (dados criados pelo script Python)
│   ├── dbt_project.yml                 # Configurações globais do projeto dbt (pastas, materializações)
│   └── profiles.yml                    # Credenciais de conexão com o PostgreSQL (via variáveis de ambiente)
├── scripts/
│   └── extract_api.py                  # Script Python de ingestão (Extrai da API e carrega na Bronze)
├── .env.example                        # Template das variáveis de ambiente (sem dados sensíveis)
├── .gitignore                          # Regras para evitar subir pastas temporárias e segredos
├── docker-compose.yaml                 # Orquestração dos containers (Airflow, Postgres, etc)
├── Dockerfile                          # Imagem customizada do Airflow com o ambiente virtual do dbt
└── README.md                           # Documentação principal do projeto
```

## 5. Como executar o projeto 

. Pré-requisitos: [Docker Desktop](https://docs.docker.com/) e uma conta na [The One API](https://the-one-api.dev/) para obter o API Token

### Passo a Passo

#### 1. Clonar o repositório

```bash
git clone https://github.com/alekaloupis/tolkien_data_pipeline.git
cd tolkien_data_pipeline
```

#### 2. Configurar as variáveis de ambiente

```bash
cd database_tolkien
cp .env.example .env (Linux)
copy .env.example .env (Windows)
```
Abra o arquivo .env e insira seu token da API e as credenciais do banco de dados.


#### 3. Subindo os containeres

```bash
docker compose up -d
```
Aguarde alguns instantes enquanto as imagens são construídas (incluindo a instalação do dbt em um ambiente virtual exclusivo) e o banco de dados é inicializado.

#### 4. Inicializando o Airflow (Apenas na primeira execução)

Caso o banco de metadados do Airflow esteja sendo criado do zero, execute o comando de inicialização:

```bash
docker compose up airflow-init
```
Em algumas ocasiões, o serviço ```airflow-webserver ``` pode não iniciar automaticamente junto com os outros containers devido a tempo de inicialização ou conflitos de porta. Se você tentar acessar [http://localhost:8080] e a interface não carregar, force a inicialização do serviço com:

```bash
docker compose up airflow-webserver
```

#### 5. Acessando o Airflow:

- Abra o navegador e acesse: http://localhost:8080

- Usuário: airflow

- Senha: airflow (ou a senha configurada no seu docker-compose.yaml)


#### 6. Configurando a Conexão com o Banco de Dados (Crucial para o Cosmos):
   
Para que o dbt (via Astronomer Cosmos) consiga se conectar ao PostgreSQL, é necessário configurar a conexão no Airflow:

- a. No menu superior do Airflow, vá em Admin > Connections.

- b. Clique no botão + (Add a new record) para criar uma nova conexão.

- c. Preencha com os seguintes dados:

    - Connection Id: airflow_db
  
    - Connection Type: Postgres
  
    - Host: postgres (nome do serviço no docker-compose)
  
    - Database: (O mesmo definido no seu .env)
  
    - Login: (O mesmo definido no seu .env)
  
    - Password: (A mesma senha definida no seu .env)
  
    - Port: 5432 (porta interna do container)

#### 7. Executando o Pipeline:
   
Na interface do Airflow, localize a DAG ```tolkien_extract_and_transform``` e clique no botão de Play para iniciar o fluxo. Ela fará a extração e, ao final, disparará automaticamente a DAG ```tolkien_dbt_transformations ``` (gerenciada pelo Cosmos).





















