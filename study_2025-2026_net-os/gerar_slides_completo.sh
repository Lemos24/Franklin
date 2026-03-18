#!/bin/bash

# Cores
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

echo -e "${YELLOW}=========================================${NC}"
echo -e "${YELLOW}   GERADOR DE SLIDES - PDF, PPTX, HTML${NC}"
echo -e "${YELLOW}=========================================${NC}"

# Diretório base
BASE_DIR=$(pwd)
CONTADOR=0
ERROS=0

# Template para os slides em markdown
criar_slides() {
    local lab_num=$1
    local lab_dir="labs/lab$lab_num"
    local slides_dir="$lab_dir/representation"
    local slides_file="$slides_dir/slides.md"
    
    # Extrair título do laboratório
    local titulo=$(grep -m 1 "^# Цель работы" "$lab_dir/lab$lab_num.md" 2>/dev/null | sed 's/# Цель работы//g' | xargs)
    if [ -z "$titulo" ]; then
        titulo="Лабораторная работа №$lab_num"
    fi
    
    # Extrair objetivo
    local objetivo=$(grep -A5 "^# Цель работы" "$lab_dir/lab$lab_num.md" 2>/dev/null | tail -n +2 | head -5 | grep -v "^#" | head -1 | xargs)
    if [ -z "$objetivo" ]; then
        objetivo="Приобретение практических навыков администрирования сетевых подсистем"
    fi
    
    # Extrair conclusão
    local conclusao=$(grep -A3 "^# Выводы" "$lab_dir/lab$lab_num.md" 2>/dev/null | tail -n +2 | head -1 | xargs)
    if [ -z "$conclusao" ]; then
        conclusao="В ходе выполнения лабораторной работы были приобретены практические навыки"
    fi
    
    # Criar arquivo de slides
    cat > "$slides_file" << EOT
---
title: "Лабораторная работа №$lab_num"
author: "Талебу Тенке Франк Устон"
date: "2025"
institute: "Российский университет дружбы народов"
---

# Лабораторная работа №$lab_num

## $titulo

---

# Цель работы

$objetivo

---

# Выполнение работы

## Основные этапы

EOT

    # Adicionar seções principais (até 5)
    grep -E "^## " "$lab_dir/lab$lab_num.md" 2>/dev/null | head -5 | while read -r secao; do
        local secao_titulo=$(echo "$secao" | sed 's/## //g')
        echo -e "\n---\n" >> "$slides_file"
        echo "### $secao_titulo" >> "$slides_file"
        echo "" >> "$slides_file"
        
        # Adicionar imagem relacionada à seção
        local num_imagem=$(grep -B2 -A2 "$secao_titulo" "$lab_dir/lab$lab_num.md" 2>/dev/null | grep -o 'image/[0-9]\+\.png' | head -1 | grep -o '[0-9]\+')
        if [ -n "$num_imagem" ] && [ -f "$lab_dir/image/$num_imagem.png" ]; then
            echo "![]($num_imagem.png){ width=70% }" >> "$slides_file"
        fi
    done

    # Adicionar conclusão
    cat >> "$slides_file" << EOT

---

# Выводы

$conclusao

---

# Контрольные вопросы

## Основные вопросы темы

EOT

    # Adicionar primeiras 3 perguntas de controle
    grep -E "^[0-9]+\. " "$lab_dir/lab$lab_num.md" 2>/dev/null | head -3 | while read -r pergunta; do
        echo "" >> "$slides_file"
        echo "$pergunta" >> "$slides_file"
    done

    # Finalizar
    cat >> "$slides_file" << EOT

---

# Спасибо за внимание!

## Вопросы?
EOT
}

