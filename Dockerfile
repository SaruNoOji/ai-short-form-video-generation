ARG N8N_VERSION=2.29.8

FROM mwader/static-ffmpeg:7.1.1 AS ffmpeg

FROM docker.n8n.io/n8nio/n8n:${N8N_VERSION}
USER root
COPY --from=ffmpeg /ffmpeg /usr/local/bin/ffmpeg
COPY --from=ffmpeg /ffprobe /usr/local/bin/ffprobe
RUN chmod 0755 /usr/local/bin/ffmpeg /usr/local/bin/ffprobe \
    && mkdir -p /files \
    && chown node:node /files
USER node
