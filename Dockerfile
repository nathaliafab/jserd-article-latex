FROM python:3.11-slim

WORKDIR /app

ARG USER_ID
ARG GROUP_ID
RUN groupadd -g $GROUP_ID appuser 2>/dev/null || true && \
    useradd -m -u $USER_ID -g $GROUP_ID appuser

# Install LaTeX and required tools
RUN apt-get update && \
    apt-get install -y --no-install-recommends \
        # LaTeX essentials
        texlive-latex-base \
        texlive-latex-recommended \
        texlive-latex-extra \
        texlive-fonts-recommended \
        texlive-fonts-extra \
        texlive-bibtex-extra \
        texlive-science \
        texlive-publishers \
        texlive-plain-generic \
        texlive-luatex \
        texlive-xetex \
        texlive-lang-portuguese \
        texlive-lang-english \
        biber \
        # Build tools
        make \
        latexmk \
        # Spell checking
        hunspell \
        hunspell-pt-br \
        hunspell-en-us \
        # PDF utilities for word count
        poppler-utils \
        # Basic utilities
        findutils \
        grep \
        tar \
        gzip \
        # Clean up
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*

USER appuser

CMD ["/bin/bash", "-i"]