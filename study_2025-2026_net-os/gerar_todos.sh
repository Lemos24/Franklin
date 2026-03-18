#!/bin/bash

# Cores para output
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

# Função para gerar um laboratório específico
gerar_lab() {
    local lab=$1
    local lab_dir="labs/lab$lab"
    local lab_file="$lab_dir/lab$lab.md"
    
    echo -e "${YELLOW}════════════════════════════════════════════${NC}"
    echo -e "${YELLOW}   Processando: lab$lab.md${NC}"
    echo -e "${YELLOW}════════════════════════════════════════════${NC}"
    
    if [ ! -f "$lab_file" ]; then
        echo -e "${RED}   ❌ Arquivo $lab_file não encontrado!${NC}"
        return 1
    fi
    
    # Verificar se a pasta image existe e tem imagens
    if [ -d "$lab_dir/image" ]; then
        echo -e "${BLUE}   📸 Imagens encontradas: $(ls $lab_dir/image/*.png 2>/dev/null | wc -l) arquivos${NC}"
    else
        echo -e "${YELLOW}   ⚠️  Pasta image não encontrada em $lab_dir${NC}"
    fi
    
    # Entrar no diretório do laboratório
    cd "$lab_dir" || return 1
    
    # Gerar PDF
    echo -e "${BLUE}📄 Gerando PDF...${NC}"
    if pandoc "lab$lab.md" -o "lab$lab.pdf"; then
        echo -e "${GREEN}   ✅ PDF gerado: lab$lab.pdf${NC}"
    else
        echo -e "${RED}   ❌ Erro ao gerar PDF${NC}"
        cd - > /dev/null
        return 1
    fi
    
    # Gerar DOCX
    echo -e "${BLUE}📄 Gerando DOCX...${NC}"
    if pandoc "lab$lab.md" -o "lab$lab.docx"; then
        echo -e "${GREEN}   ✅ DOCX gerado: lab$lab.docx${NC}"
    else
        echo -e "${RED}   ❌ Erro ao gerar DOCX${NC}"
        cd - > /dev/null
        return 1
    fi
    
    # Voltar ao diretório anterior
    cd - > /dev/null
    echo -e "${GREEN}   ✅ Laboratório $lab concluído com sucesso!${NC}"
    return 0
}

# Menu de opções
mostrar_menu() {
    echo -e "${BLUE}========================================${NC}"
    echo -e "${BLUE}   GERADOR DE RELATÓRIOS LABORATÓRIOS${NC}"
    echo -e "${BLUE}========================================${NC}"
    echo "1) Gerar todos os laboratórios (01 a 16)"
    echo "2) Gerar laboratório específico"
    echo "3) Gerar múltiplos laboratórios"
    echo "4) Sair"
    echo -n "Escolha uma opção [1-4]: "
}

# Loop principal
while true; do
    mostrar_menu
    read opcao
    
    case $opcao in
        1)
            echo -e "${BLUE}🚀 Gerando todos os laboratórios...${NC}"
            sucesso=0
            erros=0
            
            for i in 01 02 03 04 05 06 07 08 09 10 11 12 13 14 15 16; do
                if gerar_lab "$i"; then
                    ((sucesso++))
                else
                    ((erros++))
                fi
                echo ""
            done
            
            echo -e "${BLUE}════════════════════════════════════════════════════════${NC}"
            echo -e "${GREEN}✅ Processamento concluído!${NC}"
            echo -e "   Laboratórios processados com sucesso: ${GREEN}$sucesso${NC}"
            echo -e "   ${RED}❌ Erros: $erros${NC}"
            echo -e "${BLUE}════════════════════════════════════════════════════════${NC}"
            ;;
            
        2)
            echo -n "Digite o número do laboratório (ex: 01, 05, 12): "
            read lab_num
            if [[ "$lab_num" =~ ^[0-9]{1,2}$ ]]; then
                if [ ${#lab_num} -eq 1 ]; then
                    lab_num="0$lab_num"
                fi
                gerar_lab "$lab_num"
            else
                echo -e "${RED}❌ Número inválido!${NC}"
            fi
            ;;
            
        3)
            echo -n "Digite os números dos laboratórios separados por espaço (ex: 01 02 03): "
            read -a labs
            for lab_num in "${labs[@]}"; do
                if [[ "$lab_num" =~ ^[0-9]{1,2}$ ]]; then
                    if [ ${#lab_num} -eq 1 ]; then
                        lab_num="0$lab_num"
                    fi
                    gerar_lab "$lab_num"
                    echo ""
                else
                    echo -e "${RED}❌ Número '$lab_num' inválido!${NC}"
                fi
            done
            ;;
            
        4)
            echo -e "${GREEN}👋 Até mais!${NC}"
            exit 0
            ;;
            
        *)
            echo -e "${RED}❌ Opção inválida!${NC}"
            ;;
    esac
    
    echo ""
    echo -n "Pressione ENTER para continuar..."
    read
    clear
done
