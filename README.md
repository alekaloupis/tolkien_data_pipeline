# Pipeline ELT completo para dados da API do universo Tolkien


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

Destacamos abaixo a responsabilidade de cada uma das camadas da Arquitetura Medalhão:

- Bronze: camada responsável por armazenar os dados brutos extraídos diretamente da The One API. Nessa camada não são feitas transformações para que os dados em sua forma original permaneçam preservados.

- Silver: camada responsável por efetuar as transformações necessárias, a saber remoção de duplicados, normalização, padronização dos nomes das colunas, e definição correta da tipagem.

- Gold: camada responsável por agregar e modelar os dados de forma adequada para os usuários finais, sejam outros analistas de dados ou de negócios. 


## 4. Estrutura do repositório 

```
tolkien_data_pipeline/                    # Raiz do repositório (criada pelo git clone)
└── database_tolkien/                     # Subpasta que contém todos os arquivos do projeto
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
    │   │   │   ├── metrics/                # Diferentes métricas criadas para facilitar as análises (ver tópico 5 para detalhes)
    │   │   │   │   ├── mart_birth_char.sql
    │   │   │   │   ├── mart_birth_death_status_char.sql
    │   │   │   │   ├── mart_birth_race_death_status.sql
    │   │   │   │   ├── mart_gender_char.sql
    │   │   │   │   ├── mart_movie.sql
    │   │   │   │   ├── mart_quote_birth_char.sql
    │   │   │   │   ├── mart_quote_char_movie.sql
    │   │   │   │   ├── mart_quote_char.sql
    │   │   │   │   ├── mart_quote_gender_char.sql
    │   │   │   │   ├── mart_quote_movie.sql
    │   │   │   │   ├── mart_quote_race_char.sql
    │   │   │   │   ├── mart_race_char.sql
    │   │   │   │   ├── mart_race_gender_char.sql
    │   │   │   │   ├── mart_realm_char.sql
    │   │   │   │   └── mart_trilogy_movies.sql
    │   │   │   └── schema.yml              # Testes e documentação de toda a camada Gold (na raiz da gold)
    │   │   └── sources.yml                 # Declaração das tabelas de origem (dados criados pelo script Python)
    │   ├── dbt_project.yml                 # Configurações globais do projeto dbt (pastas, materializações)
    │   ├── profiles.yml                    # Credenciais de conexão com o PostgreSQL (via variáveis de ambiente)
    │   ├── packages.yml                    # Declaração de dependências/pacotes externos do dbt
    │   └── package-lock.yml                # Lockfile que trava as versões exatas dos pacotes instalados
    ├── scripts/
    │   └── extract_api.py                  # Script Python de ingestão (Extrai da API e carrega na Bronze)
    ├── .env.example                        # Template das variáveis de ambiente (sem dados sensíveis)
    ├── .gitignore                          # Regras para evitar subir pastas temporárias e segredos
    ├── docker-compose.yaml                 # Orquestração dos containers (Airflow, Postgres, etc)
    ├── Dockerfile                          # Imagem customizada do Airflow com o ambiente virtual do dbt
    └── README.md                           # Documentação principal do projeto
```

## 5. Detalhando as tabelas mart  

