# AI-generated deployment configuration
FROM python:3.12-slim
WORKDIR /app
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt
COPY app/ app/
COPY sql/ sql/
EXPOSE 8080
CMD ["sh","-c","streamlit run app/dashboard.py --server.address=0.0.0.0 --server.port=${PORT:-8080}"]
