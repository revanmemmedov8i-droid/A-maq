FROM debian:bookworm-slim
RUN apt-get update && apt-get install -y --no-install-recommends \
    nodejs chromium xvfb xauth pulseaudio pulseaudio-utils ffmpeg fonts-noto-core fonts-noto-color-emoji ca-certificates \
 && rm -rf /var/lib/apt/lists/*
COPY app.js /app.js
CMD ["node", "/app.js"]
