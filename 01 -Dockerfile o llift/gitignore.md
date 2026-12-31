# .dockerignore

# Bloqueia tudo e libera só o necessário (evita vazar .env, .git e tests/)
*
!app.py
!requirements.txt
!lib/
**/__pycache__/
**/*.pyc