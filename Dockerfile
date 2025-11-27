FROM nvidia/cuda:12.8.1-devel-ubuntu24.04

ARG WORKDIR_PATH="/home/vscode/pytorch-docker"

# 環境変数
ENV DEBIAN_FRONTEND=noninteractive
ENV UV_COMPILE_BYTECODE=1
ENV UV_LINK_MODE=copy

# ユーザーの作成
ARG USERNAME=vscode
ARG USER_UID=1000
ARG USER_GID=$USER_UID

# ユーザー作成・sudo付与・基本ツールのインストール
RUN apt-get update && apt-get install -y --no-install-recommends \
    curl \
    git \
    ca-certificates \
    sudo \
    build-essential \
    && userdel -r ubuntu || true \
    && groupdel ubuntu || true \
    && groupadd --gid $USER_GID $USERNAME \
    && useradd --uid $USER_UID --gid $USER_GID -m $USERNAME -s /bin/bash \
    && echo "$USERNAME ALL=(ALL) NOPASSWD:ALL" > /etc/sudoers.d/$USERNAME \
    && chmod 0440 /etc/sudoers.d/$USERNAME \
    && apt-get clean && rm -rf /var/lib/apt/lists/*

# uv のインストール
COPY --from=ghcr.io/astral-sh/uv:latest /uv /bin/uv

# ユーザー切り替え
USER $USERNAME

# 作業ディレクトリ
WORKDIR $WORKDIR_PATH

# PATHを通す
ENV PATH="$WORKDIR_PATH/.venv/bin:$PATH"

# Gitエラー回避
RUN git config --global --add safe.directory $WORKDIR_PATH

# 所有者変更後コピー
COPY --chown=$USERNAME:$USERNAME pyproject.toml uv.lock* ./

# 依存関係のインストール
RUN uv sync --no-install-project

# ソースコードのコピー
COPY --chown=$USERNAME:$USERNAME . .

# コンテナを起動したままにする
CMD ["sleep", "infinity"]