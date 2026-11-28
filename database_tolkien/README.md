# Pipeline ELT completo para dados da API do universo Tolkien.

## Ainda em consrução

Esse projeto implementa uma pipeline de ELT (Extract - Load - Transform) completo dos dados da [The One API](https://the-one-api.dev/) do universo Tolkien.Toda infraestrutura é orquestrada via Docker, garantindo reprodutibilidade do projeto.

O fluxo é organizado pela ferramenta Apache Airflow, que inicia a pipeline executando um script python de extração dos dados da API. Em seguida os dados crus são carregados em um banco de dados Postgres SQL. Dentro do banco de dados são executadas transformações de acordo com a Arquitetura Medalhão (camadas bronze, prata e ouro) efetuadas pelo dbt, perfeitamente integrado ao Airflow através do Astronomer Cosmos. 

