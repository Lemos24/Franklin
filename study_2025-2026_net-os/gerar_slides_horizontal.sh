#!/bin/bash

# Cores
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

echo -e "${YELLOW}=========================================${NC}"
echo -e "${YELLOW}   GERADOR DE SLIDES - FORMATO HORIZONTAL${NC}"
echo -e "${YELLOW}=========================================${NC}"

BASE_DIR=$(pwd)

for i in {01..16}; do
    echo -e "${BLUE}----------------------------------------${NC}"
    echo -e "${BLUE}Processando laboratório $i...${NC}"
    
    lab_dir="labs/lab$i"
    slides_dir="$lab_dir/representation"
    lab_file="$lab_dir/lab$i.md"
    
    # Criar pasta
    mkdir -p "$slides_dir"
    
    # Copiar imagens
    if [ -d "$lab_dir/image" ]; then
        cp -r "$lab_dir/image"/* "$slides_dir/" 2>/dev/null
        num_imagens=$(ls "$slides_dir"/*.png 2>/dev/null | wc -l)
        echo -e "${GREEN}   🖼️  $num_imagens imagens copiadas${NC}"
    else
        num_imagens=0
        echo -e "${RED}   ❌ Pasta image não encontrada!${NC}"
        continue
    fi
    
    # Extrair título e objetivo
    titulo=$(grep -m 1 "^# Цель работы" "$lab_file" 2>/dev/null | sed 's/# Цель работы//g' | xargs)
    [ -z "$titulo" ] && titulo="Лабораторная работа №$i"
    
    objetivo=$(grep -A5 "^# Цель работы" "$lab_file" 2>/dev/null | tail -n +2 | grep -v "^#" | head -1 | xargs)
    [ -z "$objetivo" ] && objetivo="Приобретение практических навыков администрирования сетевых подсистем"
    
    conclusao=$(grep -A3 "^# Выводы" "$lab_file" 2>/dev/null | tail -n +2 | head -1 | xargs)
    [ -z "$conclusao" ] && conclusao="В ходе выполнения лабораторной работы были приобретены практические навыки"
    
    # Criar arquivo de slides
    slides_file="$slides_dir/slides.md"
    
    # Cabeçalho com configuração de página horizontal
    cat > "$slides_file" << EOT
---
title: "Лабораторная работа №$i"
author: "Талебу Тенке Франк Устон"
date: "2025"
institute: "Российский университет дружбы народов"
lang: ru
aspectratio: 169
classoption: aspectratio=169
---

# Лабораторная работа №$i

## $titulo

---

# Цель работы

$objetivo

---

EOT

    # Para cada imagem, extrair texto explicativo
    for img_num in $(seq 1 $num_imagens); do
        # Procurar a linha que contém a imagem
        linha_img=$(grep -n "image/$img_num.png" "$lab_file" | head -1 | cut -d: -f1)
        
        if [ -n "$linha_img" ]; then
            # Extrair texto explicativo (2 linhas antes da imagem)
            texto_explicativo=$(head -$((linha_img - 1)) "$lab_file" | tail -2 | grep -v "!\[" | grep -v "^{#" | grep -v "^#" | head -1 | xargs)
            
            # Se não encontrou, pegar título da seção
            if [ -z "$texto_explicativo" ]; then
                texto_explicativo=$(head -$linha_img "$lab_file" | grep -E "^## " | tail -1 | sed 's/## //g')
            fi
            
            # Se ainda não tem, usar texto padrão
            if [ -z "$texto_explicativo" ]; then
                texto_explicativo="Этап выполнения работы №$img_num"
            fi
            
            # Adicionar slide em formato horizontal com imagem em destaque
            cat >> "$slides_file" << EOT
## $texto_explicativo

![Этап $img_num]($img_num.png){ width=90% height=70% }

---

EOT
            echo -e "${GREEN}   📝 Slide $img_num: $texto_explicativo${NC}"
        else
            cat >> "$slides_file" << EOT
## Этап выполнения работы №$img_num

![Этап $img_num]($img_num.png){ width=90% height=70% }

---

EOT
            echo -e "${YELLOW}   ⚠️  Slide $img_num: texto genérico${NC}"
        fi
    done

    # Adicionar conclusão
    cat >> "$slides_file" << EOT
# Выводы

$conclusao

---

# Спасибо за внимание!

## Вопросы?
EOT

    # Gerar slides em formato horizontal
    cd "$slides_dir"
    
    echo -e "${BLUE}   📄 Gerando PDF (horizontal)...${NC}"
    if pandoc slides.md -o slides.pdf \
        --pdf-engine=xelatex \
        -V mainfont="DejaVu Sans" \
        -V geometry:paper=a4paper \
        -V geometry:margin=1cm \
        -V classoption=aspectratio=169 2>/dev/null; then
        echo -e "${GREEN}      ✅ PDF horizontal gerado${NC}"
    else
        echo -e "${RED}      ❌ Erro PDF${NC}"
    fi
    
    echo -e "${BLUE}   📊 Gerando PPTX (horizontal)...${NC}"
    if pandoc slides.md -o slides.pptx 2>/dev/null; then
        echo -e "${GREEN}      ✅ PPTX horizontal gerado${NC}"
    else
        echo -e "${RED}      ❌ Erro PPTX${NC}"
    fi
    
    echo -e "${BLUE}   🌐 Gerando HTML (horizontal)...${NC}"
    if pandoc slides.md -o slides.html \
        --self-contained \
        -t slidy \
        -V css=https://www.w3.org/Talks/Tools/Slidy2/styles/slidy.css 2>/dev/null; then
        echo -e "${GREEN}      ✅ HTML horizontal gerado${NC}"
    else
        # Segunda opção para HTML
        if pandoc slides.md -o slides.html --self-contained -t revealjs 2>/dev/null; then
            echo -e "${GREEN}      ✅ HTML horizontal (reveal.js) gerado${NC}"
        else
            echo -e "${RED}      ❌ Erro HTML${NC}"
        fi
    fi
    
    cd "$BASE_DIR"
    
    echo -e "${GREEN}   ✅ Laboratório $i concluído com $num_imagens slides horizontais!${NC}"
done

echo -e "${YELLOW}=========================================${NC}"
echo -e "${GREEN}✅ TODOS OS SLIDES HORIZONTAIS GERADOS!${NC}"
echo -e "${YELLOW}=========================================${NC}"

# Estatísticas
echo ""
echo -e "${BLUE}📊 SLIDES GERADOS (FORMATO HORIZONTAL):${NC}"
echo -e "${YELLOW}----------------------------------------${NC}"
for i in {01..16}; do
    num_imagens=$(ls labs/lab$i/representation/*.png 2>/dev/null | wc -l)
    printf "   Lab%s: %2d slides horizontais\n" "$i" "$num_imagens"
    
    # Verificar arquivos gerados
    if [ -f "labs/lab$i/representation/slides.pdf" ]; then
        echo "      ✅ PDF"
    fi
    if [ -f "labs/lab$i/representation/slides.pptx" ]; then
        echo "      ✅ PPTX"
    fi
    if [ -f "labs/lab$i/representation/slides.html" ]; then
        echo "      ✅ HTML"
    fi
done
echo -e "${YELLOW}----------------------------------------${NC}"

# Instruções
echo ""
echo -e "${BLUE}🌐 PARA VER OS SLIDES HORIZONTAIS:${NC}"
echo "   firefox labs/lab01/representation/slides.html &"
echo "   evince labs/lab01/representation/slides.pdf &"
echo "   libreoffice labs/lab01/representation/slides.pptx &"
