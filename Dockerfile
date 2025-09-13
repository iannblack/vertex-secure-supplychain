FROM python:3.11-slim
ENV PYTHONDONTWRITEBYTECODE=1 PYTHONUNBUFFERED=1
WORKDIR /app
COPY src/requirements.txt /app/
RUN pip install --no-cache-dir -r requirements.txt
COPY src/ /app/
ENTRYPOINT ["python", "train.py"]
