# syntax=docker/dockerfile:1
# The digest fixes the base on both supported architectures. Additional
# packages follow Wolfi's rolling repository and are inventoried at build.
FROM cgr.dev/chainguard/wolfi-base@sha256:37b0731176b66bf79b928f00b7f0c650d18c633a862ac6b131eef58d2072e709

USER root
# Use the Wolfi community repository rather than depending on a vendor's
# package mirror. Its signing key already ships in wolfi-base.
# The Node runtime bundled by ACP mixins also needs libstdc++.
RUN printf '%s\n' 'https://packages.wolfi.dev/os' > /etc/apk/repositories \
    && apk add --no-cache bash ca-certificates coreutils curl findutils git gzip jq libstdc++ openssl sudo gnutar unzip xz \
    && addgroup -g 1000 agent \
    && adduser -D -u 1000 -G agent -h /home/agent -s /bin/bash agent \
    && mkdir -p /etc/sudoers.d /etc/profile.d /workspace \
    && printf '%s\n' 'agent ALL=(ALL) NOPASSWD: ALL' > /etc/sudoers.d/agent \
    && chmod 0440 /etc/sudoers.d/agent \
    && visudo -cf /etc/sudoers \
    && chown agent:agent /workspace

# BASH_ENV covers noninteractive launches. The profile and rc files cover
# terminals, including a login shell whose home a runtime later replaces.
COPY files/ /
RUN chown root:agent /etc/sandbox-persistent.sh \
    && chmod 0664 /etc/sandbox-persistent.sh \
    && cp /etc/bash.bashrc /home/agent/.bashrc \
    && cp /etc/bash.bashrc /root/.bashrc \
    && chown agent:agent /home/agent/.bashrc

ENV HOME=/home/agent \
    SHELL=/bin/bash \
    BASH_ENV=/etc/sandbox-persistent.sh \
    LANG=C.UTF-8
USER agent
WORKDIR /workspace
ENTRYPOINT ["/bin/bash"]
CMD ["-l"]
