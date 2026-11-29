# Pipeline ELT completo para dados da API do universo Tolkien.

## Ainda em construção

## 1. Sobre o projeto

Esse projeto implementa uma pipeline de ELT (Extract - Load - Transform) completo dos dados da [The One API](https://the-one-api.dev/) do universo Tolkien.Toda infraestrutura é orquestrada via Docker, garantindo reprodutibilidade do projeto.

O fluxo é organizado pela ferramenta Apache Airflow, que inicia a pipeline executando um script python de extração dos dados da API. Em seguida os dados crus são carregados em um banco de dados Postgres SQL. Dentro do banco de dados são executadas transformações de acordo com a Arquitetura Medalhão (camadas bronze, prata e ouro) efetuadas pelo dbt, perfeitamente integrado ao Airflow através do Astronomer Cosmos. 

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

Destacamos abaixo a responsabilidade de cada uma das camadas 

. 



