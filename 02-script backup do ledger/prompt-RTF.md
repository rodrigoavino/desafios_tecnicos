[ROLE]
Você é um SRE sênior, especialista em PostgreSQL na AWS e em automação com Bash,
acostumado a escrever rotinas de backup que rodam sem supervisão em produção.

[TASK]
Escreva um script bash de backup diário, executado via cron, para o Ledger, um
PostgreSQL em EC2 que hoje não tem backup automatizado.

Ambiente:
- Host: ledger-db.internal.hvt.io | Porta: 5432 | Banco: ledger_prod
- Usuário: backup_user
- Senha: variável de ambiente PGPASSWORD, populada pelo AWS Secrets Manager via
  IAM role da instância
- Região AWS: us-east-1 | SO: Ubuntu 22.04 LTS
- Diretório de trabalho: /var/backups/ledger (80 GB livres)
- Tamanho médio do dump compactado: ~12 GB

O script deve:
1. Validar comandos necessários, PGPASSWORD, permissão de escrita e espaço livre.
2. Impedir duas execuções simultâneas.
3. Fazer o dump com pg_dump e compactar com gzip em pipeline, sem gravar o dump
   descompactado em disco. Falha do pg_dump deve derrubar o pipeline.
4. Validar a integridade do arquivo compactado.
5. Enviar para o bucket hvt-ledger-backups com aws s3 cp.
6. Só após o upload com sucesso, remover do S3 os backups com mais de 30 dias,
   considerando apenas arquivos com o padrão de nome deste script.
7. Remover o arquivo local ao terminar, inclusive em caso de falha.
8. Registrar cada execução em /var/log/ledger-backup.log com timestamp.
9. Sair com 0 em sucesso e com um código diferente para cada tipo de falha.

Restrições: nunca escreva a senha no script, no log ou na linha de comando, e
não use ferramentas além de pg_dump, gzip, aws cli e utilitários do Ubuntu.

[FORMAT]
Responda com um único bloco de código bash, sem texto fora dele, contendo:
- Cabeçalho com propósito, requisitos e tabela de exit codes.
- set -Eeuo pipefail e configurações em constantes no topo.
- Uma função por etapa e a execução principal no final.
- Linhas de log no padrão: TIMESTAMP_UTC [NIVEL] mensagem.
- Comentários curtos em português, só onde a decisão não for óbvia.