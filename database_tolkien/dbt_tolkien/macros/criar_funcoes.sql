/*. Macro que exeucta as funcoes de tratatamento de dados da tabela raw_char*/
{% macro criar_funcoes_tratamento() %}
/*1. FUNCAO PARA TRATAR OS VALORS DA COLUNA RACA*/

{% call statement('criar_tratamento_coluna_raca', fetch_result=False) %}
create or replace function tratamento_coluna_raca(texto text)
returns TEXT as $$
	   declare 
	   novo_texto text = texto; 
	   begin 
	        novo_texto := regexp_replace(texto,'HUMAN', 'MEN');
            novo_texto := regexp_replace(novo_texto, '^EAGLE(S)?$','EAGLE');
			novo_texto := regexp_replace(novo_texto, '^GREATE EAGLE.*$','EAGLE');
			novo_texto := regexp_replace(novo_texto, 'HALF-ELVEN', 'HALF ELVEN');
            novo_texto := regexp_replace (novo_texto,'^DWAR.*$', 'DWARF');
            novo_texto := regexp_replace (novo_texto, '^HOBBIT(S)?$', 'HOBBIT');
			novo_texto := regexp_replace (novo_texto, '^(BLACK|URUK).*$', 'URUK-HAI');
	        novo_texto := regexp_replace(novo_texto, '^(GOBLIN|ORC).*$', 'ORC');
            novo_texto := regexp_replace (novo_texto, '^DRAGON(S)?$', 'DRAGON');
            novo_texto := regexp_replace (novo_texto, '^EL.*$', 'ELF'); 			 
			novo_texto := regexp_replace (novo_texto, 'ENT(S)?$', 'ENT');
            novo_texto := regexp_replace (novo_texto, '^(MEN,WRAITH|WRAITH)', 'WRAITH');
            novo_texto := regexp_replace (novo_texto, 'URULÓKI', 'URULOKI'); 
			novo_texto := regexp_replace (novo_texto, '^(MAIAR,BALROGS|BALROG).*$', 'BALROG');
       return novo_texto;
	   end;
$$ LANGUAGE plpgsql;
{% endcall %}	


/*2. FUNCAO PARA TRATAR OS VALORES DA COLUNA BIRTH*/ 


{% call statement('criar_tratamento_coluna_birth', fetch_result=False) %}
create or replace function tratamento_coluna_birth(texto TEXT)
returns TEXT as $$
        declare
        novo_texto text = texto; 
        begin 
			novo_texto := regexp_replace (texto,'^.*MELKOR$', 'UNKNOWN');
			novo_texto := regexp_replace (novo_texto, 'UNKNOWN', 'UNKNOWN');
			novo_texto := regexp_replace (novo_texto, '^.*3019$', 'UNKNOWN');	
			novo_texto := regexp_replace(novo_texto, '^SOMETIME DURING.*$', 'UNKNOWN');	
	        novo_texto := regexp_replace(novo_texto,'^YEARS.*', 'YEARS OF THE TREES'); 
			novo_texto := regexp_replace(novo_texto, '^.*TREES$', 'YEARS OF THE TREES'); 
			novo_texto := regexp_replace(novo_texto, '^YT.*', 'YEARS OF THE TREES');  
			novo_texto := regexp_replace(novo_texto, '.*YT$', 'YEARS OF THE TREES');    
			novo_texto := regexp_replace(novo_texto, '.*VALINOR$', 'YEARS OF THE TREES');
			novo_texto := regexp_replace(novo_texto, '^.*FIRSTBORN$', 'YEARS OF THE TREES');
			novo_texto := regexp_replace(novo_texto, '^FO.*', 'FOURTH AGE');			
			novo_texto := regexp_replace(novo_texto, '^.*FOURTH AGE$', 'FOURTH AGE');
			novo_texto := regexp_replace (novo_texto, '^.*FIRST AGE$', 'FIRST AGE');
			novo_texto := regexp_replace(novo_texto, 'FIRST AGE.*', 'FIRST AGE');
			novo_texto := regexp_replace(novo_texto, '^F.A.*', 'FIRST AGE');
			novo_texto := regexp_replace(novo_texto, '^FA.*','FIRST AGE');
			novo_texto := regexp_replace(novo_texto, '^.*FA$', 'FIRST AGE');
			novo_texto := regexp_replace(novo_texto, '^.*FA [0-9]{1,4}$', 'FIRST AGE');
			novo_texto := regexp_replace (novo_texto, '^.*ANGBAND$', 'FIRST AGE');
			novo_texto := regexp_replace(novo_texto, '^THIRD AGE.*', 'THIRD AGE'); 
			novo_texto := regexp_replace(novo_texto, '^.*THIRD AGE$', 'THIRD AGE');
			novo_texto := regexp_replace (novo_texto, '^TA.*$', 'THIRD AGE');
			novo_texto := regexp_replace(novo_texto, '^.*,TA [0-9]{1,4}$', 'THIRD AGE');
			novo_texto := regexp_replace(novo_texto, '^SR.*$', 'THIRD AGE');
			novo_texto := regexp_replace(novo_texto, '^.*FIVE ARMIES$', 'THIRD AGE');
			novo_texto := regexp_replace(novo_texto, '^.*T.A. [0-9]{4}$', 'THIRD AGE');
			novo_texto := regexp_replace(novo_texto, 'APRIL 6 ,2980|MARCH 1 ,2931|MARCH 253021', 'THIRD AGE');
			novo_texto := regexp_replace(novo_texto, '^SECOND AGE.*$', 'SECOND AGE');
			novo_texto := regexp_replace(novo_texto, '^.*SECOND AGE$', 'SECOND AGE');
			novo_texto := regexp_replace(novo_texto, '^SA.*$', 'SECOND AGE');
			novo_texto := regexp_replace(novo_texto, '^.*SA [0-9]{1,4}$', 'SECOND AGE');
			novo_texto := regexp_replace(novo_texto, '^.*ARDA$', 'BEFORE THE CREATION OF ARDA');				
			return novo_texto;
	   end;
