from pathlib import Path
import os
import zipfile
import psycopg2
from dotenv import load_dotenv

RAIZ = Path(__file__).resolve().parents[1]
PASTA_RAW = RAIZ / "data" / "raw"
load_dotenv(RAIZ / ".env")

# QUOTE E'\b' desliga as aspas: os CSVs da CVM não usam aspas,
# e um nome de fundo com " no meio quebraria a carga
COPY_SQL = """
    COPY {tabela} FROM STDIN
    WITH (FORMAT csv, HEADER true, DELIMITER ';', QUOTE E'\\b', ENCODING '{encoding}')
"""

CADASTROS = {
    "dw.tb_cad_fundo": "registro_fundo.csv",
    "dw.tb_cad_classe": "registro_classe.csv",
    "dw.tb_cad_subclasse": "registro_subclasse.csv",
}


def conectar():
    return psycopg2.connect(
        host=os.getenv("PG_HOST"),
        port=os.getenv("PG_PORT"),
        dbname=os.getenv("PG_DB"),
        user=os.getenv("PG_USER"),
        password=os.getenv("PG_PASSWORD"),
    )


def copiar(cursor, tabela, arquivo, encoding):
    cursor.copy_expert(COPY_SQL.format(tabela=tabela, encoding=encoding), arquivo)


def carregar_informes(cursor):
    cursor.execute("TRUNCATE dw.tb_inf_diario")
    for caminho_zip in sorted(PASTA_RAW.glob("inf_diario_fi_*.zip")):
        with zipfile.ZipFile(caminho_zip) as z:
            nome_csv = z.namelist()[0]
            with z.open(nome_csv) as arquivo:
                copiar(cursor, "dw.tb_inf_diario", arquivo, "UTF8")
        print(f"Carregado: {caminho_zip.name}")


def carregar_cadastros(cursor):
    for tabela, nome in CADASTROS.items():
        cursor.execute(f"TRUNCATE {tabela}")
        with open(PASTA_RAW / "cadastro" / nome, "rb") as arquivo:
            copiar(cursor, tabela, arquivo, "LATIN1")
        print(f"Carregado: {nome}")


def main():
    with conectar() as conexao:
        with conexao.cursor() as cursor:
            carregar_informes(cursor)
            carregar_cadastros(cursor)
    print("Carga do legado concluída.")


if __name__ == "__main__":
    main()