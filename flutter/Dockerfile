# syntax=docker/dockerfile:1@sha256:4edf897a3ffa55b89f906fc8cc78afdb3f1834cc9c7083565e611a8a7d5fe99e
ARG BASE_IMAGE=devakesu-base:24.04
FROM ${BASE_IMAGE}

ARG TARGETARCH
USER root

# ==============================================================================
# 1. Flutter Desktop, Android Build & Browser Dependencies
# ==============================================================================
RUN apt-get update && apt-get install -y --no-install-recommends \
        clang \
        cmake \
        lcov \
        libgtk-3-dev \
        liblzma-dev \
        libnss3-tools \
        libsecret-1-dev \
        mesa-utils \
        ninja-build \
        openjdk-21-jdk-headless \
        xdg-desktop-portal \
        xdg-desktop-portal-gtk \
    && ARCH="${TARGETARCH:-$(dpkg --print-architecture)}" \
    && case "${ARCH}" in \
      amd64) \
        curl -fsSL https://dl.google.com/linux/linux_signing_key.pub -o /tmp/google.pub \
        && echo "54dea5f6c2a26091578cf52a999cebc6b64df478d37ad4dce96376b711e3b27c  /tmp/google.pub" | sha256sum -c - \
        && gpg --dearmor -o /etc/apt/keyrings/google-chrome.gpg /tmp/google.pub \
        && rm -f /tmp/google.pub \
        && chmod 644 /etc/apt/keyrings/google-chrome.gpg \
        && echo "deb [arch=amd64 signed-by=/etc/apt/keyrings/google-chrome.gpg] https://dl.google.com/linux/chrome/deb/ stable main" > /etc/apt/sources.list.d/google-chrome.list \
        && apt-get update && apt-get install -y --no-install-recommends google-chrome-stable ;; \
      arm64) \
        apt-get install -y --no-install-recommends software-properties-common \
        && add-apt-repository -y ppa:xtradeb/apps \
        && apt-get update && apt-get install -y --no-install-recommends chromium \
        && ln -sf /usr/bin/chromium /usr/bin/google-chrome ;; \
      *) echo "Unsupported architecture: ${ARCH}" && exit 1 ;; \
    esac \
    && apt-get clean && rm -rf /var/lib/apt/lists/* \
    && if [ -f /usr/bin/google-chrome ]; then \
         mv /usr/bin/google-chrome /usr/bin/google-chrome-orig \
         && printf '#!/bin/bash\nexec /usr/bin/google-chrome-orig --no-sandbox --disable-dev-shm-usage "$@"\n' > /usr/bin/google-chrome \
         && chmod 755 /usr/bin/google-chrome; \
       fi

# ==============================================================================
# 2. Shared SDK Paths & Per-Container Writable State Isolation
# ==============================================================================
ENV ANDROID_HOME="/opt/android-sdk"
ENV FLUTTER_HOME="/opt/flutter"
ENV CHROME_EXECUTABLE="/usr/bin/google-chrome"
ENV ANDROID_USER_HOME="/home/vscode/.android"
ENV GRADLE_USER_HOME="/home/vscode/.gradle"
ENV PUB_CACHE="/home/vscode/.pub-cache"
ENV PATH="$PATH:${FLUTTER_HOME}/bin:${ANDROID_HOME}/cmdline-tools/latest/bin:${ANDROID_HOME}/platform-tools:${PUB_CACHE}/bin"

RUN mkdir -p ${ANDROID_HOME} \
             ${FLUTTER_HOME} \
             /home/vscode/.android \
             /home/vscode/.gradle \
             /home/vscode/.pub-cache \
    && chown -R vscode:vscode ${ANDROID_HOME} ${FLUTTER_HOME} /home/vscode/.android /home/vscode/.gradle /home/vscode/.pub-cache

# ==============================================================================
# 3. Android SDK & Flutter SDK (Strictly Pinned by SHA256)
# ==============================================================================
USER vscode

RUN mkdir -p ${ANDROID_HOME}/cmdline-tools \
    && curl -fsSL "https://dl.google.com/android/repository/commandlinetools-linux-16111833_latest.zip" -o /tmp/cmdline-tools.zip \
    && echo "0877a1d048fe4a24efe2eff536ca4223f7adeb58648bb81909d33c446918cfa8  /tmp/cmdline-tools.zip" | sha256sum -c - \
    && unzip -q /tmp/cmdline-tools.zip -d /tmp \
    && mv /tmp/cmdline-tools ${ANDROID_HOME}/cmdline-tools/latest \
    && rm -f /tmp/cmdline-tools.zip \
    && yes | ${ANDROID_HOME}/cmdline-tools/latest/bin/sdkmanager --licenses >/dev/null 2>&1 || true \
    && ${ANDROID_HOME}/cmdline-tools/latest/bin/sdkmanager \
        "platform-tools" \
        "platforms;android-36" \
        "platforms;android-35" \
        "platforms;android-34" \
        "build-tools;36.1.0" \
        "build-tools;36.0.0" \
        "build-tools;35.0.0" \
        "build-tools;34.0.0" \
        "build-tools;28.0.3" >/dev/null \
    && yes | ${ANDROID_HOME}/cmdline-tools/latest/bin/sdkmanager --licenses >/dev/null 2>&1 || true

# Flutter 3.50.1 stable (SHA256-verified archive; supports Dart ^3.11.4 through ^3.13.3+)
RUN curl -fsSL "https://storage.googleapis.com/flutter_infra_release/releases/stable/linux/flutter_linux_3.50.1-stable.tar.xz" -o /tmp/flutter.tar.xz \
    && echo "4ad17fc8462fbcef2ba19ff4a78c0a16b7147fde1add8578e267ea62cdb92678  /tmp/flutter.tar.xz" | sha256sum -c - \
    && tar -xJf /tmp/flutter.tar.xz -C /opt \
    && rm -f /tmp/flutter.tar.xz \
    && git config --global --add safe.directory ${FLUTTER_HOME} \
    && flutter config --no-analytics >/dev/null 2>&1 \
    && flutter config --enable-linux-desktop >/dev/null 2>&1 \
    && flutter config --android-sdk "${ANDROID_HOME}" >/dev/null 2>&1 \
    && flutter precache --android --linux >/dev/null 2>&1 || true \
    && yes | flutter doctor --android-licenses >/dev/null 2>&1 || true

CMD ["sleep", "infinity"]
