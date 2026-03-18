#!/bin/bash

# Cores
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

echo -e "${YELLOW}=========================================${NC}"
echo -e "${YELLOW}   GERADOR DE LABORATÓRIOS - FINAL${NC}"
echo -e "${YELLOW}=========================================${NC}"

# Verificar se pandoc está instalado
if ! command -v pandoc &> /dev/null; then
    echo -e "${RED}❌ Pandoc não encontrado! Instale com: sudo dnf install pandoc${NC}"
    exit 1
fi

# Verificar se xelatex está instalado (para Unicode)
if ! command -v xelatex &> /dev/null; then
    echo -e "${YELLOW}⚠️  xelatex não encontrado. Instalando...${NC}"
    sudo dnf install texlive-xetex -y
fi

# Diretório base
BASE_DIR=$(pwd)
echo -e "${BLUE}📁 Diretório base: $BASE_DIR${NC}"
echo ""

# Contadores
total=0
sucesso=0
erro=0

# Loop por todos os laboratórios
for i in 01 02 03 04 05 06 07 08 09 10 11 12 13 14 15 16; do
    echo -e "${YELLOW}----------------------------------------${NC}"
    echo -e "${YELLOW}Processando lab$i...${NC}"
    echo -e "${YELLOW}----------------------------------------${NC}"
    
    # Caminhos possíveis
    LAB_PATH1="labs/lab$i"
    LAB_PATH2="lab$i"
    LAB_PATH3="."
    
    # Procurar o arquivo
    FOUND=""
    if [ -f "$LAB_PATH1/lab$i.md" ]; then
        FOUND="$LAB_PATH1"
        echo -e "${GREEN}📁 Encontrado em: $LAB_PATH1/lab$i.md${NC}"
    elif [ -f "$LAB_PATH2/lab$i.md" ]; then
        FOUND="$LAB_PATH2"
        echo -e "${GREEN}📁 Encontrado em: $LAB_PATH2/lab$i.md${NC}"
    elif [ -f "$LAB_PATH3/lab$i.md" ]; then
        FOUND="$LAB_PATH3"
        echo -e "${GREEN}📁 Encontrado em: $LAB_PATH3/lab$i.md${NC}"
    else
        echo -e "${RED}❌ lab$i.md não encontrado!${NC}"
        ((erro++))
        continue
    fi
    
    ((total++))
    
    # Ir para o diretório do laboratório
    cd "$FOUND" || continue
    
    echo -e "${BLUE}📄 Gerando PDF com suporte a Unicode...${NC}"
    
    # Gerar PDF com xelatex (suporte a Unicode)
    if pandoc "lab$i.md" -o "lab$i.pdf" --pdf-engine=xelatex -V mainfont="DejaVu Sans" 2>/dev/null; then
        echo -e "${GREEN}   ✅ PDF gerado: $(pwd)/lab$i.pdf${NC}"
    else
        # Tentativa sem fonte específica
        if pandoc "lab$i.md" -o "lab$i.pdf" --pdf-engine=xelatex 2>/dev/null; then
            echo -e "${GREEN}   ✅ PDF gerado (sem fonte específica): $(pwd)/lab$i.pdf${NC}"
        else
            # Última tentativa com pdflatex
            echo -e "${YELLOW}   ⚠️  Tentando com pdflatex...${NC}"
            if pandoc "lab$i.md" -o "lab$i.pdf"; then
                echo -e "${GREEN}   ✅ PDF gerado (pdflatex): $(pwd)/lab$i.pdf${NC}"
            else
                echo -e "${RED}   ❌ Erro ao gerar PDF${NC}"
                ((erro++))
                cd "$BASE_DIR"
                continue
            fi
        fi
    fi
    
    echo -e "${BLUE}📄 Gerando DOCX...${NC}"
    if pandoc "lab$i.md" -o "lab$i.docx"; then
        echo -e "${GREEN}   ✅ DOCX gerado: $(pwd)/lab$i.docx${NC}"
        ((sucesso++))
    else
        echo -e "${RED}   ❌ Erro ao gerar DOCX${NC}"
        ((erro++))
    fi
    
    # Voltar ao diretório base
    cd "$BASE_DIR"
    echo ""
done

echo -e "${YELLOW}=========================================${NC}"
echo -e "${GREEN}✅ Processo concluído!${NC}"
echo -e "${BLUE}   Total encontrados: $total${NC}"
echo -e "${GREEN}   Sucessos: $sucesso${NC}"
echo -e "${RED}   Erros: $erro${NC}"
echo -e "${YELLOW}=========================================${NC}"

# Listar arquivos gerados
echo ""
echo -e "${BLUE}Arquivos PDF gerados:${NC}"
find . -name "lab*.pdf" 2>/dev/null | sort

echo ""
echo -e "${BLUE}Arquivos DOCX gerados:${NC}"
find . -name "lab*.docx" 2>/dev/null | sort
