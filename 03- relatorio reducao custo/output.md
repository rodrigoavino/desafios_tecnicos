Relatório de redução de custos AWS

A meta de 15% é viável: ela exige cortar US$ 6.270 por mês de uma conta de US$ 41.800. As ações identificadas somam cerca de US$ 7.790 (18,6%), sem retirar redundância de produção. O resultado depende do EC2 on-demand: sem ele, o total para em 12,8%.

Oportunidades por impacto

#	Oportunidade	Redução assumida	Economia (USD/mês)	% da conta	Esforço	Riscos e pré-requisitos
1	EC2 on-demand: ajustar tamanhos, usar Spot e Savings Plans	30%	2.460	5,9%	Médio	Spot só em cargas que toleram interrupção; ajustar tamanhos antes de assumir compromisso
2	RDS: instâncias reservadas de 1 ano, mantendo Multi-AZ	15%	1.230	2,9%	Baixo	Compromisso de 1 ano; confirmar antes o tamanho ideal
3	EKS: ajustar recursos dos pods e consolidar nós	15%	1.005	2,4%	Médio	Falta de capacidade em picos; exige testes de carga
4	CloudWatch Logs: reduzir volume enviado e retenção	35%	980	2,3%	Baixo	Perda de histórico; exige aval de segurança e compliance
5	S3: mover dados pouco acessados para classes mais baratas	25%	775	1,9%	Baixo	Custo de recuperação; analisar padrões de acesso
6	ElastiCache: reduzir tamanho dos nós	20%	420	1,0%	Médio	Queda de desempenho; validar memória e picos
7	Transferência entre regiões: reduzir tráfego e comprimir dados	20%	380	0,9%	Médio	Mapear a origem do tráfego
8	NAT Gateway: usar VPC endpoints, mantendo os 3 gateways	30%	360	0,9%	Baixo	Endpoints de interface têm custo próprio
9	Lambda: ajustar a memória das funções	20%	180	0,4%	Baixo	Aumento de latência; testar função a função
	Total		7.790	18,6%		

Plano de execução

Onda	Ações	Economia	Acumulado	% acumulado
1. Baixo esforço	RDS, Logs, S3, NAT, Lambda	3.525	3.525	8,4%
2. Maior impacto	EC2 on-demand, EKS	3.465	6.990	16,7% (meta atingida)
3. Margem	ElastiCache, transferência	800	7.790	18,6%

Fora do plano: EC2 reservada (contrato vigente e bom uso), EBS (já em gp3, com 68% de uso) e CloudWatch Metrics (sem dados para estimar).

O que validar

As reduções são premissas, não dados do CSV. A meta se mantém se pelo menos 80% da economia prevista se concretizar.
Os nós do EKS podem estar também na linha de EC2 on-demand. Nesse caso, há risco de contar a mesma economia duas vezes.
Uso médio esconde picos. É preciso analisar pelo menos 30 dias antes de reduzir capacidade.