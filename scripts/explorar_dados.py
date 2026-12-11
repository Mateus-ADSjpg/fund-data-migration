from pathlib import Path
import contextlib
import pandas as pd

PASTA_RAW = Path(__file__).resolve().parents[1] / "data" / "raw"
SAIDA = Path(__file__).resolve().parents[1] / "docs" / "exploracao.txt"


def ler(caminho):
    try:
        return pd.read_csv(caminho, sep=";", encoding="utf-8", dtype=str), "utf-8"
    except UnicodeDecodeError:
        return pd.read_csv(caminho, sep=";", encoding="latin1", dtype=str), "latin1"


def resumo(caminho):
    df, encoding = ler(caminho)
    print("=" * 70)
    print(f"{caminho.name}  |  encoding: {encoding}")
    print(f"Linhas: {len(df):,}  |  Colunas: {df.shape[1]}")

    print("\n% de valores vazios por coluna:")
    print((df.isna().mean() * 100).round(1).to_string())

    for coluna in df.columns:
        if coluna.startswith("CNPJ") or coluna.startswith("ID_"):
            print(f"\nValores distintos em {coluna}: {df[coluna].nunique():,}")
        if coluna.startswith("DT_"):
            print(f"{coluna}: de {df[coluna].min()} até {df[coluna].max()}")

    print("\nExemplo de 3 linhas:")
    print(df.head(3).T.to_string())
    print()


def main():
    resumo(PASTA_RAW / "inf_diario_fi_202610.zip")
    for nome in ["registro_fundo.csv", "registro_classe.csv", "registro_subclasse.csv"]:
        resumo(PASTA_RAW / "cadastro" / nome)


if __name__ == "__main__":
    with open(SAIDA, "w", encoding="utf-8") as arquivo, contextlib.redirect_stdout(arquivo):
        main()
    print(f"Resultado salvo em {SAIDA}")