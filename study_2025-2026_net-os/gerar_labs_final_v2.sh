#!/bin/bash

GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

echo -e "${YELLOW}=========================================${NC}"
echo -e "${YELLOW}   GERADOR DE LABORATÓRIOS - V2${NC}"
echo -e "${YELLOW}=========================================${NC}"

BASE_DIR=$(pwd)
echo -e "${BLUE}📁 Diretório base: $BASE_DIR${NC}\n"

total=0
sucesso=0
erro=0

for i in 01 02 03 04 05 06 07 08 09 10 11 12 13 14 15 16; do
    echo -e "${YELLOW}----------------------------------------${NC}"
    echo -e "${YELLOW}Processando lab$i...${NC}"
    echo -e "${YELLOW}----------------------------------------${NC}"
    
    if [ -f "labs/lab$i/lab$i.md" ]; then
        echo -e "${GREEN}📁 Encontrado: labs/lab$i/lab$i.md${NC}"
        cd "labs/lab$i"
        
        echo -e "${BLUE}📄 Gerando PDF com xelatex...${NC}"
        if pandoc "lab$i.md" -o "lab$i.pdf" --pdf-engine=xelatex -V mainfont="DejaVu Sans" 2>/dev/null; then
            echo -e "${GREEN}   ✅ PDF gerado: $(pwd)/lab$i.pdf${NC}"
            
            echo -e "${BLUE}📄 Gerando DOCX...${NC}"
            if pandoc "lab$i.md" -o "lab$i.docx"; then
                echo -e "${GREEN}   ✅ DOCX gerado: $(pwd)/lab$i.docx${NC}"
                ((sucesso++))
            else
                echo -e "${RED}   ❌ Erro no DOCX${NC}"
                ((erro++))
            fi
        else
            echo -e "${RED}   ❌ Erro no PDF (xelatex)${NC}"
            ((erro++))
        fi
        
        cd "$BASE_DIR"
    else
        echo -e "${RED}❌ labs/lab$i/lab$i.md não encontrado!${NC}"
        ((erro++))
    fi
    ((total++))
    echo ""
done

echo -e "${YELLOW}=========================================${NC}"
echo -e "${GREEN}✅ Processo concluído!${NC}"
echo -e "${BLUE}   Total: $total | Sucessos: $sucesso | Erros: $erro${NC}"
echo -e "${YELLOW}=========================================${NC}"
