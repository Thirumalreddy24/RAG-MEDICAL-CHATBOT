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

## Copy only the dependency list first, so the install below is reused
## by later builds until requirements.txt changes
COPY requirements.txt .

## Install Python dependencies
## 1. Docker Desktop on the build PC sometimes drops the last part of a download
##    when pip keeps a connection open, so pip is set to close it after each file.
## 2. PyTorch comes from the CPU-only index. The default Linux build adds about
##    3 GB of GPU libraries that this app does not use.
## 3. The cache mount keeps downloaded packages between builds, outside the image.
RUN --mount=type=cache,target=/root/.cache/pip \
    sed -i 's/"Connection": "keep-alive"/"Connection": "close"/' \
        /usr/local/lib/python3.10/site-packages/pip/_vendor/requests/utils.py \
 && grep -q '"Connection": "close"' \
        /usr/local/lib/python3.10/site-packages/pip/_vendor/requests/utils.py \
 && pip install --default-timeout=60 --retries 10 --no-deps \
        --index-url https://download.pytorch.org/whl/cpu torch==2.14.1 \
 && pip install --default-timeout=60 --retries 10 -r requirements.txt

## Copying all contents from local to container
COPY . .

## Register the app package. Its dependencies are already installed above.
RUN pip install --no-deps --no-build-isolation -e .

## Expose only flask port
EXPOSE 5000

## Run the Flask app
CMD ["python", "app/application.py"]
