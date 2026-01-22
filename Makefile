# LaTeX Makefile
SHELL := /bin/bash
.DEFAULT_GOAL := build
MAKEFLAGS += --no-print-directory

# Configurações
MAIN     ?= main
OUTDIR   ?= output
BIB_FILE ?= final-bib.bib
LATEX    ?= xelatex
BIBTEX   ?= bibtex
LATEXMK  ?= latexmk
LATEX_OPTS ?= -interaction=nonstopmode -halt-on-error -file-line-error -synctex=1

TEX_FILES := $(shell find . -name "*.tex" -not -path "./$(OUTDIR)/*" 2>/dev/null)
BIB_FILES := $(wildcard *.bib)

# Detecção do sistema
UNAME_S := $(shell uname -s 2>/dev/null || echo "Unknown")
IS_WSL  := $(shell grep -qi microsoft /proc/version 2>/dev/null && echo "true" || echo "false")

ifeq ($(OS),Windows_NT)
    OPEN_CMD := start
    NULL_DEV := NUL
    COPY_CMD := copy
else ifeq ($(UNAME_S),Linux)
    ifeq ($(IS_WSL),true)
        OPEN_CMD := cmd.exe /c start
    else
        OPEN_CMD := xdg-open
    endif
    NULL_DEV := /dev/null
    COPY_CMD := cp
else ifeq ($(UNAME_S),Darwin)
    OPEN_CMD := open
    NULL_DEV := /dev/null
    COPY_CMD := cp
else
    OPEN_CMD := echo "PDF gerado: output/main.pdf"
    NULL_DEV := /dev/null
    COPY_CMD := cp
endif

PDFVIEWER ?= $(OPEN_CMD)

