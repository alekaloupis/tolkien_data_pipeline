# Pipeline ELT completo para dados da API do universo Tolkien.

## Ainda em construção

## 1. Sobre o projeto

Esse projeto implementa uma pipeline de ELT (Extract - Load - Transform) completo dos dados da [The One API](https://the-one-api.dev/) do universo Tolkien. Toda infraestrutura é orquestrada via Docker, garantindo reprodutibilidade do projeto.

O fluxo é organizado pela ferramenta Apache Airflow, que inicia a pipeline executando um script python de extração dos dados da API. Em seguida os dados crus são carregados em um banco de dados Postgres SQL. Dentro do banco são executadas transformações de acordo com a Arquitetura Medalhão (camadas bronze, prata e ouro) efetuadas pelo dbt, perfeitamente integrado ao Airflow através do Astronomer Cosmos. 

## 2. Arquitetura e tecnologias utilizadas

Este projeto foi criado utilizando as seguintes ferramentas: 

. Orquestração: Apache Airflow (com Astronomer Cosmos)

. Transformação: dbt Core / dbt-postgres

. Armazenamento: PostgreSQL

. Infraestrutura: Docker e Docker Compose

. Linguagens: Python 3.11 e SQL 

## 3. Arquitetura Medalhão

Nessa arquitetura de organização, os dados fluem através de três camadas (bronze, prata e ouro), cada uma com sua respectiva responsabilidade. 

Dentre as vantagens da Arquitetura Medalhão, é possível destacar o isolamento dos erros, a divisão de responsabilidades entre os times, a possibilidade de rastrear com clareza a linhagem dos dados.

Essa arquitetura implementa o conceito de ELT (Extract, Load, Transform) no qual primeiramente os dados são carregados no ambiente de destino. Em seguida, sofrem transformações, finalizando com a preparação para os usuários finais (analistas de dados, de negócios, etc). Dentre outras vantagens, o modelo ELT permite preservação do histórico bruto dos dados e ingestão mais veloz. 

Destacamos abaixo a responsabilidade de cada uma das camadas da Arquitetura Medalhão

. Bronze: camada responsável por armazenar os dados brutos extraídos diretamente da The One API. Nessa camada não são feitas transformações para que os dados em sua forma original permaneçam preservados.

. Silver: camada responsável por efetuar as transformações necessárias, a saber remoção de duplicados, normalização, padronização dos nomes das colunas, e definição correta da tipagem.

. Gold: camada responsável por agregar e modelar os dados de forma adequada para os usuários finais, sejam outros analistas de dados ou de negócios. 


## 4. Estrutura do repositório 

```
tolkien_data_pipeline/
├── dags/
│   └── tolkien_cosmos_dag.py           # Definição das DAGs do Airflow (Extração e Transformação via Cosmos)
├── dbt_tolkien/                        # Diretório raiz do projeto dbt
│   ├── macros/
│   │   └── criar_funcoes.sql           # Macro SQL para criação de UDFs customizadas no PostgreSQL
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
│   │   │   └── metrics/
│   │   │       ├── mart_birth_char.sql                 # Métrica: personagens por ano de nascimento
│   │   │       ├── mart_birth_death_status_char.sql    # Métrica: personagens por status de nascimento/morte
│   │   │       ├── mart_birth_race_death_status.sql    # Métrica: personagens por raças e status de mortalidade
│   │   │       ├── mart_gender_char.sql                # Métrica: distribuição por gênero dos personagens
│   │   │       ├── mart_movie.sql                      # Métrica: dados agregados de filmes
│   │   │       ├── mart_quote_birth_char.sql           # Métrica: citações cruzadas com nascimento dos personagens
│   │   │       ├── mart_quote_char_movie.sql           # Métrica: citações por personagem e filme
│   │   │       ├── mart_quote_char.sql                 # Métrica: total de citações por personagem
│   │   │       ├── mart_quote_gender_char.sql          # Métrica: citações por gênero do personagens
│   │   │       ├── mart_quote_movie.sql                # Métrica: citações por filme
│   │   │       ├── mart_quote_race_char.sql            # Métrica: citações por raça do personagens
│   │   │       ├── mart_race_char.sql                  # Métrica: quantidade de personagens por raça
│   │   │       ├── mart_race_gender_char.sql           # Métrica: cruzamento de raça e gênero dos personagens
│   │   │       ├── mart_realm_char.sql                 # Métrica: personagens por reino
│   │   │       ├── mart_trilogy_movies.sql             # Métrica: dados consolidados da trilogia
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
