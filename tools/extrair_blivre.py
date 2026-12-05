"""Extrai versículos dos arquivos-fonte da BLIVRE (tag 2018.2.0, textos/f4/tr).

Uso:
  git clone --branch 2018.2.0 https://github.com/blivre/BibliaLivre
  python tools/extrair_blivre.py BibliaLivre/textos/f4/tr

Lê tools/selecao.json e grava assets/verses.json.
"""
import json
import pathlib
import re
import sys

ROOT = pathlib.Path(__file__).resolve().parent.parent


def limpar(texto):
    # Notas de rodapé, referências e títulos de salmos não fazem parte do versículo.
    for marca in ("fn", "ref", "psalm-title"):
        texto = re.sub(rf"\\{marca}\b.*?\\\*{marca}\b", "", texto, flags=re.S)
    # Palavras acrescentadas pela tradução ficam no texto, sem a marcação.
    texto = re.sub(r"\\\*?added\b", "", texto)
    if "\\" in texto:
        raise ValueError(f"Marcação não tratada: {texto!r}")
    texto = re.sub(r"\s+", " ", texto).strip()
    return re.sub(r" ([,.;:!?])", r"\1", texto)


def carregar(pasta):
    versos = {}
    for arquivo in pathlib.Path(pasta).glob("*.txt"):
        partes = re.split(r"\\v (\S+)", arquivo.read_text(encoding="utf-8-sig"))
        for chave, corpo in zip(partes[1::2], partes[2::2]):
            versos[chave] = corpo
    return versos


def main():
    versos = carregar(sys.argv[1])
    selecao = json.loads((ROOT / "tools/selecao.json").read_text(encoding="utf-8"))
    saida = []
    for dia, item in enumerate(selecao, start=1):
        saida.append({
            "id": item["id"],
            "reference": item["reference"],
            "text": limpar(versos[item["key"]]),
            "reflection": item["reflection"],
            "reflection_extended": "",
            "periods": item["periods"],
            "themes": item["themes"],
            "day_of_year": dia,
        })
    destino = ROOT / "assets/verses.json"
    destino.write_text(json.dumps(saida, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    print(f"{len(saida)} versículos gravados em {destino}")


if __name__ == "__main__":
    main()