# Cores
ifneq ($(TERM),)
    ifneq ($(TERM),dumb)
        GREEN  := \033[32m
        YELLOW := \033[33m
        RED    := \033[31m
        BLUE   := \033[34m
        CYAN   := \033[36m
        RESET  := \033[0m
    endif
endif

GREEN  ?=
YELLOW ?=
RED    ?=
BLUE   ?=
CYAN   ?=
RESET  ?=

# Comandos
.PHONY: build help draft watch view clean info backup spellcheck debug b d w v c s

help:
	@echo -e "$(BLUE)LaTeX Makefile$(RESET)"
	@echo ""
	@echo -e "$(GREEN)Compilação:$(RESET)"
	@echo -e "  $(CYAN)build$(RESET) ($(CYAN)b$(RESET))     - Compilação completa com bibliografia"
	@echo -e "  $(CYAN)draft$(RESET) ($(CYAN)d$(RESET))     - Compilação rápida (sem bibliografia)"
	@echo -e "  $(CYAN)watch$(RESET) ($(CYAN)w$(RESET))     - Recompila automaticamente"
	@echo ""
	@echo -e "$(GREEN)Utilitários:$(RESET)"
	@echo -e "  $(CYAN)view$(RESET) ($(CYAN)v$(RESET))      - Abrir PDF"
	@echo -e "  $(CYAN)clean$(RESET) ($(CYAN)c$(RESET))     - Limpar arquivos temporários"
	@echo -e "  $(CYAN)info$(RESET)         - Informações e estatísticas do projeto"
	@echo -e "  $(CYAN)backup$(RESET)       - Criar backup"
	@echo -e "  $(CYAN)spellcheck$(RESET) ($(CYAN)s$(RESET)) - Verificar ortografia"
	@echo -e "  $(CYAN)debug$(RESET)        - Compilação com output completo"
	@echo ""

# Verificação de dependências
check:
	@if ! command -v pdflatex >/dev/null 2>&1; then \
		echo -e "$(RED)Erro: pdflatex não encontrado$(RESET)"; \
		exit 1; \
	fi
	@if ! command -v bibtex >/dev/null 2>&1; then \
		echo -e "$(RED)Erro: bibtex não encontrado$(RESET)"; \
		exit 1; \
	fi

# Compilação completa
build: check
	@if [ -f "$(OUTDIR)/$(MAIN).pdf" ] && [ "$(OUTDIR)/$(MAIN).pdf" -nt $(MAIN).tex ] && \
	   ([ ! -f "$(BIB_FILE)" ] || [ "$(OUTDIR)/$(MAIN).pdf" -nt "$(BIB_FILE)" ]) && \
	   ! find sections/ -name "*.tex" -newer "$(OUTDIR)/$(MAIN).pdf" 2>/dev/null | grep -q .; then \
		echo -e "$(GREEN)PDF já atualizado$(RESET)"; \
	else \
		$(MAKE) --no-print-directory $(OUTDIR)/$(MAIN).pdf; \
	fi

$(OUTDIR)/$(MAIN).pdf: $(TEX_FILES) $(BIB_FILES)
	@echo -e "$(BLUE)Compilando $(MAIN).tex...$(RESET)"
	@mkdir -p $(OUTDIR)
	@if ! $(LATEX) $(LATEX_OPTS) -output-directory=$(OUTDIR) $(MAIN).tex > $(NULL_DEV) 2>&1; then \
		echo -e "$(RED)Erro na compilação$(RESET)"; \
		$(LATEX) $(LATEX_OPTS) -output-directory=$(OUTDIR) $(MAIN).tex 2>&1 | tail -20; \
		exit 1; \
	fi
	@if [ -f "$(BIB_FILE)" ] && [ -s "$(BIB_FILE)" ]; then \
		echo -e "$(YELLOW)Processando bibliografia...$(RESET)"; \
		$(COPY_CMD) $(BIB_FILE) $(OUTDIR)/ 2>/dev/null || cp $(BIB_FILE) $(OUTDIR)/; \
		cd $(OUTDIR) && $(BIBTEX) $(MAIN) > $(NULL_DEV) 2>&1 || true; \
		cd .. && $(LATEX) $(LATEX_OPTS) -output-directory=$(OUTDIR) $(MAIN).tex > $(NULL_DEV) 2>&1; \
		$(LATEX) $(LATEX_OPTS) -output-directory=$(OUTDIR) $(MAIN).tex > $(NULL_DEV) 2>&1; \
	fi
	@echo -e "$(GREEN)PDF compilado: $(OUTDIR)/$(MAIN).pdf$(RESET)"

# Compilação rápida
draft: check
	@echo -e "$(BLUE)Compilação rápida...$(RESET)"
	@mkdir -p $(OUTDIR)
	@if ! $(LATEX) $(LATEX_OPTS) -output-directory=$(OUTDIR) $(MAIN).tex > $(NULL_DEV) 2>&1; then \
		echo -e "$(RED)Erro na compilação$(RESET)"; \
		$(LATEX) $(LATEX_OPTS) -output-directory=$(OUTDIR) $(MAIN).tex; \
		exit 1; \
	fi
	@echo -e "$(GREEN)Draft compilado: $(OUTDIR)/$(MAIN).pdf$(RESET)"

# Modo watch
watch: check
	@echo -e "$(BLUE)Modo automático ativado (Ctrl+C para parar)$(RESET)"
	@if command -v $(LATEXMK) >/dev/null 2>&1; then \
		mkdir -p $(OUTDIR); \
		$(LATEXMK) -xelatex -pvc -interaction=nonstopmode -output-directory=$(OUTDIR) $(MAIN).tex; \
	else \
		echo -e "$(RED)latexmk necessário para modo watch$(RESET)"; \
		exit 1; \
	fi

# Visualizar PDF
view:
	@if [ ! -f "$(OUTDIR)/$(MAIN).pdf" ]; then \
		echo -e "$(YELLOW)PDF não encontrado, compilando...$(RESET)"; \
		$(MAKE) --no-print-directory build; \
	fi
	@echo -e "$(BLUE)Abrindo PDF...$(RESET)"
	@if [ -f /.dockerenv ]; then \
		echo -e "$(GREEN)🌐 Iniciando servidor web para PDF...$(RESET)"; \
		cd $(OUTDIR) && python3 -m http.server 8080 > /dev/null 2>&1 & \
		SERVER_PID=$$!; \
		sleep 2; \
		echo -e "$(CYAN)Servidor rodando em: http://localhost:8080/$(MAIN).pdf$(RESET)"; \
		if command -v cmd.exe >/dev/null 2>&1; then \
			cmd.exe /c start http://localhost:8080/$(MAIN).pdf; \
		elif command -v wslview >/dev/null 2>&1; then \
			wslview http://localhost:8080/$(MAIN).pdf; \
		else \
			echo -e "$(YELLOW)Abra no navegador: http://localhost:8080/$(MAIN).pdf$(RESET)"; \
		fi; \
		echo -e "$(CYAN)Pressione Enter para parar o servidor...$(RESET)"; \
		read; \
		kill $$SERVER_PID 2>/dev/null || true; \
	else \
		$(PDFVIEWER) "$(OUTDIR)/$(MAIN).pdf" > $(NULL_DEV) 2>&1 & \
	fi

# Limpeza
clean:
	@echo -e "$(YELLOW)Limpando arquivos temporários...$(RESET)"
	@rm -rf $(OUTDIR) 2>/dev/null || true
	@find . -name "*.aux" -o -name "*.log" -o -name "*.bbl" -o -name "*.blg" \
	        -o -name "*.out" -o -name "*.toc" -o -name "*.synctex.gz" \
	        | xargs rm -f 2>/dev/null || true
	@echo -e "$(GREEN)Limpeza concluída$(RESET)"

# Informações do projeto
info:
	@if [ ! -f "$(OUTDIR)/$(MAIN).pdf" ]; then \
		echo -e "$(YELLOW)PDF não encontrado, compilando...$(RESET)"; \
		$(MAKE) --no-print-directory build; \
	fi
	@echo -e "$(BLUE)Informações do Projeto$(RESET)"
	@echo -e "$(CYAN)Arquivo principal:$(RESET) $(MAIN).tex"
	@echo -e "$(CYAN)Bibliografia:$(RESET)      $(BIB_FILE)"
	@echo -e "$(CYAN)Diretório saída:$(RESET)   $(OUTDIR)/"
	@echo -e "$(CYAN)Arquivos .tex:$(RESET)     $(words $(TEX_FILES))"
	@if [ -f "$(OUTDIR)/$(MAIN).pdf" ]; then \
		SIZE=$$(ls -lh $(OUTDIR)/$(MAIN).pdf 2>/dev/null | awk '{print $$5}' || echo "N/A"); \
		echo -e "$(CYAN)PDF atual:$(RESET)         $$SIZE"; \
	else \
		echo -e "$(CYAN)PDF atual:$(RESET)         $(RED)Não compilado$(RESET)"; \
	fi
	@echo ""
	@echo -e "$(BLUE)Estatísticas do Documento$(RESET)"
	@if command -v pdftotext >/dev/null 2>&1; then \
		WORDS=$$(pdftotext $(OUTDIR)/$(MAIN).pdf - 2>/dev/null | wc -w); \
		CHARS=$$(pdftotext $(OUTDIR)/$(MAIN).pdf - 2>/dev/null | wc -c); \
		echo -e "$(CYAN)Palavras:$(RESET)          $$WORDS"; \
		echo -e "$(CYAN)Caracteres:$(RESET)        $$CHARS"; \
	else \
		APPROX=$$(cat $(TEX_FILES) | sed 's/[{}\\]/ /g' | wc -w); \
		echo -e "$(CYAN)Palavras (aprox):$(RESET)  $$APPROX"; \
	fi

# Backup
backup:
	@echo -e "$(BLUE)Criando backup...$(RESET)"
	@BACKUP_NAME="backup_$$(date +%Y%m%d_%H%M%S).tar.gz"; \
	tar -czf "$$BACKUP_NAME" \
		--exclude="$(OUTDIR)" \
		--exclude="*.log" \
		--exclude="*.aux" \
		--exclude="*~" \
		. 2>/dev/null; \
	SIZE=$$(ls -lh "$$BACKUP_NAME" | awk '{print $$5}'); \
	echo -e "$(GREEN)Backup criado: $$BACKUP_NAME ($$SIZE)$(RESET)"

# Verificação ortográfica
spellcheck:
	@if ! command -v hunspell >/dev/null 2>&1; then \
		echo -e "$(RED)hunspell não encontrado$(RESET)"; \
		echo -e "$(YELLOW)Instalação:$(RESET)"; \
		echo "  Ubuntu/Debian: sudo apt install hunspell hunspell-pt-br hunspell-en-us"; \
		echo "  macOS: brew install hunspell"; \
		exit 1; \
	fi
	@echo -e "$(BLUE)Verificando ortografia...$(RESET)"
	@mkdir -p /tmp 2>/dev/null || true
	@if hunspell -d pt_BR -l $(TEX_FILES) 2>/dev/null | sort | uniq > /tmp/erros_pt.txt; then \
		PT_ERRORS=$$(wc -l < /tmp/erros_pt.txt); \
		echo -e "$(CYAN)Palavras não reconhecidas em PT-BR: $$PT_ERRORS$(RESET)"; \
	else \
		touch /tmp/erros_pt.txt; \
		PT_ERRORS=0; \
	fi
	@if hunspell -d en_US -l $(TEX_FILES) 2>/dev/null | sort | uniq > /tmp/erros_en.txt; then \
		EN_ERRORS=$$(wc -l < /tmp/erros_en.txt); \
		echo -e "$(CYAN)Palavras não reconhecidas em EN-US: $$EN_ERRORS$(RESET)"; \
	else \
		touch /tmp/erros_en.txt; \
		EN_ERRORS=0; \
	fi
	@if [ -s /tmp/erros_pt.txt ] && [ -s /tmp/erros_en.txt ]; then \
		UNKNOWN_BOTH=$$(comm -12 /tmp/erros_pt.txt /tmp/erros_en.txt | wc -l); \
		echo -e "$(RED)Palavras desconhecidas em ambos idiomas: $$UNKNOWN_BOTH$(RESET)"; \
		if [ $$UNKNOWN_BOTH -gt 0 ]; then \
			echo -e "$(YELLOW)Possíveis erros:$(RESET)"; \
			comm -12 /tmp/erros_pt.txt /tmp/erros_en.txt | \
				while read word; do echo "  • $$word"; done; \
		else \
			echo -e "$(GREEN)Nenhuma palavra suspeita encontrada$(RESET)"; \
		fi; \
	fi
	@rm -f /tmp/erros_pt.txt /tmp/erros_en.txt 2>/dev/null || true
	@echo -e "$(GREEN)Verificação concluída$(RESET)"

# Compilação debug
debug: check
	@echo -e "$(BLUE)Compilação DEBUG$(RESET)"
	@mkdir -p $(OUTDIR)
	@$(LATEX) $(LATEX_OPTS) -output-directory=$(OUTDIR) $(MAIN).tex
	@if [ -f "$(BIB_FILE)" ] && [ -s "$(BIB_FILE)" ]; then \
		$(COPY_CMD) $(BIB_FILE) $(OUTDIR)/ 2>/dev/null || cp $(BIB_FILE) $(OUTDIR)/; \
		cd $(OUTDIR) && $(BIBTEX) $(MAIN); \
		cd .. && $(LATEX) $(LATEX_OPTS) -output-directory=$(OUTDIR) $(MAIN).tex; \
		$(LATEX) $(LATEX_OPTS) -output-directory=$(OUTDIR) $(MAIN).tex; \
	fi
	@echo -e "$(GREEN)Compilação debug concluída$(RESET)"

# Aliases
b: build
d: draft
w: watch
v: view
c: clean
s: spellcheck

$(OUTDIR):
	@mkdir -p $@
