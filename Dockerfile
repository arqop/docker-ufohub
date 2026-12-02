# syntax=docker/dockerfile:1
FROM debian:bookworm-slim AS build
ARG UFOHUB_REPO=https://github.com/arqop/UFOHub-Coin.git
ARG UFOHUB_COMMIT=42200add877fc78db54bb0908d10366e960553b1
ARG MAKE_JOBS=4
RUN apt-get update && apt-get install -y --no-install-recommends \
    autoconf automake build-essential ca-certificates git libtool pkg-config python3 \
    libboost-chrono-dev libboost-filesystem-dev libboost-program-options-dev \
    libboost-random-dev libboost-system-dev libboost-thread-dev libevent-dev libssl-dev libdb++-dev \
 && rm -rf /var/lib/apt/lists/*
WORKDIR /src
RUN git init -q && git remote add origin "${UFOHUB_REPO}" \
 && git fetch --depth=1 origin "${UFOHUB_COMMIT}" \
 && git checkout --detach FETCH_HEAD \
 && test "$(git rev-parse HEAD)" = "${UFOHUB_COMMIT}"
RUN ./autogen.sh \
 && ./configure --without-gui --with-incompatible-bdb --without-miniupnpc \
    --disable-tests --disable-bench --disable-man --disable-zmq CXXFLAGS="-O1 -g0" \
 && make -j"${MAKE_JOBS}" -C src ufohubd ufohub-cli \
 && install -D -s -m 0755 src/ufohubd /out/ufohubd \
 && install -D -s -m 0755 src/ufohub-cli /out/ufohub-cli

FROM debian:bookworm-slim
RUN apt-get update && apt-get install -y --no-install-recommends \
    gosu libstdc++6 libssl3 libdb5.3++ libevent-2.1-7 libevent-pthreads-2.1-7 \
    libboost-chrono1.74.0 libboost-filesystem1.74.0 libboost-program-options1.74.0 \
    libboost-random1.74.0 libboost-system1.74.0 libboost-thread1.74.0 \
 && rm -rf /var/lib/apt/lists/* \
 && useradd --create-home --uid 1000 --shell /usr/sbin/nologin ufohub
COPY --from=build /out/ /usr/local/bin/
RUN ufohubd --version && ufohub-cli --version
COPY --chmod=755 docker-entrypoint.sh /usr/local/bin/docker-entrypoint.sh
ENTRYPOINT ["docker-entrypoint.sh"]
CMD ["ufohubd"]
