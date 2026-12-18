FROM python:3.12-slim

WORKDIR /app

COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

COPY app.py .

ARG GIT_SHA=unknown
ENV GIT_SHA=$GIT_SHA

RUN useradd --system --no-create-home app
USER app

EXPOSE 8080
CMD ["python", "app.py"]
