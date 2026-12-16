# Tradução PT-BR para Everdell (Steam)

Tradução não oficial, feita por fãs, do jogo digital **Everdell** para o português do Brasil.

- **Versão do jogo suportada:** 2.0.3.1068 (Steam, Windows)
- **Textos traduzidos:** 1988 de 1988 (jogo base, Bellfaire, Glimmergold, tutoriais, regras e interface)

## Instalação (recomendado)

1. Abra o Everdell uma vez até o menu principal e feche o jogo.
2. Baixe o instalador `TraducaoEverdell-PTBR-vX.Y.Z-Instalador.exe` na página de [Releases](https://github.com/lfguerino/traducao_everdell/releases).
3. Execute o instalador e siga o assistente. Ele encontra a pasta do jogo sozinho; se não achar, aponte a pasta que contém o `Everdell.exe`.
4. Abra o jogo com o idioma **English**: os textos aparecerão em português.

> O menu de idiomas do jogo não tem opção de Português, por isso a tradução **substitui o inglês**.

### Desinstalar

Configurações do Windows > Aplicativos > **Tradução PT-BR para Everdell** > Desinstalar.
Os arquivos originais do jogo são restaurados.

### O jogo voltou para o inglês?

Quando o jogo é atualizado, ele baixa de novo o arquivo de idiomas da internet e a tradução some.
Rode o instalador de novo ou baixe uma versão mais nova da tradução. Se o jogo ganhou textos novos,
abra uma [issue](https://github.com/lfguerino/traducao_everdell/issues).

## Como funciona

A partir da versão 2.0, o Everdell baixa o pacote de idiomas e usa a cópia em cache, não o arquivo da pasta do jogo:

```
%USERPROFILE%\AppData\LocalLow\Unity\Dire Wolf Digital_Everdell\localization\<hash>\__data
```

O instalador:

- copia o pacote traduzido para esse cache (e também para `Everdell_Data\StreamingAssets\Localization\win\localization`, mais o `Everdell_Data\game.cfg`);
- guarda cópias dos originais como `*.bak_original` e as restaura ao desinstalar;
- avisa se a versão do arquivo de idiomas do jogo for diferente daquela para a qual a tradução foi feita.

## Estrutura do repositório

| Caminho | Conteúdo |
|---|---|
| `traducao/pt_BR.txt` | Todos os textos traduzidos (`chave=texto`). **É aqui que se corrige ou melhora a tradução.** |
| `traducao/faltando.txt` | Textos que ficaram em inglês na última geração (gerado pelo script) |
| `ferramentas/gerar_localization.py` | Gera o pacote `localization` a partir do arquivo oficial do jogo + `pt_BR.txt` |
| `instalador/TraducaoEverdell.iss` | Script do instalador (Inno Setup 6) |
| `instalador/arquivos/` | Pacote traduzido e `game.cfg` usados pelo instalador |

## Gerar uma nova versão

Pré-requisitos: Python 3, [Inno Setup 6](https://jrsoftware.org/isinfo.php).

```bash
pip install -r ferramentas/requirements.txt

# 1. Gera o pacote a partir do cache oficial do jogo (abra o jogo uma vez antes)
python ferramentas/gerar_localization.py
#    ou informe o arquivo oficial:  python ferramentas/gerar_localization.py caminho\__data

# 2. Traduza o que aparecer em traducao/faltando.txt, adicione em traducao/pt_BR.txt e rode o passo 1 de novo

# 3. Compile o instalador (sai em saida/)
"%LOCALAPPDATA%\Programs\Inno Setup 6\ISCC.exe" instalador\TraducaoEverdell.iss
```

Ao atualizar para uma nova versão do jogo, ajuste em `instalador/TraducaoEverdell.iss` os valores
`AppVersao`, `VersaoJogo`, `Md5Oficial` (MD5 do `__data` oficial) e `CacheHashPadrao`.

Regras ao traduzir: mantenha intactos os marcadores `{0}`, `[name]`, `[card]`, `<sprite name="...">`, `<b>`, `<color=...>` e `\n`.
O script deixa em inglês qualquer linha em que esses marcadores não batem com o original.

## Créditos

- Tradução original da versão 1.2 (TraducaoEverdell1.2), da comunidade.
- Atualização para a versão 2.0, novos textos (Bellfaire etc.) e instalador: lfguerino.

Everdell é marca de Tabletop Tycoon; o jogo digital é da Dire Wolf Digital. Este projeto não tem vínculo com eles.
Para usar a tradução, é preciso ter o jogo original.
