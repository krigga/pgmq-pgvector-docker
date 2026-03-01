# syntax=docker/dockerfile:1

ARG PG_MAJOR=17
ARG DEBIAN_CODENAME=bookworm

FROM postgres:$PG_MAJOR-$DEBIAN_CODENAME AS builder
ARG PG_MAJOR
ARG DEBIAN_CODENAME

RUN apt-get update \
    && apt-mark hold locales \
    && apt-get install -y --no-install-recommends \
    build-essential \
    ca-certificates \
    clang \
    curl \
    gcc \
    git \
    libssl-dev \
    make \
    pkg-config \
    postgresql-server-dev-$PG_MAJOR

ADD https://github.com/pgvector/pgvector.git#v0.8.2 /tmp/pgvector

RUN cd /tmp/pgvector && make clean && make OPTFLAGS="" && make install

ADD https://github.com/pgmq/pgmq.git#v1.11.0 /tmp/pgmq

RUN cd /tmp/pgmq/pgmq-extension && make && make install && make install-pg-partman

FROM postgres:$PG_MAJOR-$DEBIAN_CODENAME
ARG PG_MAJOR

COPY --from=builder /usr/share/postgresql/$PG_MAJOR/extension /usr/share/postgresql/$PG_MAJOR/extension
COPY --from=builder /usr/lib/postgresql/$PG_MAJOR/lib /usr/lib/postgresql/$PG_MAJOR/lib

RUN apt-get update \
    && apt-get install -y ca-certificates

COPY ./postgresql.conf /usr/share/postgresql/$PG_MAJOR/postgresql.conf.sample

USER postgres
CMD ["postgres"]
