# Filtro de stopwords em C++ e RISC-V Assembly

[![check](https://github.com/hanrri/riscv-stopwords-filter/actions/workflows/check.yml/badge.svg)](https://github.com/hanrri/riscv-stopwords-filter/actions/workflows/check.yml)
![C++](https://img.shields.io/badge/C%2B%2B-17-00599C?logo=cplusplus&logoColor=white)
![RISC-V](https://img.shields.io/badge/RISC--V-RV32I-283272)
[![MIT](https://img.shields.io/badge/licen%C3%A7a-MIT-green)](LICENSE)

O mesmo filtro de *stopwords* (artigos, preposições e conjunções que não ajudam numa busca) escrito duas vezes: em **C++** e à mão em **Assembly RISC-V**. Um pipeline em Python prepara o texto, roda as duas versões e confere se as saídas são idênticas, palavra por palavra.

Trabalho da disciplina de Arquitetura de Computadores (Ciência da Computação, UFPI).

## Exemplo

Entrada ([`exemplos/entrada.txt`](exemplos/entrada.txt)):

```text
O processador executa as instruções de um programa, e a memória guarda os dados que ele usa.
```

Saída, igual nas duas versões:

```text
processador executa instrucoes programa memoria guarda dados ele usa
```

## Pipeline

```text
texto (UTF-8) ──▶ normalizador (Python) ──▶ texto ASCII ──┬──▶ filtro C++ ─────────┬──▶ comparador ──▶ idênticas?
                                                          └──▶ filtro RISC-V (RARS) ┘
```

1. **Normalização** (`scripts/text_normalizer.py`): decompõe o texto em NFD e remove acentos e caracteres fora do ASCII. Assim o Assembly só precisa lidar com bytes de 0 a 127.
2. **Filtro em C++** (`src/high_level_filter.cpp`): lê caractere por caractere, monta palavras alfanuméricas em minúsculas e descarta as 18 stopwords.
3. **Filtro em RISC-V** (`src/low_level_filter.asm`): a mesma lógica, rodando no simulador [RARS](https://github.com/TheThirdOne/rars).
4. **Comparação** (`scripts/output_comparator.cpp`): compara as duas saídas token a token e aponta a primeira diferença.

## Como o Assembly funciona

| Etapa | Como é feita |
| --- | --- |
| Entrada e saída | *Syscalls* do RARS: `open` (1024), `read` (63), `write` (64), `close` (57) e `exit` (10) |
| Separar palavras | Compara cada byte com as faixas ASCII `0–9`, `A–Z` e `a–z`. Qualquer outro byte encerra a palavra |
| Minúsculas | Soma 32 às letras de `A` a `Z` |
| Dicionário | Tabela de ponteiros (`.word`) para as 18 strings, percorrida pela sub-rotina `verifica_sw` com comparação byte a byte |
| Saída | As palavras mantidas são copiadas para um buffer e gravadas com uma única chamada de `write` |

**Limites:** os buffers têm 20 000 bytes (entrada e saída) e cada palavra pode ter até 255 caracteres.

## Como rodar

Requisitos: `g++`, Python 3 com Tkinter e Java (para o `rars.jar`).

```bash
git clone https://github.com/hanrri/riscv-stopwords-filter.git
cd riscv-stopwords-filter
make check   # roda o pipeline com o texto de exemplo e compara as saídas
make run     # abre a interface gráfica
```

Para testar outro texto sem a interface: `make check ENTRADA=meu_texto.txt`.

No Debian/Ubuntu, o Tkinter vem no pacote `python3-tk`.

### Interface gráfica

A interface em Tkinter (`main.py`) segue as mesmas etapas: digitar ou importar o texto, normalizar, rodar cada filtro, abrir os arquivos intermediários e comparar as saídas. Os arquivos de trabalho ficam em `data/`, fora do Git.

## Estrutura

```text
.
├── src/
│   ├── high_level_filter.cpp   filtro em C++
│   └── low_level_filter.asm    filtro em RISC-V
├── scripts/
│   ├── text_normalizer.py      UTF-8 → ASCII
│   └── output_comparator.cpp   comparação das saídas
├── exemplos/entrada.txt        texto de exemplo
├── main.py                     interface gráfica
├── rars.jar                    simulador RARS
└── Makefile
```

O GitHub Actions roda `make check` a cada push.

## Licença

[MIT](LICENSE). O `rars.jar` é o simulador [RARS](https://github.com/TheThirdOne/rars), distribuído sob a própria licença MIT, incluída dentro do arquivo `.jar`.
