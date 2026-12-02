#Config. instructions for creating net2008-pa3:1.0 Docker image

#Specifies base image 
FROM python:3.12-slim

#Specifies working dir in the image
WORKDIR /app

#Copies python script from build context (app/) into working directory of Docker image (/app)
COPY logsum.py .

#Creates non root user with a home directory
RUN useradd -m appuser

#Creates /out directory in Docker image and specifies group and owner as appuser
RUN mkdir -p /out && chown appuser:appuser /out

#switches user
USER appuser

#Runs automatically whenever a container is started fron the image. logsum.py script is ran with Python interpretor.
ENTRYPOINT ["python", "logsum.py"]


