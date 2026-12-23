# The ear service, for Cloud Run (or any container host that terminates HTTPS in front).
#   docker build -t madaniyyah-ear services/ear
#   docker run --read-only -p 8080:8080 -v /path/to/refs:/refs:ro madaniyyah-ear
# The image holds no reference clips: mount them at /refs (or build a derived image
# that copies them there). It needs no writable filesystem at all.

# python:3.11-slim-bookworm (Python 3.11.18), pinned by digest
FROM python:3.11-slim-bookworm@sha256:239247b4474bd06f64928957080b8b3f0e6b889288c1d1c9cbe77ad489628254

ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    PIP_NO_CACHE_DIR=1 \
    PIP_DISABLE_PIP_VERSION_CHECK=1

WORKDIR /srv
COPY requirements.txt .
RUN pip install --require-hashes --no-deps -r requirements.txt \
    && useradd --system --uid 10001 --no-create-home --shell /usr/sbin/nologin ear

# Root owns the code; the service user can read it but not change it.
COPY ear/ ear/

USER 10001
ENV PORT=8080 \
    EAR_REFS_DIR=/refs
EXPOSE 8080
CMD ["python", "-m", "ear"]
