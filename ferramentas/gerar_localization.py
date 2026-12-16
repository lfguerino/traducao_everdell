"""
Gera o arquivo `localization` traduzido para PT-BR a partir do arquivo oficial do jogo.

O Everdell (versao 2.x) baixa o pacote de idiomas da internet e o guarda em cache em:
  %USERPROFILE%\\AppData\\LocalLow\\Unity\\Dire Wolf Digital_Everdell\\localization\\<hash>\\__data

Este script pega esse pacote oficial, substitui os textos de en_US (e pt_PT) pelos de
traducao/pt_BR.txt e grava o resultado em instalador/arquivos/localization.
Chaves que nao existirem em pt_BR.txt (ou cujos marcadores {0}, [name], <sprite> mudaram)
ficam em ingles e sao listadas no final, para traduzir depois.

Uso:
  pip install -r ferramentas/requirements.txt
  python ferramentas/gerar_localization.py [caminho_do___data_oficial]
"""
import glob
import os
import re
import sys

import UnityPy

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
TRADUCAO = os.path.join(RAIZ, "traducao", "pt_BR.txt")
SAIDA = os.path.join(RAIZ, "instalador", "arquivos", "localization")
FALTANDO = os.path.join(RAIZ, "traducao", "faltando.txt")
SLOTS = ("en_US", "pt_PT")  # o menu do jogo nao mostra Portugues, entao o en_US recebe a traducao

MARCADORES = re.compile(r"\{[^}]*\}|\[[^\]]*\]|<sprite[^>]*>|\\n")


def achar_cache():
    base = os.path.join(os.environ["USERPROFILE"], "AppData", "LocalLow", "Unity",
                        "Dire Wolf Digital_Everdell", "localization")
    candidatos = glob.glob(os.path.join(base, "*", "__data"))
    candidatos += glob.glob(os.path.join(base, "*", "__data.bak_original"))
    originais = [c for c in candidatos if c.endswith(".bak_original")]
    escolha = originais or candidatos
    if not escolha:
        sys.exit("Cache de idiomas nao encontrado. Abra o jogo uma vez e tente de novo.")
    return max(escolha, key=os.path.getmtime)


def texto(obj):
    s = obj.m_Script
    return s.decode("utf-8") if isinstance(s, bytes) else s


def ler_pares(conteudo):
    pares = {}
    for linha in conteudo.splitlines():
        if "=" in linha and not linha.startswith("#"):
            chave, valor = linha.split("=", 1)
            if valor.strip():
                pares[chave] = valor
    return pares


def main():
    origem = sys.argv[1] if len(sys.argv) > 1 else achar_cache()
    print("Arquivo oficial:", origem)
    with open(TRADUCAO, encoding="utf-8") as f:
        ptbr = ler_pares(f.read())

    env = UnityPy.load(origem)
    objs = {o.peek_name(): o for o in env.objects if o.type.name == "TextAsset"}
    ingles = texto(objs["en_US"].read())
    quebra = "\r\n" if "\r\n" in ingles else "\n"

    traduzidas, faltando, linhas = 0, [], []
    for linha in ingles.split(quebra):
        if "=" in linha and not linha.startswith("#"):
            chave, valor = linha.split("=", 1)
            novo = ptbr.get(chave)
            if novo is not None and sorted(MARCADORES.findall(novo)) == sorted(MARCADORES.findall(valor)):
                linha = chave + "=" + novo
                traduzidas += 1
            elif valor.strip():
                faltando.append(linha)
        linhas.append(linha)

    resultado = quebra.join(linhas)
    for nome in SLOTS:
        asset = objs[nome].read()
        asset.m_Script = resultado
        asset.save()
    for arquivo in env.file.files.values():
        arquivo._m_target_platform = 19  # StandaloneWindows64

    with open(SAIDA, "wb") as f:
        f.write(env.file.save(packer="lz4"))
    with open(FALTANDO, "w", encoding="utf-8", newline="\n") as f:
        f.write("\n".join(faltando) + ("\n" if faltando else ""))

    print(f"Traduzidas: {traduzidas} | Em ingles: {len(faltando)} (veja traducao/faltando.txt)")
    print("Gerado:", SAIDA)


if __name__ == "__main__":
    main()
