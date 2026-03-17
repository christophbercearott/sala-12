FROM shaoguo/faster_liveportrait:v3

ENV DEBIAN_FRONTEND=noninteractive
ENV PYTHONUNBUFFERED=1

# Clone FasterLivePortrait source code
RUN cd /root && git clone --depth 1 https://github.com/warmshao/FasterLivePortrait.git

WORKDIR /root/FasterLivePortrait

# Install deps
RUN /root/miniconda3/bin/pip install --no-cache-dir \
    fastapi uvicorn python-multipart "huggingface_hub[cli]"

# Copy our files
COPY api.py /root/FasterLivePortrait/api_sala12.py
COPY download_models.py /root/FasterLivePortrait/download_models.py
COPY entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh

EXPOSE 7860
# Models download at startup (volume mounted), then start API
CMD ["/entrypoint.sh"]
