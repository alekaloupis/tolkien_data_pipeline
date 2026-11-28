FROM apache/airflow:2.8.1-python3.11

# 1. Mude para root para ter permissão de escrita no sistema
USER airflow

# 2. Instale os pacotes Python do Airflow (estavam como airflow, mas root funciona)
RUN pip install --upgrade pip
RUN pip install --no-cache-dir \
    apache-airflow==${AIRFLOW_VERSION} \
    astronomer-cosmos>=1.14.2 \
    apache-airflow-providers-postgres \
    requests \
    pandas

 

# 3. Crie o venv do dbt explicitamente na pasta do Airflow Home
ENV PIP_USER=false
RUN python -m venv /opt/airflow/dbt_venv && \
    /opt/airflow/dbt_venv/bin/pip install --no-cache-dir dbt-core dbt-postgres

# 4. NOVO: Copie o projeto dbt e instale as dependências (dbt_utils)
# O Docker Compose monta a pasta local em /opt/airflow/dbt_tolkien durante a execução.
# Para o build, precisamos copiar o arquivo packages.yml para a imagem.
COPY --chown=airflow:root dbt_tolkien /opt/airflow/dbt_tolkien
RUN /opt/airflow/dbt_venv/bin/dbt deps --project-dir /opt/airflow/dbt_tolkien

# 5. Volte para o usuário airflow no final do arquivo.
USER airflow