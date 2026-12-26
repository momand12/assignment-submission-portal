FROM python:3.12-slim

WORKDIR /app

COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

COPY . .

ENV DATA_DIR=/data
ENV PORT=5000

RUN mkdir -p /data

EXPOSE 5000

CMD ["python", "app.py"]