# The tutor service, for any container host that adds HTTPS in front.
#   docker build -t madaniyyah-tutor services/tutor
# Keys come from the host's secret store as environment variables, never from the image.

# python:3.11-slim-bookworm (Python 3.11.18), pinned by digest
FROM python:3.11-slim-bookworm@sha256:239247b4474bd06f64928957080b8b3f0e6b889288c1d1c9cbe77ad489628254

ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    PIP_NO_CACHE_DIR=1 \
    PIP_DISABLE_PIP_VERSION_CHECK=1

WORKDIR /srv
COPY requirements.txt .
RUN pip install --require-hashes --no-deps -r requirements.txt \
    && useradd --system --uid 10001 --no-create-home --shell /usr/sbin/nologin tutor

# Root owns the code; the service user can read it but not change it.
COPY tutor/ tutor/

USER 10001
ENV PORT=8080
EXPOSE 8080
# The image has no curl or wget, so the check uses Python.
HEALTHCHECK --interval=30s --timeout=5s --start-period=10s CMD \
    ["python", "-c", "import os, urllib.request as u; u.urlopen(f\"http://127.0.0.1:{os.environ['PORT']}/healthz\", timeout=4)"]
CMD ["python", "-m", "tutor"]
