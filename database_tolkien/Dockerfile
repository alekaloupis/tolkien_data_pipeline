FROM apache/airflow:2.8.1-python3.11

# 1. Muda para root para permitir a instalação de pacotes no sistema
USER root

# 2. Atualiza o pip e instala as dependências Python do projeto
# (O Airflow base já está instalado na imagem, não precisa reinstalar)
RUN pip install --upgrade pip
RUN pip install --no-cache-dir \
    astronomer-cosmos>=1.14.2 \
    apache-airflow-providers-postgres \
    requests \
    pandas

# 3. Cria um ambiente virtual (venv) exclusivo para o dbt
# Isso isola as dependências do dbt das dependências do Airflow
ENV PIP_USER=false
RUN python -m venv /opt/airflow/dbt_venv && \
    /opt/airflow/dbt_venv/bin/pip install --no-cache-dir dbt-core dbt-postgres

# 4. Copia o projeto dbt para dentro da imagem e instala os pacotes (dbt_utils)
# O --chown garante que o usuário airflow tenha permissão de leitura/escrita nesses arquivos
COPY --chown=airflow:root dbt_tolkien /opt/airflow/dbt_tolkien
RUN /opt/airflow/dbt_venv/bin/dbt deps --project-dir /opt/airflow/dbt_tolkien

# 5. Retorna para o usuário padrão do Airflow por questões de segurança
USER airflow

