## Parent image
FROM python:3.10-slim

## Essential environment variables
ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1

## Work directory inside the docker container
WORKDIR /app

## Installing system dependencies
RUN apt-get update && apt-get install -y \
    build-essential \
    curl \
    libgomp1 \
    && rm -rf /var/lib/apt/lists/*

## Copying all contents from local to container
COPY . .

## Install Python dependencies
RUN pip install --upgrade pip \
 && n=0 \
 && until pip install --no-cache-dir --default-timeout=120 --retries 5 -e .; do \
      n=$((n+1)); \
      if [ "$n" -ge 5 ]; then exit 1; fi; \
      echo "pip failed, retry $n"; \
      sleep 20; \
    done

## Expose only flask port
EXPOSE 5000

## Run the Flask app
CMD ["python", "app/application.py"]


