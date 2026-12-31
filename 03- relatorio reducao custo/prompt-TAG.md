[TASK]
Analise o breakdown de custos AWS do último mês da Hill Valley Tech e produza um
relatório de oportunidades de economia para Goldie Wilson, a CEO, que avalia
decisões por custo e crescimento e não tem perfil técnico.

servico,categoria,custo_mensal_usd,uso_medio_pct,observacao
EC2 reservada,compute,4200,72,contrato de 1 ano
EC2 on-demand,compute,8200,45,workloads variaveis
EKS,compute,6700,58,3 clusters
RDS PostgreSQL,databases,8200,62,multi-AZ
ElastiCache Redis,databases,2100,40,cluster de producao
S3 Standard,storage,3100,,5 buckets principais
EBS gp3,storage,1600,68,volumes de producao
CloudWatch Logs,observability,2800,,retencao de 90 dias
CloudWatch Metrics,observability,900,,
Data Transfer Out,network,1900,,trafego entre regioes
NAT Gateway,network,1200,,3 gateways ativos
Lambda,compute,900,30,~12M invocacoes/mes

[ACTION]
1. Some a conta total e calcule quanto representam 15% dela em USD por mês.
2. Identifique as oportunidades usando o uso médio e a observação de cada linha.
   Descarte as que não se sustentam e diga por quê.
3. Para cada oportunidade, estime a economia mensal em USD, declare o percentual
   de redução assumido e calcule: economia / conta total x 100.
4. Classifique o esforço em baixo, médio ou alto e liste riscos e pré-requisitos.
5. Ordene por impacto, da maior para a menor economia, em uma tabela com:
   prioridade, oportunidade, economia (USD/mês), % da conta total, esforço,
   riscos e pré-requisitos.
6. Agrupe as ações em ondas de execução com a economia acumulada, mostrando em
   que ponto a meta é atingida.
7. Aponte o que precisa ser validado. Não trate estimativa como dado do CSV nem
   conte a mesma economia duas vezes.
Escreva em português, abrindo com a conclusão em até três frases.

[GOAL]
Dar à Goldie um plano que reduza o custo cloud mensal em pelo menos 15% até o fim
do próximo trimestre, sem degradar o SLA. Não proponha nada que remova
redundância de produção, como o Multi-AZ do RDS. Se as oportunidades não somarem
15%, diga isso claramente e informe quanto falta.