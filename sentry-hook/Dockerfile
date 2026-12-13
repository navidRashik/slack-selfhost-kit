FROM python:3.14-alpine

WORKDIR /app
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt
COPY app.py .

EXPOSE 8123
CMD ["gunicorn", "--bind", "0.0.0.0:8123", "--workers", "2", "app:app"]
