FROM ubuntu:22.04

WORKDIR /opt/cobrix

RUN apt-get update \
 && apt-get install -y gnucobol wget \
 && rm -rf /var/lib/apt/lists/*

COPY . .

RUN cobc -x -free -I src/copybooks -o /usr/local/bin/cobrix-claims-batch src/provision-check.cob

ENV LEGACY_BATCH_KEY=batch-live-container-EXAMPLE

CMD ["/usr/local/bin/cobrix-claims-batch", "authorize", "CLM-1001", "night-shift"]