$$ LANGUAGE plpgsql;
{% endcall %}	

/*3. FUNCAO PARA TRATAR OS VALORES DA COLUNA GENDER*/ 


{% call statement('criar_tratamento_coluna_gender', fetch_result=False) %}
create or replace function tratamento_coluna_gender(texto TEXT)
returns TEXT as $$
        declare
        novo_texto text = texto; 
        begin 
	        novo_texto := regexp_replace(texto,'^MALE.*$|^MALE.*$', 'MALE');
			novo_texto := regexp_replace (novo_texto, '^.*LIKELY MALE$', 'MALE');
			return novo_texto;
	   end;
$$ LANGUAGE plpgsql;
{% endcall %}	

/*4. FUNCAO PARA TRATAR OS VALORES DA COLUNA DEATH*/ 

{% call statement('criar_tratamento_coluna_death', fetch_result=False) %}
create or replace function tratamento_coluna_death(texto TEXT) 
returns TEXT as $$
	    declare
	    novo_texto text = texto; 
		begin 
			novo_texto := regexp_replace(texto, '^STILL ALIVE.*|^STILL ALIVE.*$', 'STILL ALIVE');
			novo_texto := regexp_replace(novo_texto, '^.*ALIVE$', 'STILL ALIVE');
			novo_texto := regexp_replace(novo_texto, '^.*SAILED WEST', 'STILL ALIVE');
			novo_texto := regexp_replace(novo_texto, '^.*DEPARTED TO ,AMAN$', 'STILL ALIVE');
			novo_texto := regexp_replace(novo_texto, '^SAILED WEST.*', 'STILL ALIVE');
			novo_texto := regexp_replace(novo_texto, '^.*IMMORTAL$', 'STILL ALIVE');
			novo_texto := regexp_replace(novo_texto, 'IMMORTAL', 'STILL ALIVE');
			novo_texto := regexp_replace (novo_texto, '^DID NOT DIE.*', 'STILL ALIVE');
			novo_texto := regexp_replace (novo_texto, '^NONE; SAILED INTO THE WEST.*', 'STILL ALIVE');
			novo_texto := regexp_replace(novo_texto, '^.*UNKNOWN$', 'UNKNOWN');		
			novo_texto := regexp_replace(novo_texto, '^UNKNOWN\s*\(.*\)$','UNKNOWN');
			novo_texto := regexp_replace(novo_texto, '^YT.*$', 'YEARS OF THE TREES');	
			novo_texto := regexp_replace(novo_texto, '^FA.*', 'FIRST AGE');
			novo_texto := regexp_replace(novo_texto, '^.*FA$', 'FIRST AGE');
			novo_texto := regexp_replace(novo_texto, '^.*FA [0-9]{1,3}$', 'FIRST AGE');
			novo_texto := regexp_replace(novo_texto, '^FIRST AGE.*', 'FIRST AGE');
			novo_texto := regexp_replace(novo_texto, '^.*FIRST AGE$', 'FIRST AGE');
			novo_texto := regexp_replace(novo_texto, 'EARLY SECOND AGE ', 'SECOND AGE');
			novo_texto := regexp_replace(novo_texto, '^SA.*', 'SECOND AGE');	
			novo_texto := regexp_replace(novo_texto, '^.*SA [0-9]{1,4}$', 'SECOND AGE');
			novo_texto := regexp_replace(novo_texto, '^.*SECOND AGE$', 'SECOND AGE');
			novo_texto := regexp_replace(novo_texto, 'BEFORE THE ,WAR OF THE RING', 'THIRD AGE');
			novo_texto := regexp_replace(novo_texto, '^SR.*$', 'THIRD AGE');
			novo_texto := regexp_replace(novo_texto, '^BETWEEN SR.*', 'THIRD AGE');
			novo_texto := regexp_replace(novo_texto, '^.*THIRD AGE$', 'THIRD AGE');
			novo_texto := regexp_replace(novo_texto, '^TA.*', 'THIRD AGE');
			novo_texto := regexp_replace(novo_texto, '^.*TA [0-9]{1,4}$', 'THIRD AGE');
			novo_texto := regexp_replace(novo_texto, '^.*MORDOR$', 'THIRD AGE');
			novo_texto := regexp_replace(novo_texto, '^.*3019$', 'THIRD AGE');
			novo_texto := regexp_replace(novo_texto, '^MARCH [0-9]{1,4}, 3019.*', 'THIRD AGE');	
			novo_texto := regexp_replace(novo_texto, '^MARCH [0-9]{1,4} ,3019.*', 'THIRD AGE');	
			novo_texto := regexp_replace(novo_texto, '^.*LAST ALLIANCE$', 'THIRD AGE');
			novo_texto := regexp_replace(novo_texto, '^APRIL 15 ,2510|^JULY ,2941|^NOVEMBER 102994|^JULY 13 ,1944', 'THIRD AGE');
			novo_texto := regexp_replace(novo_texto, '^.*FOURTH AGE$','FOURTH AGE');
			novo_texto := regexp_replace(novo_texto, 'BEFORE THE, WAR OF THE RING', 'FOURTH AGE');
			novo_texto := regexp_replace(novo_texto, 'FEBRUARY 26 ,82', 'FOURTH AGE');
			novo_texto := regexp_replace(novo_texto, '^FOURTH.*$', 'FOURTH AGE');
			novo_texto := regexp_replace(novo_texto, '^FO.*$', 'FOURTH AGE');
			novo_texto := regexp_replace(novo_texto, '^.*FO [0-9]{1,4}$', 'FOURTH AGE');						
			return novo_texto;
		end;
