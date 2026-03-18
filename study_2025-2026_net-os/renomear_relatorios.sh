#!/bin/bash

# Cores para output
VERDE='\033[0;32m'
AMARELO='\033[1;33m'
AZUL='\033[0;34m'
VERMELHO='\033[0;31m'
SEM_COR='\033[0m'

echo -e "${AMARELO}========================================${SEM_COR}"
echo -e "${AMARELO}  RENOMEAR relatorio.md PARA labXX.md  ${SEM_COR}"
echo -e "${AMARELO}========================================${SEM_COR}"

# Contadores
total_encontrados=0
total_renomeados=0

# Loop através de todas as pastas lab01 a lab16
for i in {01..16}; do
    pasta="labs/lab$i"
    arquivo_antigo="$pasta/relatorio.md"
    arquivo_novo="$pasta/lab$i.md"
    
    if [ -f "$arquivo_antigo" ]; then
        echo -e "${AZUL}Encontrado: $arquivo_antigo${SEM_COR}"
        ((total_encontrados++))
        
        # Verifica se o arquivo de destino já existe
        if [ -f "$arquivo_novo" ]; then
            echo -e "${VERMELHO}  ⚠️  $arquivo_novo já existe! Fazendo backup...${SEM_COR}"
            mv "$arquivo_novo" "$arquivo_novo.bak.$(date +%Y%m%d_%H%M%S)"
        fi
        
        # Renomeia o arquivo
        mv "$arquivo_antigo" "$arquivo_novo"
        
        if [ $? -eq 0 ]; then
            echo -e "${VERDE}  ✅ Renomeado: relatorio.md -> lab$i.md${SEM_COR}"
            ((total_renomeados++))
        else
            echo -e "${VERMELHO}  ❌ Erro ao renomear lab$i${SEM_COR}"
        fi
    else
        echo -e "  ⚠️  relatorio.md não encontrado em lab$i"
    fi
done

echo -e "${AMARELO}========================================${SEM_COR}"
echo -e "${VERDE}Resumo:${SEM_COR}"
echo -e "  Total de relatorios encontrados: ${AZUL}$total_encontrados${SEM_COR}"
echo -e "  Total renomeados com sucesso: ${VERDE}$total_renomeados${SEM_COR}"
echo -e "${AMARELO}========================================${SEM_COR}"
