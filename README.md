# Assessing the Effectiveness of Large Language Models in Detecting Semantic Conflicts

Este é o repositório do meu artigo para o **[Journal of Software Engineering Research and Development (JSERD)](https://journals-sol.sbc.org.br/index.php/jserd/issue/view/457)**.

_[A versão publicada pode ser acessada aqui](https://doi.org/10.5753/jserd.2026.7565)_

## Sobre este repositório

Aqui organizo todo o código fonte do artigo em LaTeX, com controle de versão usando Git e GitHub.

Para facilitar meu fluxo de trabalho, incluí:

* Um **Makefile** com interface visual, compilação automática e verificação ortográfica
* Um `.gitignore` para ignorar os arquivos temporários que o LaTeX gera

<details>
<summary><h2 style="display: inline;">Integração Contínua (CI) com GitHub Actions</h2></summary>

Configurei workflows para automatizar a compilação e publicação do artigo:

* O artigo é compilado automaticamente a cada push ou pull request na branch `main`.
* Quando crio uma nova tag (exemplo: `v1.0`), uma release é gerada automaticamente, anexando o PDF compilado.
* O changelog dessa release é gerado automaticamente, baseado nas pull requests fechadas e organizadas por labels específicas.

### Fluxo de Release Automática com Tags

Para gerar uma nova release do artigo com o PDF anexado automaticamente, o processo é simples:

1. Crie uma tag no Git localmente seguindo o padrão `vX.Y.Z`. Por exemplo:

```bash
git tag -a v0.1.0 -m "Primeira versão oficial"
git push origin v0.1.0
````

2. O push da tag dispara o workflow no GitHub Actions, que:

* Compila o PDF do artigo.
* Cria ou atualiza um draft de release com o changelog baseado nas pull requests.
* Anexa o PDF gerado à release.
* Publica a release automaticamente.

Para que o workflow possa criar e publicar releases com anexos, é necessário garantir que o token utilizado tenha permissões de escrita:

* No repositório, vá em **Settings > Actions > General**.
* Em **Workflow permissions**, certifique-se que está selecionado **Read and write permissions**.
* Salve as alterações.

</details>

<details>
<summary><h2 style="display: inline;">Labels para o processo de escrita</h2></summary>

Uso as seguintes labels para organizar o changelog e o progresso do artigo:

* `writing` — para escrita inicial de seções e desenvolvimento de conteúdo.
* `editing` — para ajustes finos, reformulações, melhorias de texto.
* `proofreading` — para revisão final de gramática, ortografia e fluidez.
* `figures` — para criação, atualização ou melhoria de imagens, gráficos e diagramas.
* `references` — para adicionar, atualizar ou corrigir citações e bibliografia.
* `formatting` — para ajustes de formatação LaTeX, estilo e layout.
* `typos` — para correção de erros de digitação e pequenos deslizes.
* `structure` — para reorganização da estrutura do artigo, como mover seções.
* `feedback` — para implementar comentários externos (orientador, colegas).
* `cleanup` — para remoção de conteúdo redundante ou arquivos desnecessários.

</details>

## 🐋 Como usar (com Docker)

### Ubuntu/Linux/macOS

```bash
# 1. Build da imagem
docker build --build-arg USER_ID=$(id -u) --build-arg GROUP_ID=$(id -g) -t latex-ci .

# 2. Executar container (com porta para visualizar PDF)
docker run -it --rm -v $(pwd):/app -p 8080:8080 latex-ci
```

### Windows (PowerShell)

```powershell
# 1. Build da imagem
docker build --build-arg USER_ID=1000 --build-arg GROUP_ID=1000 -t latex-ci .

# 2. Executar container (com porta para visualizar PDF)
docker run -it --rm -v ${PWD}:/app -p 8080:8080 latex-ci
```

### Comandos make (dentro do container)

* **`make build`** — Compilação completa com bibliografia → `output/main.pdf`
* **`make draft`** — Compilação rápida (sem bibliografia)
* **`make watch`** — Recompila automaticamente quando arquivos mudam
* **`make view`** — Abre o PDF (funciona no host)
* **`make clean`** — Remove arquivos temporários
* **`make spellcheck`** — Verifica ortografia PT-BR e EN-US
* **`make info`** — Mostra estatísticas (páginas, palavras, tamanho)
* **`make help`** — Lista todos os comandos disponíveis
