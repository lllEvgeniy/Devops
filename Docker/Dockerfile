
FROM python:3.9-alpine

WORKDIR /app

COPY app/requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt && \
    rm -rf /tmp/* /var/tmp/* && \
    find /usr/local -type d -name __pycache__ -exec rm -r {} + 2>/dev/null || true && \
    find /usr/local -type f -name "*.pyc" -delete

COPY app/app.py .

EXPOSE 5000

CMD ["python", "app.py"]
