FROM python:3.15.2

ENV PYTHONUNBUFFERED=1
WORKDIR /app
COPY app.py .

EXPOSE 8080
CMD ["python", "app.py"]
