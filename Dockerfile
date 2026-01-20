FROM python:3.11-slim

WORKDIR /app

ARG USER_ID
ARG GROUP_ID
RUN groupadd -g $GROUP_ID appuser 2>/dev/null || true && \
    useradd -m -u $USER_ID -g $GROUP_ID appuser

# Install LaTeX and required tools
RUN sed -i 's/Components: main/Components: main contrib non-free non-free-firmware/' /etc/apt/sources.list.d/debian.sources

RUN apt-get update && \
    # Pre-accept Microsoft Core Fonts EULA
    echo "ttf-mscorefonts-installer msttcorefonts/accepted-mscorefonts-eula select true" | debconf-set-selections && \
    apt-get install -y --no-install-recommends \
        # Fonts
        ttf-mscorefonts-installer \
        fonts-font-awesome \
        fontconfig \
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
    # Update font cache and clean up
    && fc-cache -f -v \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*

USER appuser

CMD ["/bin/bash", "-i"]