$$ LANGUAGE plpgsql;
{% endcall %}	




/*5. FUNCAO PARA TRATAR OS VALORES DA COLUNA HAIR*/

{% call statement('criar_tratamento_coluna_hair', fetch_result=False) %}
create or replace function tratamento_coluna_hair(texto text)
returns TEXT as $$
	   declare 
	   novo_texto text = texto; 
	   begin 
			novo_texto := regexp_replace(texto, '^AUB.*$', 'RED');
	        novo_texto := regexp_replace(novo_texto,'^.*BLACK.*$', 'BLACK');
            novo_texto := regexp_replace(novo_texto,'BLACK', 'BLACK');	
			novo_texto := regexp_replace(novo_texto, '^BLON.*$','BLONDE');	
			novo_texto := regexp_replace(novo_texto, '^.*BLONDE$','BLONDE');
			novo_texto := regexp_replace(novo_texto, '^.*, BLON.*$', 'BLONDE');
			novo_texto := regexp_replace(novo_texto, '^.*BLOND$', 'BLONDE');
			novo_texto := regexp_replace(novo_texto, '^.*BROWN$','BROWN');
			novo_texto := regexp_replace(novo_texto, '^(LIGHT|REDDISH)( BROWN).*$','BROWN');
			novo_texto := regexp_replace(novo_texto, '^BROWN.*$', 'BROWN');
			novo_texto := regexp_replace(novo_texto, '^DARK B.*$','BROWN');
			novo_texto := regexp_replace(novo_texto, '^GING.*$','GINGER');
			novo_texto := regexp_replace(novo_texto, '^POSSIBLY D.*$', 'DARK');
			novo_texto := regexp_replace(novo_texto, '(POSSIBLY|ALMOST|PALE)( GOLD.*$)', 'GOLDEN');
			novo_texto := regexp_replace(novo_texto, '^GOLDEN.*$', 'GOLDEN');
			novo_texto := regexp_replace(novo_texto, '^PROBABLY G.*$', 'GOLDEN');
			novo_texto := regexp_replace(novo_texto, '^GRA.*$', 'GRAY');
			novo_texto := regexp_replace(novo_texto, 'BECAME GREY.*$', 'GRAY');
			novo_texto := regexp_replace(novo_texto, '^GREY.*$', 'GRAY');
			novo_texto := regexp_replace(novo_texto, '^(DARK, )(THEN|GREY|LATER)(.*$)', 'DARK');
			novo_texto := regexp_replace(novo_texto, '^LEAF.*$','LEAFY');	
			novo_texto := regexp_replace(novo_texto, '^(DARK R|MANE OF RED|RED)(.*$)', 'RED');	
			novo_texto := regexp_replace(novo_texto, '^POSSIBLY S.*$', 'SILVER');
			novo_texto := regexp_replace(novo_texto, '^SILV.*$', 'SILVER');		
			novo_texto := regexp_replace(novo_texto, '(WHITE|VARIES, W|WHIT)(.*$)', 'WHITE');	
			novo_texto := regexp_replace(novo_texto, 'YELLOW', 'YELLOW');	
			novo_texto := regexp_replace(novo_texto, 'DARK.*$', 'DARK');
			novo_texto := regexp_replace(novo_texto, 'BLAC.*$', 'BLACK');
			novo_texto := regexp_replace(novo_texto, '^RAV.*$', 'BLACK');
			novo_texto := regexp_replace(novo_texto, '^SAND.*$', 'BROWN');	
			novo_texto := regexp_replace(novo_texto, 'FAIR', 'GOLDEN');
			novo_texto := regexp_replace(novo_texto, '^STAR.*$', 'STAR-LIKE');
       return novo_texto;
	   end;
