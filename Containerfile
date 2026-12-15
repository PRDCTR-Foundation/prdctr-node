FROM docker.io/library/ubuntu:24.04

LABEL org.opencontainers.image.source="https://github.com/PRDCTR-Foundation/prdctr-node"

# install tools and dependencies
RUN apt-get update && \
	DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
	ca-certificates && \
	# apt cleanup
	apt-get autoremove -y && \
	apt-get clean && \
	find /var/lib/apt/lists/ -type f -not -name lock -delete; \
	# add system user and link ~/.local/share/prdctr-node to /data
	useradd --system --no-create-home --shell /usr/sbin/nologin -U polkadot && \
	mkdir -p /data /polkadot/.local/share && \
	chown -R polkadot:polkadot /data && \
	ln -s /data /polkadot/.local/share/prdctr-node

USER polkadot

# copy the compiled binary to the container
COPY --chown=polkadot:polkadot --chmod=755 prdctr-node /usr/bin/prdctr-node

# check if executable works in this container
RUN /usr/bin/prdctr-node --version

EXPOSE 30333 9933 9944 9615
VOLUME ["/data"]

ENTRYPOINT ["/usr/bin/prdctr-node"]
