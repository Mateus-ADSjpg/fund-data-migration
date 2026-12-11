from pathlib import Path
from datetime import datetime, timezone
import gzip
import hashlib
import json
import os
import psycopg2
from dotenv import load_dotenv

RAIZ = Path(__file__).resolve().parents[1]
PASTA_LANDING = RAIZ / "data" / "landing"
load_dotenv(RAIZ / ".env")

TABELAS_CADASTRO = ["tb_cad_fundo", "tb_cad_classe", "tb_cad_subclasse"]
TABELAS_RELATORIO = [
    "tb_rpt_resumo_diario",
    "tb_rpt_captacao_mensal",
    "tb_rpt_rentabilidade_mensal",
    "tb_rpt_pl_gestor",
    "tb_rpt_ranking_fundos",
]


def conectar():
    return psycopg2.connect(
        host=os.getenv("PG_HOST"),
        port=os.getenv("PG_PORT"),
        dbname=os.getenv("PG_DB"),
        user=os.getenv("PG_USER"),
        password=os.getenv("PG_PASSWORD"),
    )


def calcular_hash(caminho):
    h = hashlib.sha256()
    with open(caminho, "rb") as arquivo:
        for bloco in iter(lambda: arquivo.read(1024 * 1024), b""):
            h.update(bloco)
    return h.hexdigest()


def exportar(cursor, consulta, destino):
    destino.parent.mkdir(parents=True, exist_ok=True)

    cursor.execute(f"SELECT COUNT(*) FROM ({consulta}) t")
    linhas = cursor.fetchone()[0]

    copy_sql = f"COPY ({consulta}) TO STDOUT WITH (FORMAT csv, HEADER true, DELIMITER ';')"
    with gzip.open(destino, "wb") as arquivo:
        cursor.copy_expert(copy_sql, arquivo)

    print(f"Exportado: {destino.relative_to(PASTA_LANDING)} ({linhas:,} linhas)")
    return {
        "arquivo": destino.relative_to(PASTA_LANDING).as_posix(),
        "linhas": linhas,
        "sha256": calcular_hash(destino),
    }


def main():
    manifesto = {
        "extraido_em": datetime.now(timezone.utc).isoformat(),
        "origem": "legacy_funds (PostgreSQL)",
        "arquivos": [],
    }

    with conectar() as conexao:
        with conexao.cursor() as cursor:
            # Informe diário: um arquivo por mês
            cursor.execute("SELECT DISTINCT TO_CHAR(dt_comptc, 'YYYYMM') FROM dw.tb_inf_diario ORDER BY 1")
            meses = [linha[0] for linha in cursor.fetchall()]
            for mes in meses:
                consulta = f"SELECT * FROM dw.tb_inf_diario WHERE TO_CHAR(dt_comptc, 'YYYYMM') = '{mes}'"
                destino = PASTA_LANDING / "inf_diario" / f"inf_diario_{mes}.csv.gz"
                manifesto["arquivos"].append(exportar(cursor, consulta, destino))

            # Cadastros
            for tabela in TABELAS_CADASTRO:
                destino = PASTA_LANDING / "cadastro" / f"{tabela}.csv.gz"
                manifesto["arquivos"].append(exportar(cursor, f"SELECT * FROM dw.{tabela}", destino))

            # Relatórios do legado (gabarito da reconciliação)
            for tabela in TABELAS_RELATORIO:
                destino = PASTA_LANDING / "relatorios_legado" / f"{tabela}.csv.gz"
                manifesto["arquivos"].append(exportar(cursor, f"SELECT * FROM dw.{tabela}", destino))

    caminho_manifesto = PASTA_LANDING / "manifesto.json"
    caminho_manifesto.write_text(json.dumps(manifesto, indent=2, ensure_ascii=False), encoding="utf-8")
    print(f"Manifesto salvo em {caminho_manifesto.relative_to(RAIZ)}")


if __name__ == "__main__":
    main()