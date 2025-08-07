# syntax=docker/dockerfile:1.4

# ---- Builder Stage ----
# This stage downloads source code and data, keeping build tools out of the final image.
FROM python:3.10-alpine AS builder

WORKDIR /app

# Install git and curl to fetch source and data.
RUN apk add --no-cache git curl

# Clone the repository and download the dataset.
RUN git clone https://github.com/aiben-ch/EESE . && \
    curl -L https://huggingface.co/datasets/AIBench/EESE/resolve/main/EESE.jsonl -o EESE_new.jsonl


# ---- Final Stage ----
# This is the lean, final production image.
FROM python:3.10-alpine

WORKDIR /app

# Copy requirements and install dependencies first to leverage Docker layer caching.
# This layer is only rebuilt when requirements.txt changes.
COPY --from=builder /app/requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

# Copy the application code and data from the builder stage.
# This excludes the .git directory and build tools like git and curl.
COPY --from=builder /app .

# Create directories for logs and results as the application expects them to exist.
RUN mkdir log results

# Set the default command to run the main evaluation script.
CMD ["python", "main.py"]