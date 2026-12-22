ARG FRONTEND_IMAGE=python:3.12-alpine
FROM ${FRONTEND_IMAGE}
USER root
WORKDIR /app
COPY server.py index.html style.css app.js ./
RUN python3 -m py_compile server.py
USER 10001:10001
EXPOSE 8080
ENTRYPOINT ["python3", "/app/server.py"]