| Tabela | Descrição | Granularidade |
|---|---|---|
|mart_birth_char|Distribuição percentual de personagens por era de nascimento|1 linha por era de nascimento (birth_char)|
mart_birth_death_status_char|Contagem de personagens cruzando a era de nascimento com o status de mortalidade do personagem|1 linha por combinação de (birth_char + death_status)|
|mart_birth_race_death_status|Contagem de personagens cruzando era de nascimento,raça e status de mortalidade do personagem|1 linha por (birth_char + race_char + death_status)|
|mart_gender_char|Distribuição percentual de personagens por gênero|1 linha por gênero (gender_char|
|mart_movie|Tabela analítica com KPIs dos filmes. Inclui formatação de duração, rankings comparativos dentro de cada trilogia (tempo, orçamento, bilheteria), participação percentual no orçamento/bilheteria da trilogia e taxa de conversão de indicações em vitórias no Oscar|1 linha por filme (movie_key)|
|mart_quote_birth_char|Distribuição percentual de diálogos nos filmes por era de nascimento dos personagens|1 linha por gênero (gender_char)|
|mart_quote_char_movie|Contagem de diálogos dos personagens cruzando nome do personagem e filme|1 linha por (name_char + name_movie)|
|mart_quote_char|Contagem de diálogos dos personagens nos filmes|1 linha por nome do personagem (name_char)|
|mart_quote_gender_char|Distribuição percentual dos diálogos nos filmes por gênero do personagem|1 linha por gênero (gender_char)|
|mart_quote_movie|Distribuição percentual de diálogos por filme|1 linha por filme (name_movie)|
|mart_quote_race_char|Contagem de diálogos dos filmes por raça do personagem|1 linha por raça (race_char)|
|mart_race_char|Análise demográfica por raça. Inclui volumetria de personagens, representatividade global e o detalhamento do status de mortalidade (vivos, mortos e desconhecidos) por raça|1 linha por raça (race_char)|
|mart_race_gender_char|Distribuição percentual dos personagens cruzando as variáveis de raça e gênero|1 linha por (race_char + gender_char)|
|mart_realm_char|Contagem de personagens por reino ao qual pertencem|1 linha por reino (realm_char)|
|mart_trilogy_movies|Visão consolidada por trilogia. Agrega tempo total de exibição, orçamento, bilheteria, prêmios e média de avaliação da crítica. Ideal para comparar o desempenho macro das franquias|1 linha por trilogia (trilogy_name)|
## 6. Como executar o projeto 

Pré-requisitos: [Docker Desktop](https://docs.docker.com/) e uma conta na [The One API](https://the-one-api.dev/) para obter o API Token

### Passo a Passo

#### A. Clonar o repositório

```bash
git clone https://github.com/alekaloupis/tolkien_data_pipeline.git
```

#### B. Configurar as variáveis de ambiente

```bash
cd tolkien_data_pipeline
```

```bash
cd database_tolkien
```

##### Para ambiente Linux: 

```bash
cp .env.example .env
```

##### Para ambiente Windows: 

```bash
copy .env.example .env 
```

Abra o arquivo .env e insira seu token da API e as credenciais do banco de dados.

É necessário também gerar uma chave para a variável de ambiente AIRFLOW__WEBSERVER__SECRET_KEY. Para isto podemos utilizar o seguinte código: 

```bash
python -c "import secrets; print(secrets.token_urlsafe(32))"
```


#### C. Subindo os containeres

```bash
docker compose up -d
```
Aguarde alguns instantes enquanto as imagens são construídas (incluindo a instalação do dbt em um ambiente virtual exclusivo) e o banco de dados é inicializado.

#### D. Inicializando o Airflow (Apenas na primeira execução)

Caso o banco de metadados do Airflow esteja sendo criado do zero, execute o comando de inicialização:

```bash
docker compose up airflow-init
```
Em algumas ocasiões, o serviço  ```airflow-webserver ``` pode não iniciar automaticamente junto com os outros containers devido a tempo de inicialização ou conflitos de porta. Se você tentar acessar http://localhost:8080 e a interface não carregar, force a inicialização do serviço com:

```bash
docker compose up airflow-webserver
```

#### E. Acessando o Airflow:

- Abra o navegador e acesse: http://localhost:8080

- Usuário: airflow

- Senha: airflow (ou a senha configurada no seu docker-compose.yaml)


#### F. Configurando a Conexão com o Banco de Dados (Crucial para o Cosmos):
   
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



> 💡 **Dica:** O `Host` deve ser o **nome do serviço** definido no `docker-compose.yml` (ex.: `postgres`), e **não** `localhost`, pois a conexão ocorre dentro da rede interna do Docker. A porta `5432` é a porta interna do container PostgreSQL — a porta exposta no host pode ser diferente (ex.: `5433`).

#### G. Executando o Pipeline:
   
Na interface do Airflow, localize a DAG ```tolkien_extract_and_transform``` e clique no botão de Play para iniciar o fluxo. Ela fará a extração e, ao final, disparará automaticamente a DAG ```tolkien_dbt_transformations ``` (gerenciada pelo Cosmos).

A integração do dbt com o Airflow através do Astronomer Cosmos permite a visualização do fluxo de transformação dos dados. Ao acessar a DAG ```tolkien_dbt_transformations ``` e clicar na Visualização em Grade (Graph View), é possível acompanhar visualmente todo o fluxo de transformação dos dados. 

O monitoramento detalhado e granular das tarefas executadas desde a ingestão até a disponibilização dos dados em formato analítico é uma das vantagens de utilizar esse recurso. Em caso de falha em alguma regra ou modelo específico, o profissional não precisaria executar toda a pipeline por completo. Ao contrário disso, a interface visual permite a identificação do erro ocorrido na tarefa específica através do acesso aos logs, garantindo ainda a possibilidade de reexecução individual da tarefa.

#### H. Visualização dos dados na interface do Dbeaver (opcional)

Por fim, caso deseje, o usuário poderá visualizar o banco de dados completo através da interface do [Dbeaver](https://dbeaver.io/), criando uma conexão nesse banco utilizando as credenciais definidas

Como o banco de dados está rodando dentro de um container Docker, a conexão a partir da sua máquina local (host) deve ser feita através da porta externa mapeada, e não da porta padrão.

As variáveis para conexão a serem utilizadas seriam: 

 
| Parâmetro | Valor |
|---|---|
| **Host** | `localhost` |
| **Porta** | `5433` |
| **Banco de dados** | O mesmo definido no seu `.env` |
| **Nome de usuário** | O mesmo definido no seu `.env` |
| **Senha** | O mesmo definido no seu `.env` |

## 7. Conclusão

A construção desse projeto proporcionou a aquisição de diversos conhecimentos tais como funcionamento de APIs, extração de dados, escrita de consultas SQL, arquiteturas de organização dos dados, testes, dentre outros. 

Em breve publicaremos na plataforma Medium alguns artigos detalhando toda a jornada desde o início até a conclusão desse projeto. 

Novos ajustes serão feitos neste projeto ao longo do tempo

Acompanhem!














