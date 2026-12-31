# Dockerfile

# ---------- Estágio 1: instala as dependências ----------
FROM python:3.12-slim AS builder

WORKDIR /build

# Ambiente virtual isolado, fácil de copiar para a imagem final
RUN python -m venv /opt/venv
ENV PATH="/opt/venv/bin:$PATH"

# Copiado antes do código: o cache só é refeito se as dependências mudarem
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

# ---------- Estágio 2: imagem de produção ----------
FROM python:3.12-slim

# Sem arquivos .pyc e com logs enviados direto para stdout/stderr
ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    PATH="/opt/venv/bin:$PATH"

# UID numérico permite ao Kubernetes validar runAsNonRoot
RUN groupadd --gid 10001 lift \
    && useradd --uid 10001 --gid 10001 --no-create-home --shell /usr/sbin/nologin lift

WORKDIR /app

COPY --from=builder /opt/venv /opt/venv

# Só o código de execução; pertence ao root, então o processo não o altera
COPY app.py .
COPY lib/ ./lib/

USER 10001:10001

# DATABASE_URL e API_KEY são obrigatórias e devem vir do Kubernetes (Secret)
EXPOSE 8080

# Exec form: o gunicorn é o PID 1 e recebe o SIGTERM
CMD ["gunicorn", "--bind", "0.0.0.0:8080", "--workers", "4", "app:app"]