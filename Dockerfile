FROM --platform=linux/amd64 ubuntu:22.04

ENV DEBIAN_FRONTEND=noninteractive \
    TZ=UTC \
    PATH="/usr/local/go/bin:${PATH}"

# نسخ مترجم Golang الأحدث (لإعادة البناء عند الحاجة عبر [invalid URL])
COPY --from=golang:latest /usr/local/go /usr/local/go

# تثبيت SSH وأدوات تشغيل بوت Go وسكربت [invalid URL]
RUN apt-get update && apt-get install -y --no-install-recommends \
    openssh-server \
    sudo \
    screen \
    tmux \
    nano \
    git \
    curl \
    wget \
    unzip \
    jq \
    procps \
    psmisc \
    htop \
    net-tools \
    ca-certificates \
    && rm -rf /var/lib/apt/lists/*

# تهيئة SSH والسماح بدخول root بكلمة مرور
RUN mkdir -p /var/run/sshd \
    && sed -i 's/^#\?PermitRootLogin.*/PermitRootLogin yes/' /etc/ssh/sshd_config \
    && sed -i 's/^#\?PasswordAuthentication.*/PasswordAuthentication yes/' /etc/ssh/sshd_config \
    && sed -i 's/^#\?Port .*/Port 22/' /etc/ssh/sshd_config

WORKDIR /root

EXPOSE 22

CMD ["sh", "-c", "echo \"root:${ROOT_PASSWORD:-ChangeMe123!}\" | chpasswd && exec /usr/sbin/sshd -D"]
