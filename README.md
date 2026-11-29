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
├── analyses/              # Queries SQL ad-hoc do dbt (não materializadas no banco)
├── dags/                  # Definição das DAGs do Airflow (Extração e Cosmos/dbt)
├── dbt_tolkien/           # Projeto dbt (transformações e modelagem)
│   ├── macros/            # Funções SQL customizadas 
│   ├── models/            # Modelos SQL organizados por camadas
│   │   ├── bronze/        # Camada Bronze (Raw)
│   │   ├── silver/        # Camada Prata (Limpeza e Staging)
│   │   ├── gold/          # Camada Ouro (Modelos de negócio/Marts)
│   │   └── staging/       # Modelos intermediários (ex: stg_books)
│   ├── seeds/             # Diretorio para armazenar arquivo csv inicial. Neste projeto não se aplica
│   ├── snapshots/         # Captura de histórico de mudanças (SCD Type 2). Neste projeto não se aplica
│   ├── tests/             # Testes de qualidade de dados customizados. Neste projeto não se aplica.
│   ├── dbt_project.yml    # Configuração principal do projeto dbt
│   └── profiles.yml       # Configuração de conexão (usando variáveis de ambiente)
├── scripts/               # Script Python para extração da API (EL - Extract/Load)
├── .env.example           # Definição de variáveis de ambiente necessárias
├── .gitignore             # Regras para evitar subir arquivos desnecessários/segredos
├── docker-compose.yaml    # Definição dos serviços (Airflow, Postgres)
├── Dockerfile             # Imagem customizada do Airflow (com venv isolado para o dbt)
└── README.md              # Documentação do projeto
```
