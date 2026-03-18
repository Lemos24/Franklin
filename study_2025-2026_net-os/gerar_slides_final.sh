#!/bin/bash

# Cores
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

echo -e "${YELLOW}=========================================${NC}"
echo -e "${YELLOW}   GERADOR DE SLIDES - 1 IMAGEM POR SLIDE${NC}"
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
    
    # Extrair título do laboratório
    titulo=$(grep -m 1 "^# Цель работы" "$lab_file" 2>/dev/null | sed 's/# Цель работы//g' | xargs)
    if [ -z "$titulo" ]; then
        titulo="Лабораторная работа №$i"
    fi
    
    # Extrair objetivo
    objetivo=$(grep -A5 "^# Цель работы" "$lab_file" 2>/dev/null | tail -n +2 | grep -v "^#" | head -1 | xargs)
    if [ -z "$objetivo" ]; then
        objetivo="Приобретение практических навыков администрирования сетевых подсистем"
    fi
    
    # Extrair conclusão
    conclusao=$(grep -A3 "^# Выводы" "$lab_file" 2>/dev/null | tail -n +2 | head -1 | xargs)
    if [ -z "$conclusao" ]; then
        conclusao="В ходе выполнения лабораторной работы были приобретены практические навыки"
    fi
    
    # Criar arquivo de slides
    slides_file="$slides_dir/slides.md"
    
    # Cabeçalho
    cat > "$slides_file" << EOT
---
title: "Лабораторная работа №$i"
author: "Талебу Тенке Франк Устон"
date: "2025"
institute: "Российский университет дружбы народов"
---

# Лабораторная работа №$i

## $titulo

---

# Цель работы

$objetivo

---

EOT

    # Agora, para cada imagem, extrair o texto explicativo que a antecede
    for img_num in $(seq 1 $num_imagens); do
        # Procurar a linha que contém a imagem
        linha_img=$(grep -n "image/$img_num.png" "$lab_file" | head -1 | cut -d: -f1)
        
        if [ -n "$linha_img" ]; then
            # Extrair o texto explicativo (2 linhas antes da imagem)
            texto_explicativo=$(head -$((linha_img - 1)) "$lab_file" | tail -2 | grep -v "!\[" | grep -v "^{#" | grep -v "^#" | head -1 | xargs)
            
            # Se não encontrou texto, pegar o título da seção atual
            if [ -z "$texto_explicativo" ]; then
                # Encontrar a seção atual (último ## antes da imagem)
                texto_explicativo=$(head -$linha_img "$lab_file" | grep -E "^## " | tail -1 | sed 's/## //g')
            fi
            
            # Se ainda não tem texto, usar um texto padrão
            if [ -z "$texto_explicativo" ]; then
                texto_explicativo="Этап выполнения работы №$img_num"
            fi
            
            # Adicionar slide com texto explicativo e imagem
            cat >> "$slides_file" << EOT
## $texto_explicativo

![Этап $img_num]($img_num.png){ width=80% }

---

EOT
            echo -e "${GREEN}   📝 Slide $img_num: $texto_explicativo${NC}"
        else
            # Se não encontrou a imagem no .md, usar um texto genérico
            cat >> "$slides_file" << EOT
## Этап выполнения работы №$img_num

![Этап $img_num]($img_num.png){ width=80% }

---

EOT
            echo -e "${YELLOW}   ⚠️  Slide $img_num: texto não encontrado, usando genérico${NC}"
        fi
    done

    # Adicionar conclusão
    cat >> "$slides_file" << EOT
# Выводы

$conclusao

---

# Спасибо за внимание!
EOT

    # Gerar os slides
    cd "$slides_dir"
    
    echo -e "${BLUE}   📄 Gerando PDF...${NC}"
    if pandoc slides.md -o slides.pdf --pdf-engine=xelatex -V mainfont="DejaVu Sans" 2>/dev/null; then
        echo -e "${GREEN}      ✅ PDF gerado${NC}"
    else
        echo -e "${RED}      ❌ Erro PDF${NC}"
    fi
    
    echo -e "${BLUE}   📊 Gerando PPTX...${NC}"
    if pandoc slides.md -o slides.pptx 2>/dev/null; then
        echo -e "${GREEN}      ✅ PPTX gerado${NC}"
    else
        echo -e "${RED}      ❌ Erro PPTX${NC}"
    fi
    
    echo -e "${BLUE}   🌐 Gerando HTML...${NC}"
    if pandoc slides.md -o slides.html --self-contained 2>/dev/null; then
        echo -e "${GREEN}      ✅ HTML gerado${NC}"
    else
        echo -e "${RED}      ❌ Erro HTML${NC}"
    fi
    
    cd "$BASE_DIR"
    
    echo -e "${GREEN}   ✅ Laboratório $i concluído com $num_imagens slides!${NC}"
done

echo -e "${YELLOW}=========================================${NC}"
echo -e "${GREEN}✅ TODOS OS SLIDES GERADOS COM SUCESSO!${NC}"
echo -e "${YELLOW}=========================================${NC}"

# Mostrar estatísticas
echo ""
echo -e "${BLUE}📊 RESUMO POR LABORATÓRIO:${NC}"
echo -e "${YELLOW}----------------------------------------${NC}"
for i in {01..16}; do
    slides_file="labs/lab$i/representation/slides.md"
    if [ -f "$slides_file" ]; then
        num_slides=$(grep -c "^## \[^#\]" "$slides_file" 2>/dev/null || echo "0")
        num_imagens=$(ls labs/lab$i/representation/*.png 2>/dev/null | wc -l)
        printf "   Lab%s: %2d imagens = %2d slides\n" "$i" "$num_imagens" "$num_imagens"
    fi
done
echo -e "${YELLOW}----------------------------------------${NC}"

# Exemplo de como visualizar
echo ""
echo -e "${BLUE}🌐 Para ver os slides HTML:${NC}"
echo "   firefox labs/lab01/representation/slides.html &"
