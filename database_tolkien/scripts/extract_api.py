#Imports de modulos e bibliotecas
import os
import logging
import pandas as pd
import requests
from sqlalchemy import create_engine
from datetime import datetime, timezone

#Setando as configuracoes de logging e logger
logging.basicConfig(level = logging.INFO)
logger = logging.getLogger(__name__)

#Obtendo as variaveis de ambiente
DB_USER = os.getenv("POSTGRES_USER")
DB_PASS = os.getenv("POSTGRES_PASSWORD")
DB_HOST = os.getenv("DBT_HOST", "postgres")
DB_NAME = os.getenv("POSTGRES_DB")
API_TOKEN = os.getenv("API_TOKEN")

#Estabelecendo a URL de conexao com o banco de dados
DATABASE_URL = f"postgresql://{DB_USER}:{DB_PASS}@{DB_HOST}:5432/{DB_NAME}?client_encoding=utf8"

#Criando a Engine
def get_engine():
    return create_engine(DATABASE_URL)

#Funcao para extrair os endpoints movie e character da API
def extract_load(endpoint, table_name):
    url = f'https://the-one-api.dev/v2/{endpoint}' 
    headers = {"Authorization": f"Bearer {API_TOKEN}"}
    logger.info(f"Extraindo {endpoint}...")
    response = requests.get(url=url, headers=headers) 
    if response.status_code == 200:
        df = pd.DataFrame(response.json()['docs'])
        df["_loaded_at"] = datetime.now(timezone.utc)
        with get_engine().connect() as conn:
            df.to_sql(name=table_name, con=conn, if_exists="replace", index=False)   
            
        logger.info(f"Tabela {table_name} carregada!")
    else:
        logger.error(f"Erro {endpoint}: {response.status_code}")

#Funcao para extrair o endpoint quotes da API        
def extract_quotes():
    ids_filmes = ['5cd95395de30eff6ebccde5c', '5cd95395de30eff6ebccde5b', '5cd95395de30eff6ebccde5d']
    _ids, dialogs, movies, characters, ids = [], [], [], [], []
    
    for id_filme in ids_filmes:        
        url = f'https://the-one-api.dev/v2/movie/{id_filme}/quote'
        headers = {"Authorization": f"Bearer {API_TOKEN}"}
        response = requests.get(url=url, headers=headers) 
        if response.status_code == 200:
            for dado in response.json()['docs']:    
                _ids.append(dado['_id'])
                dialogs.append(dado['dialog'])
                movies.append(dado['movie'])
                characters.append(dado['character'])
                ids.append(dado['id'])
        else:
             logger.error(f"Erro ao buscar quotes do filme {id_filme}: {response.status_code}")                   
                
    df = pd.DataFrame({"_id": _ids, "dialog": dialogs, "movie": movies, "characters": characters, "ids": ids})      
    df["_loaded_at"] = datetime.now(timezone.utc)
              
    #Abrindo a conexao com o banco de dados, enviando os dados e, por fim, fechando a conexao..
    with get_engine().connect() as conn:
        df.to_sql(name="raw_quote", con=conn, if_exists="replace", index=False) 
           
    
    logger.info(f"Tabela raw_quote carregada")        

#Inicializacao do codigo!    
if __name__ == "__main__":
    extract_load("character", "raw_char")
    extract_load("movie", "raw_movies")
    extract_quotes()
    logger.info("Pipeline de extração finalizado!")      