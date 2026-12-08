# 42-coin v0.12.0, pinned to ARQOP source fork commit 83faae622f29672f24ad2e17c83c8fca77c9dd9d.
FROM ubuntu:22.04 AS build
ARG MAKE_JOBS=4
ARG COIN_COMMIT=83faae622f29672f24ad2e17c83c8fca77c9dd9d
ENV DEBIAN_FRONTEND=noninteractive
RUN apt-get update && apt-get install -y --no-install-recommends ca-certificates git build-essential cmake libboost-all-dev libssl-dev libdb++-dev zlib1g-dev && rm -rf /var/lib/apt/lists/*
RUN git clone https://github.com/arqop/42.git /src \
    && git -C /src checkout --detach "$COIN_COMMIT" \
    && test "$(git -C /src rev-parse HEAD)" = "$COIN_COMMIT" \
    && git -C /src submodule update --init --depth 1
RUN cmake -S /src/src -B /build -DCMAKE_BUILD_TYPE=Release -DUSE_GENERIC_SCRYPT=ON -DBerkeleyDB_ROOT=/usr -DBerkeleyDB_INC=/usr/include -DBerkeleyDB_LIBS=/usr/lib/x86_64-linux-gnu -DBerkeleyDB_LIB_name=libdb_cxx-5.3 \
    && cmake --build /build --target 42d --parallel "$MAKE_JOBS" \
    && install -Dm755 /build/42d /out/42d \
    && ldd /out/42d > /tmp/linked-libraries \
    && ! grep -F 'not found' /tmp/linked-libraries

FROM ubuntu:22.04
ENV DEBIAN_FRONTEND=noninteractive HOME=/home/42coin
RUN apt-get update && apt-get install -y --no-install-recommends libdb5.3++ ca-certificates \
    && rm -rf /var/lib/apt/lists/* \
    && useradd --create-home --uid 1000 --user-group --shell /usr/sbin/nologin 42coin
COPY --from=build /out/42d /usr/local/bin/42d
RUN ldd /usr/local/bin/42d > /tmp/linked-libraries && ! grep -F 'not found' /tmp/linked-libraries && rm /tmp/linked-libraries
USER 1000:1000
WORKDIR /home/42coin
LABEL org.opencontainers.image.source="https://github.com/arqop/docker-42coin" \
      org.opencontainers.image.revision="83faae622f29672f24ad2e17c83c8fca77c9dd9d" \
      org.opencontainers.image.version="0.12.0"
ENTRYPOINT ["/usr/local/bin/42d"]
CMD ["-printtoconsole", "-server=1", "-port=4242", "-rpcport=2121"]