$$ LANGUAGE plpgsql;
{% endcall %}	


/*6. FUNCAO PARA TRATAR A COLUNA REALM*/

{% call statement('criar_tratamento_coluna_realm', fetch_result=False) %}
create or replace function tratamento_coluna_realm(texto text)
returns TEXT as $$
	   declare 
	   novo_texto text = texto; 
	   begin 
	        novo_texto := regexp_replace(texto,',', ' -> ', 'g');            
       return novo_texto;
	   end;
$$ LANGUAGE plpgsql;
{% endcall %}	


/*7. FUNCAO PARA TRATAR A COLUNA SPOUSE*/

{% call statement('criar_tratamento_coluna_spouse', fetch_result=False) %}
create or replace function tratamento_coluna_spouse(texto text)
returns TEXT as $$
declare 
    novo_texto text = texto; 
    texto_original text = texto;  -- Guarda o original para comparar
begin 
    -- Se for NULL, retorna NULL (não trata)
    IF texto IS NULL THEN
        RETURN 'UNKNOWN';
    END IF;    
    -- Seus tratamentos originais (preservados)
    novo_texto := regexp_replace(texto,'^.*(never married|remained unmarried)(.|)$', 'NOT MARRIED');
	novo_texto := regexp_replace(novo_texto, '^None, betr.*$', 'NOT MARRIED');
	novo_texto := regexp_replace(novo_texto, '^none$', 'NOT MARRIED');
	novo_texto := regexp_replace(novo_texto, '(^Presumably |Possibly |Most likely )(none$)', 'NOT MARRIED');
	novo_texto := regexp_replace(novo_texto, '^None kn.*$','UNKNOWN');  
	novo_texto := regexp_replace(novo_texto, '^.*(none)$', 'UNKNOWN');      
	novo_texto := regexp_replace(novo_texto, '^Unknown.*$','UNKNOWN', 'i');  
	novo_texto := regexp_replace(novo_texto, '^.*(unknown whether).*$','UNKNOWN');
	novo_texto := regexp_replace (novo_texto, '(^Unnamed |^Possible unnamed )(w|h).*$','MARRIED(NAME UNKNOWN)', 'i');
    
    -- Se o texto NÃO foi modificado (não contemplado) e NÃO é NULL
  IF novo_texto = 'NOT MARRIED' THEN
        -- Caso 1: Foi modificado para NOT MARRIED
        RETURN 'NOT MARRIED';
    ELSIF novo_texto = texto_original THEN
        -- Caso 2: Não foi modificado (não contemplado)
        RETURN 'MARRIED(WELL-KNOWN NAME)';
    ELSE
        -- Caso 3: Foi modificado para outra coisa (UNKNOWN, MARRIED(NAME UNKNOWN))
        RETURN novo_texto;
    END IF;    
end;
$$ LANGUAGE plpgsql;
{% endcall %}

{% endmacro %}   