#!/bin/bash

# Cores para output
VERDE='\033[0;32m'
AMARELO='\033[1;33m'
SEM_COR='\033[0m'

echo -e "${AMARELO}========================================${SEM_COR}"
echo -e "${AMARELO}  ALTERAR NOME DO AUTOR EM TODOS OS LABS${SEM_COR}"
echo -e "${AMARELO}========================================${SEM_COR}"

# Nome antigo (você pode alterar se necessário)
NOME_ANTIGO="Пакавира Арсениу Висенте Луиш"

# Novo nome
NOVO_NOME="Талебу Тенке Франк Устон"

# Loop através de todos os laboratórios
for i in {01..16}; do
    ARQUIVO="labs/lab$i/lab$i.md"
    
    if [ -f "$ARQUIVO" ]; then
        echo -e "${VERDE}Processando $ARQUIVO...${SEM_COR}"
        
        # Fazer backup do arquivo original
        cp "$ARQUIVO" "$ARQUIVO.bak"
        
        # Substituir o nome do autor
        sed -i "s/$NOME_ANTIGO/$NOVO_NOME/g" "$ARQUIVO"
        
        # Verificar se a substituição foi feita
        if grep -q "$NOVO_NOME" "$ARQUIVO"; then
            echo -e "  ✅ Nome alterado com sucesso em lab$i"
        else
            echo -e "  ⚠️  Nome não encontrado em lab$i (verificar formato)"
        fi
    else
        echo -e "  ⚠️  Arquivo $ARQUIVO não encontrado"
    fi
done

echo -e "${AMARELO}========================================${SEM_COR}"
echo -e "${VERDE}Processo concluído!${SEM_COR}"
echo -e "${AMARELO}Backups salvos como *.bak${SEM_COR}"
