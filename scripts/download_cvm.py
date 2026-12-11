from pathlib import Path
import zipfile
import requests

BASE_DIARIO = "https://dados.cvm.gov.br/dados/FI/DOC/INF_DIARIO/DADOS"
URL_CADASTRO = "https://dados.cvm.gov.br/dados/FI/CAD/DADOS/registro_fundo_classe.zip"
PASTA_RAW = Path(__file__).resolve().parents[1] / "data" / "raw"

# Período a baixar (AAAAMM). Novembro fica de fora para testar a carga incremental depois.
MES_INICIO = "202606"
MES_FIM = "202610"


def gerar_meses(inicio, fim):
    ano, mes = int(inicio[:4]), int(inicio[4:])
    meses = []
    while f"{ano}{mes:02d}" <= fim:
        meses.append(f"{ano}{mes:02d}")
        mes += 1
        if mes > 12:
            mes = 1
            ano += 1
    return meses


def baixar(url, destino):
    if destino.exists():
        print(f"Já existe, pulando: {destino.name}")
        return
    print(f"Baixando: {destino.name}")
    resposta = requests.get(url, timeout=300)
    resposta.raise_for_status()
    destino.write_bytes(resposta.content)


def descompactar(arquivo_zip, pasta_destino):
    pasta_destino.mkdir(parents=True, exist_ok=True)
    with zipfile.ZipFile(arquivo_zip) as z:
        z.extractall(pasta_destino)
    print(f"Descompactado em: {pasta_destino.name}/")


def main():
    PASTA_RAW.mkdir(parents=True, exist_ok=True)

    for mes in gerar_meses(MES_INICIO, MES_FIM):
        nome = f"inf_diario_fi_{mes}.zip"
        baixar(f"{BASE_DIARIO}/{nome}", PASTA_RAW / nome)

    zip_cadastro = PASTA_RAW / "registro_fundo_classe.zip"
    baixar(URL_CADASTRO, zip_cadastro)
    descompactar(zip_cadastro, PASTA_RAW / "cadastro")

    print("Download concluído.")


if __name__ == "__main__":
    main()