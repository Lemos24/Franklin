#!/bin/bash

# Cores
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

echo -e "${YELLOW}=========================================${NC}"
echo -e "${YELLOW}   GERAR SLIDES - FORMATO HORIZONTAL${NC}"
echo -e "${YELLOW}=========================================${NC}"

# Template do slide com formato horizontal (16:9)
criar_slide_markdown() {
    local lab=$1
    local titulo=$2
    local lab_dir="labs/lab$lab"
    local slides_dir="$lab_dir/presentation"
    local slides_file="$slides_dir/slides_horizontal.md"
    
    # Extrair objetivo do lab
    local objetivo=$(grep -A3 "^# Цель работы" "$lab_dir/lab$lab.md" 2>/dev/null | tail -n +2 | head -1 | sed 's/^#//g' | xargs)
    [ -z "$objetivo" ] && objetivo="Изучение принципов работы сетевых технологий"
    
    # Extrair conclusão
    local conclusao=$(grep -A3 "^# Выводы" "$lab_dir/lab$lab.md" 2>/dev/null | tail -n +2 | head -1 | sed 's/^#//g' | xargs)
    [ -z "$conclusao" ] && conclusao="В ходе выполнения лабораторной работы были получены практические навыки"
    
    # Criar arquivo de slides com o modelo e configuração horizontal
    cat > "$slides_file" << EOT
---
title: "Лабораторная работа №$lab"
subtitle: "Дисциплина: Администрирование сетевых подсистем"
author: "Талебу Тенке Франк Устон"
date: "2025"
theme: "CambridgeUS"
lang: ru-RU
mainfont: DejaVu Serif
sansfont: DejaVu Sans
monofont: DejaVu Sans Mono
aspectratio: 169
classoption: aspectratio=169
---

## Докладчик

* Талебу Тенке Франк Устон
* Студент группы НФИбд-02-23
* Студ. билет 1032224534
* Российский университет дружбы народов

## Цель работы

$objetivo

---

EOT

    # Adicionar slides para cada imagem
    local count=0
    for img in $(ls -v "$slides_dir"/*.png 2>/dev/null); do
        local img_name=$(basename "$img")
        local img_num=${img_name%.png}
        
        # Tentar extrair descrição da imagem do arquivo .md
        local desc=$(grep -B2 "image/$img_num.png" "$lab_dir/lab$lab.md" 2>/dev/null | head -1 | sed 's/^#*//g' | xargs)
        [ -z "$desc" ] && desc="Этап выполнения работы №$img_num"
        
        cat >> "$slides_file" << EOT
## $desc

![$desc]($img_name){ width=90% }

---

EOT
        ((count++))
    done

    # Adicionar conclusão
    cat >> "$slides_file" << EOT
## Вывод

$conclusao

---

## Список литературы

[1] Методические указания к лабораторной работе №$lab
[2] Документация по сетевым технологиям
EOT

    echo -e "${GREEN}   📝 Modelo de slides HORIZONTAL criado: $slides_file${NC}"
    echo -e "${BLUE}   📊 Total de $count imagens processadas${NC}"
}

# Loop por todos os laboratórios
for i in 01 02 03 04 05 06 07 08; do
    echo -e "${YELLOW}----------------------------------------${NC}"
    echo -e "${YELLOW}Processando laboratório $i...${NC}"
    
    lab_dir="labs/lab$i"
    slides_dir="$lab_dir/presentation"
    
    # Verificar se o laboratório existe
    if [ ! -d "$lab_dir" ]; then
        echo -e "${RED}   ❌ Laboratório $i não encontrado${NC}"
        continue
    fi
    
    # Criar pasta presentation se não existir
    mkdir -p "$slides_dir"
    
    # Copiar imagens para presentation se não existirem
    if [ -d "$lab_dir/image" ]; then
        cp -r "$lab_dir/image"/* "$slides_dir/" 2>/dev/null
        num_imagens=$(ls "$slides_dir"/*.png 2>/dev/null | wc -l)
        echo -e "${GREEN}   🖼️  $num_imagens imagens copiadas para presentation/${NC}"
    fi
    
    # Extrair título do laboratório
    titulo=$(grep -m 1 "^# Цель работы" "$lab_dir/lab$i.md" 2>/dev/null | sed 's/# Цель работы//g' | xargs)
    [ -z "$titulo" ] && titulo="Лабораторная работа №$i"
    
    # Criar slides no formato do modelo HORIZONTAL
    criar_slide_markdown "$i" "$titulo"
    
    # Gerar os slides nos 3 formatos em HORIZONTAL
    cd "$slides_dir"
    
    echo -e "${BLUE}   📄 Gerando PDF HORIZONTAL...${NC}"
    if [ -f "slides_horizontal.md" ]; then
        pandoc slides_horizontal.md -o slides_horizontal.pdf \
            --pdf-engine=xelatex \
            -V mainfont="DejaVu Sans" \
            -V geometry:paper=a4paper \
            -V geometry:margin=1cm \
            -V classoption=aspectratio=169 2>/dev/null
        echo -e "${GREEN}      ✅ PDF HORIZONTAL gerado: slides_horizontal.pdf${NC}"
    fi
    
    echo -e "${BLUE}   📊 Gerando PPTX HORIZONTAL...${NC}"
    if [ -f "slides_horizontal.md" ]; then
        pandoc slides_horizontal.md -o slides_horizontal.pptx 2>/dev/null
        echo -e "${GREEN}      ✅ PPTX HORIZONTAL gerado: slides_horizontal.pptx${NC}"
    fi
    
    echo -e "${BLUE}   🌐 Gerando HTML HORIZONTAL...${NC}"
    if [ -f "slides_horizontal.md" ]; then
        pandoc slides_horizontal.md -o slides_horizontal.html \
            --embed-resources --standalone \
            -t slidy 2>/dev/null
        echo -e "${GREEN}      ✅ HTML HORIZONTAL gerado: slides_horizontal.html${NC}"
    fi
    
    cd - > /dev/null
    echo -e "${GREEN}   ✅ Laboratório $i concluído!${NC}"
done

echo -e "${YELLOW}=========================================${NC}"
echo -e "${GREEN}✅ TODOS OS SLIDES HORIZONTAIS GERADOS!${NC}"
echo -e "${YELLOW}=========================================${NC}"

# Mostrar resumo
echo ""
echo -e "${BLUE}📊 SLIDES HORIZONTAIS GERADOS:${NC}"
echo -e "${YELLOW}----------------------------------------${NC}"
for i in 01 02 03 04 05 06 07 08; do
    if [ -f "labs/lab$i/presentation/slides_horizontal.pdf" ]; then
        echo -e "${GREEN}✅ lab$i: slides_horizontal.pdf, .pptx, .html${NC}"
    fi
done
echo -e "${YELLOW}----------------------------------------${NC}"

# Instruções
echo ""
echo -e "${BLUE}📌 Para abrir os slides HORIZONTAIS:${NC}"
echo "   firefox labs/lab01/presentation/slides_horizontal.html &"
echo "   evince labs/lab01/presentation/slides_horizontal.pdf &"
