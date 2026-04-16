FROM ubuntu:24.04

ENV DEBIAN_FRONTEND=noninteractive
RUN echo "APT::Get::Assume-Yes \"true\";" > /etc/apt/apt.conf.d/90assumeyes

RUN apt-get update && apt-get install -y --no-install-recommends \
    apt-transport-https \
    ca-certificates \
    wget \
    curl \
    jq \
    git \
    software-properties-common \
    iputils-ping \
    libcurl4t64 \
    libicu74 \
    netcat-openbsd \
    zip \
    unzip \
    && rm -rf /var/lib/apt/lists/*

COPY ./scripts /tmp/scripts
RUN chmod +x /tmp/scripts/*.sh

RUN /tmp/scripts/install_powershell.sh
RUN /tmp/scripts/install_python.sh
RUN /tmp/scripts/install_azcli.sh
RUN /tmp/scripts/install_docker_cli.sh

WORKDIR /azp

COPY ./start.sh .
RUN chmod +x start.sh

CMD ["./start.sh"]