# Loop por todos os laboratórios
for i in {01..16}; do
    echo -e "${BLUE}----------------------------------------${NC}"
    echo -e "${BLUE}Processando laboratório $i...${NC}"
    
    lab_dir="labs/lab$i"
    slides_dir="$lab_dir/representation"
    
    # Verificar se o laboratório existe
    if [ ! -f "$lab_dir/lab$i.md" ]; then
        echo -e "${RED}   ❌ lab$i.md não encontrado!${NC}"
        ((ERROS++))
        continue
    fi
    
    # Criar pasta representation
    mkdir -p "$slides_dir"
    echo -e "${GREEN}   📁 Pasta representation criada/verificada${NC}"
    
    # Copiar imagens para a pasta representation
    if [ -d "$lab_dir/image" ]; then
        cp -r "$lab_dir/image"/* "$slides_dir/" 2>/dev/null
        echo -e "${GREEN}   🖼️  Imagens copiadas: $(ls "$slides_dir"/*.png 2>/dev/null | wc -l) arquivos${NC}"
    fi
    
    # Criar arquivo de slides
    criar_slides "$i"
    echo -e "${GREEN}   📝 Slides markdown criados${NC}"
    
    # Ir para o diretório dos slides
    cd "$slides_dir"
    
    # Gerar PDF
    echo -e "${BLUE}   📄 Gerando PDF...${NC}"
    if pandoc slides.md -o slides.pdf --pdf-engine=xelatex -V mainfont="DejaVu Sans" 2>/dev/null; then
        echo -e "${GREEN}      ✅ slides.pdf gerado${NC}"
    else
        echo -e "${RED}      ❌ Erro ao gerar PDF${NC}"
        ((ERROS++))
    fi
    
    # Gerar PPTX
    echo -e "${BLUE}   📊 Gerando PPTX...${NC}"
    if pandoc slides.md -o slides.pptx 2>/dev/null; then
        echo -e "${GREEN}      ✅ slides.pptx gerado${NC}"
    else
        echo -e "${RED}      ❌ Erro ao gerar PPTX${NC}"
        ((ERROS++))
    fi
    
    # Gerar HTML
    echo -e "${BLUE}   🌐 Gerando HTML...${NC}"
    if pandoc slides.md -o slides.html --self-contained -t slidy 2>/dev/null; then
        echo -e "${GREEN}      ✅ slides.html gerado${NC}"
    else
        # Segunda tentativa com outro template
        if pandoc slides.md -o slides.html --self-contained -t revealjs 2>/dev/null; then
            echo -e "${GREEN}      ✅ slides.html gerado (reveal.js)${NC}"
        else
            echo -e "${RED}      ❌ Erro ao gerar HTML${NC}"
            ((ERROS++))
        fi
    fi
    
    # Voltar ao diretório base
    cd "$BASE_DIR"
    ((CONTADOR++))
    
    echo -e "${GREEN}   ✅ Laboratório $i concluído!${NC}"
    echo ""
done

echo -e "${YELLOW}=========================================${NC}"
echo -e "${GREEN}✅ PROCESSO CONCLUÍDO!${NC}"
echo -e "${BLUE}   Laboratórios processados: $CONTADOR${NC}"
echo -e "${RED}   Erros: $ERROS${NC}"
echo -e "${YELLOW}=========================================${NC}"

# Mostrar resumo dos arquivos gerados
echo ""
echo -e "${BLUE}📊 ARQUIVOS GERADOS:${NC}"
echo -e "${YELLOW}----------------------------------------${NC}"
echo "PDFs encontrados:"
find labs -name "slides.pdf" 2>/dev/null | sort | sed 's/^/   /'
echo ""
echo "PPTXs encontrados:"
find labs -name "slides.pptx" 2>/dev/null | sort | sed 's/^/   /'
echo ""
echo "HTMLs encontrados:"
find labs -name "slides.html" 2>/dev/null | sort | sed 's/^/   /'
echo -e "${YELLOW}----------------------------------------${NC}"

# Abrir um exemplo no navegador (opcional)
if [ -f "labs/lab01/representation/slides.html" ]; then
    echo ""
    echo -e "${BLUE}🌐 Para ver os slides HTML, abra no navegador:${NC}"
    echo "   firefox labs/lab01/representation/slides.html &"
    echo "   ou"
    echo "   google-chrome labs/lab01/representation/slides.html &"
fi
