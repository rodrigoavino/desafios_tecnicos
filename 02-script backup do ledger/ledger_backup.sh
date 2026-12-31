#!/usr/bin/env bash
#
# ledger-backup.sh - Backup diário do Ledger (PostgreSQL) para o S3
#
# Requer: pg_dump, gzip, aws, flock e a variável PGPASSWORD
# Exit codes:
#   0 sucesso              3 falha no dump ou na compactação
#   1 erro inesperado      4 falha no upload
#   2 falha no pré-voo     5 falha na retenção

set -Eeuo pipefail
umask 077   # dump e log legíveis só pelo dono

# ---------- Configuração ----------
readonly DB_HOST="ledger-db.internal.hvt.io"
readonly DB_PORT="5432"
readonly DB_NAME="ledger_prod"
readonly DB_USER="backup_user"
readonly S3_BUCKET="hvt-ledger-backups"
readonly RETENTION_DAYS=30
readonly WORK_DIR="/var/backups/ledger"
readonly LOG_FILE="/var/log/ledger-backup.log"
readonly MIN_FREE_GB=20   # dump médio de ~12 GB mais folga
export AWS_DEFAULT_REGION="us-east-1"

TIMESTAMP="$(date -u +%Y%m%dT%H%M%SZ)"
readonly TIMESTAMP
readonly FILE_NAME="${DB_NAME}_${TIMESTAMP}.sql.gz"
readonly FILE_PATH="${WORK_DIR}/${FILE_NAME}"

# ---------- Funções ----------
log() {
  printf '%s [%s] %s\n' "$(date -u +%Y-%m-%dT%H:%M:%SZ)" "$1" "$2" >> "$LOG_FILE"
}

die() {
  log "ERROR" "$2"
  exit "$1"
}

# Executa em qualquer saída: remove o dump local e registra o resultado
finish() {
  local code=$?
  rm -f -- "$FILE_PATH"
  if (( code == 0 )); then
    log "INFO" "Backup finalizado com sucesso"
  else
    log "ERROR" "Backup finalizado com falha (exit code ${code})"
  fi
}

preflight() {
  local cmd free_gb
  for cmd in pg_dump gzip aws flock; do
    command -v "$cmd" > /dev/null || die 2 "Comando ausente: ${cmd}"
  done
  [[ -n "${PGPASSWORD:-}" ]] || die 2 "PGPASSWORD não definida"
  [[ -w "$WORK_DIR" ]] || die 2 "Sem escrita em ${WORK_DIR}"

  # Impede duas execuções simultâneas
  exec 9> "${WORK_DIR}/.lock"
  flock -n 9 || die 2 "Outra execução em andamento"

  free_gb="$(df --output=avail -BG "$WORK_DIR" | tail -n 1 | tr -dc '0-9')"
  (( free_gb >= MIN_FREE_GB )) || die 2 "Espaço insuficiente: ${free_gb} GB livres"
}

create_dump() {
  log "INFO" "Iniciando dump de ${DB_NAME}"
  # pipefail faz a falha do pg_dump derrubar o pipeline inteiro
  pg_dump --host="$DB_HOST" --port="$DB_PORT" --username="$DB_USER" \
    --no-password "$DB_NAME" 2>> "$LOG_FILE" \
    | gzip > "$FILE_PATH" 2>> "$LOG_FILE" \
    || die 3 "Falha no pg_dump ou no gzip"
  gzip -t "$FILE_PATH" 2>> "$LOG_FILE" || die 3 "Arquivo compactado corrompido"
  log "INFO" "Dump concluído: ${FILE_NAME} ($(du -h "$FILE_PATH" | cut -f1))"
}

upload_dump() {
  aws s3 cp "$FILE_PATH" "s3://${S3_BUCKET}/${FILE_NAME}" \
    --only-show-errors >> "$LOG_FILE" 2>&1 \
    || die 4 "Falha no upload para s3://${S3_BUCKET}"
  log "INFO" "Upload concluído: s3://${S3_BUCKET}/${FILE_NAME}"
}

# Só considera arquivos com o padrão de nome deste script
apply_retention() {
  local cutoff keys key removed=0
  local pattern="^${DB_NAME}_([0-9]{8})T[0-9]{6}Z\.sql\.gz$"
  cutoff="$(date -u -d "${RETENTION_DAYS} days ago" +%Y%m%d)"

  keys="$(aws s3api list-objects-v2 --bucket "$S3_BUCKET" \
    --prefix "${DB_NAME}_" --query 'Contents[].[Key]' \
    --output text 2>> "$LOG_FILE")" || die 5 "Falha ao listar o bucket"

  while IFS= read -r key; do
    [[ "$key" =~ $pattern ]] || continue
    if (( BASH_REMATCH[1] < cutoff )); then
      aws s3 rm "s3://${S3_BUCKET}/${key}" --only-show-errors \
        >> "$LOG_FILE" 2>&1 || die 5 "Falha ao remover ${key}"
      log "INFO" "Backup expirado removido: ${key}"
      removed=$(( removed + 1 ))
    fi
  done <<< "$keys"
  log "INFO" "Retenção de ${RETENTION_DAYS} dias aplicada: ${removed} removido(s)"
}

# ---------- Execução ----------
trap finish EXIT
log "INFO" "Backup iniciado"
preflight
create_dump
upload_dump
apply_retention   # só chega aqui se o backup novo já estiver no S3
