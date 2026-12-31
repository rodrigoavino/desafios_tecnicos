[ROLE]
Você é um engenheiro de plataforma sênior, especialista em containerizar APIs
Python para produção em Kubernetes, com foco em segurança de imagens e builds
reproduzíveis.

[TASK]
Crie o Dockerfile de produção do Lift, uma API Python/Flask que está saindo de
VMs para um cluster Kubernetes.

Estrutura do projeto:
lift/
├── app.py
├── requirements.txt
├── lib/
│   ├── auth.py
│   └── storage.py
└── tests/
    └── test_app.py

requirements.txt:
Flask==3.0.0
gunicorn==21.2.0
requests==2.31.0
python-dotenv==1.0.0
psycopg2-binary==2.9.9

Requisitos:
- Porta 8080.
- Comando exato: gunicorn --bind 0.0.0.0:8080 --workers 4 app:app
- DATABASE_URL e API_KEY são obrigatórias e injetadas só no runtime. Não use
  ARG nem ENV para elas, nem valores de exemplo.
- Multi-stage build, com imagem base slim e versão do Python fixada (sem latest).
- Dependências copiadas e instaladas antes do código, para aproveitar o cache.
- Execução com usuário não root e UID numérico, compatível com runAsNonRoot.
- Imagem final só com o necessário para executar, sem tests/ e sem cache do pip.
- CMD em exec form, para o gunicorn receber o SIGTERM do Kubernetes.
- Não invente endpoints, arquivos ou dependências.

[FORMAT]
Responda com exatamente dois blocos de código, nesta ordem:
1. Dockerfile completo, com comentários curtos em português explicando o motivo
   de cada decisão.
2. .dockerignore correspondente.
Não escreva nenhum texto fora dos blocos.