# Makefile para 8 laboratórios
GREEN = \033[0;32m
BLUE = \033[0;34m
YELLOW = \033[1;33m
RED = \033[0;31m
NC = \033[0m

LABS = 01 02 03 04 05 06 07 08

all:
	@echo "$(YELLOW)=========================================$(NC)"
	@echo "$(YELLOW)Gerando todos os laboratórios...$(NC)"
	@echo "$(YELLOW)=========================================$(NC)"
	@for lab in $(LABS); do \
		$(MAKE) lab$$lab --no-print-directory; \
	done
	@echo "$(GREEN)=========================================$(NC)"
	@echo "$(GREEN)✅ Todos os 8 laboratórios processados!$(NC)"
	@echo "$(GREEN)=========================================$(NC)"

lab01:
	@echo "$(BLUE)----------------------------------------$(NC)"
	@echo "$(BLUE)Processando laboratório 01...$(NC)"
	@echo "$(BLUE)----------------------------------------$(NC)"
	cd labs/lab01 && \
	echo "$(BLUE)   📄 Gerando PDF...$(NC)" && \
	pandoc lab01.md -o lab01.pdf --pdf-engine=xelatex -V mainfont="DejaVu Sans" && \
	echo "$(BLUE)   📄 Gerando DOCX...$(NC)" && \
	pandoc lab01.md -o lab01.docx && \
	echo "$(GREEN)   ✅ Laboratório 01 concluído!$(NC)"

lab02:
	@echo "$(BLUE)----------------------------------------$(NC)"
	@echo "$(BLUE)Processando laboratório 02...$(NC)"
	@echo "$(BLUE)----------------------------------------$(NC)"
	cd labs/lab02 && \
	echo "$(BLUE)   📄 Gerando PDF...$(NC)" && \
	pandoc lab02.md -o lab02.pdf --pdf-engine=xelatex -V mainfont="DejaVu Sans" && \
	echo "$(BLUE)   📄 Gerando DOCX...$(NC)" && \
	pandoc lab02.md -o lab02.docx && \
	echo "$(GREEN)   ✅ Laboratório 02 concluído!$(NC)"

lab03:
	@echo "$(BLUE)----------------------------------------$(NC)"
	@echo "$(BLUE)Processando laboratório 03...$(NC)"
	@echo "$(BLUE)----------------------------------------$(NC)"
	cd labs/lab03 && \
	echo "$(BLUE)   📄 Gerando PDF...$(NC)" && \
	pandoc lab03.md -o lab03.pdf --pdf-engine=xelatex -V mainfont="DejaVu Sans" && \
	echo "$(BLUE)   📄 Gerando DOCX...$(NC)" && \
	pandoc lab03.md -o lab03.docx && \
	echo "$(GREEN)   ✅ Laboratório 03 concluído!$(NC)"

lab04:
	@echo "$(BLUE)----------------------------------------$(NC)"
	@echo "$(BLUE)Processando laboratório 04...$(NC)"
	@echo "$(BLUE)----------------------------------------$(NC)"
	cd labs/lab04 && \
	echo "$(BLUE)   📄 Gerando PDF...$(NC)" && \
	pandoc lab04.md -o lab04.pdf --pdf-engine=xelatex -V mainfont="DejaVu Sans" && \
	echo "$(BLUE)   📄 Gerando DOCX...$(NC)" && \
	pandoc lab04.md -o lab04.docx && \
	echo "$(GREEN)   ✅ Laboratório 04 concluído!$(NC)"

lab05:
	@echo "$(BLUE)----------------------------------------$(NC)"
	@echo "$(BLUE)Processando laboratório 05...$(NC)"
	@echo "$(BLUE)----------------------------------------$(NC)"
	cd labs/lab05 && \
	echo "$(BLUE)   📄 Gerando PDF...$(NC)" && \
	pandoc lab05.md -o lab05.pdf --pdf-engine=xelatex -V mainfont="DejaVu Sans" && \
	echo "$(BLUE)   📄 Gerando DOCX...$(NC)" && \
	pandoc lab05.md -o lab05.docx && \
	echo "$(GREEN)   ✅ Laboratório 05 concluído!$(NC)"

lab06:
	@echo "$(BLUE)----------------------------------------$(NC)"
	@echo "$(BLUE)Processando laboratório 06...$(NC)"
	@echo "$(BLUE)----------------------------------------$(NC)"
	cd labs/lab06 && \
	echo "$(BLUE)   📄 Gerando PDF...$(NC)" && \
	pandoc lab06.md -o lab06.pdf --pdf-engine=xelatex -V mainfont="DejaVu Sans" && \
	echo "$(BLUE)   📄 Gerando DOCX...$(NC)" && \
	pandoc lab06.md -o lab06.docx && \
	echo "$(GREEN)   ✅ Laboratório 06 concluído!$(NC)"

lab07:
	@echo "$(BLUE)----------------------------------------$(NC)"
	@echo "$(BLUE)Processando laboratório 07...$(NC)"
	@echo "$(BLUE)----------------------------------------$(NC)"
	cd labs/lab07 && \
	echo "$(BLUE)   📄 Gerando PDF...$(NC)" && \
	pandoc lab07.md -o lab07.pdf --pdf-engine=xelatex -V mainfont="DejaVu Sans" && \
	echo "$(BLUE)   📄 Gerando DOCX...$(NC)" && \
	pandoc lab07.md -o lab07.docx && \
	echo "$(GREEN)   ✅ Laboratório 07 concluído!$(NC)"

lab08:
	@echo "$(BLUE)----------------------------------------$(NC)"
	@echo "$(BLUE)Processando laboratório 08...$(NC)"
	@echo "$(BLUE)----------------------------------------$(NC)"
	cd labs/lab08 && \
	echo "$(BLUE)   📄 Gerando PDF...$(NC)" && \
	pandoc lab08.md -o lab08.pdf --pdf-engine=xelatex -V mainfont="DejaVu Sans" && \
	echo "$(BLUE)   📄 Gerando DOCX...$(NC)" && \
	pandoc lab08.md -o lab08.docx && \
	echo "$(GREEN)   ✅ Laboratório 08 concluído!$(NC)"

clean:
	@echo "$(YELLOW)🧹 Limpando arquivos gerados...$(NC)"
	@find labs -name "*.pdf" -o -name "*.docx" 2>/dev/null | xargs rm -f
	@echo "$(GREEN)✅ Limpeza concluída!$(NC)"

status:
	@echo "$(BLUE)=========================================$(NC)"
	@echo "$(BLUE)Status dos laboratórios:$(NC)"
	@echo "$(BLUE)=========================================$(NC)"
	@for i in 01 02 03 04 05 06 07 08; do \
		if [ -f "labs/lab$$i/lab$$i.md" ]; then \
			echo "$(GREEN)✅ lab$$i: encontrado$(NC)"; \
		else \
			echo "$(RED)❌ lab$$i: não encontrado$(NC)"; \
		fi; \
	done

help:
	@echo "Comandos disponíveis:"
	@echo "  make all     - Gerar todos os laboratórios"
	@echo "  make lab01   - Gerar laboratório 01"
	@echo "  make lab02   - Gerar laboratório 02"
	@echo "  make lab03   - Gerar laboratório 03"
	@echo "  make lab04   - Gerar laboratório 04"
	@echo "  make lab05   - Gerar laboratório 05"
	@echo "  make lab06   - Gerar laboratório 06"
	@echo "  make lab07   - Gerar laboratório 07"
	@echo "  make lab08   - Gerar laboratório 08"
	@echo "  make status  - Mostrar status"
	@echo "  make clean   - Limpar arquivos"
	@echo "  make help    - Mostrar ajuda"

.PHONY: all clean help status lab01 lab02 lab03 lab04 lab05 lab06 lab07 lab08
