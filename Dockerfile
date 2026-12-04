FROM --platform=linux/amd64 ubuntu:22.04

ENV DEBIAN_FRONTEND=noninteractive \
    TZ=UTC

# 1. تثبيت الأدوات الأساسية وإضافة مستودع Python 3.11 أولاً
RUN apt-get update && apt-get install -y --no-install-recommends \
    software-properties-common \
    ca-certificates \
    curl \
    wget \
    git \
    gnupg \
    && add-apt-repository -y ppa:deadsnakes/ppa \
    && apt-get update \
    && apt-get install -y --no-install-recommends \
    openssh-server \
    sudo \
    screen \
    nano \
    vim \
    net-tools \
    tzdata \
    ffmpeg \
    build-essential \
    python3.11 \
    python3.11-dev \
    python3.11-venv \
    python3.11-distutils \
    && rm -rf /var/lib/apt/lists/*

# 2. تثبيت pip لـ Python 3.11 ومكتبة telethon
RUN curl -sS https://bootstrap.pypa.io/get-pip.py | python3.11 \
    && python3.11 -m pip install --no-cache-dir --upgrade pip setuptools wheel \
    && python3.11 -m pip install --no-cache-dir telethon

# 3. تجهيز مجلد العمل واستنساخ السورس (عدّل الرابط إذا أردت سورساً آخر)
WORKDIR /root
RUN git clone https://github.com/2mrxe2/pro /root/pro \
    && if [ -f /root/pro/requirements.txt ]; then python3.11 -m pip install --no-cache-dir -r /root/pro/requirements.txt; fi

# 4. تهيئة خادم SSH والسماح بدخول root بكلمة مرور
RUN mkdir -p /var/run/sshd \
    && sed -i 's/^#\?PermitRootLogin.*/PermitRootLogin yes/' /etc/ssh/sshd_config \
    && sed -i 's/^#\?PasswordAuthentication.*/PasswordAuthentication yes/' /etc/ssh/sshd_config \
    && sed -i 's/^#\?Port .*/Port 22/' /etc/ssh/sshd_config

EXPOSE 22

# 5. قراءة كلمة مرور root من متغير البيئة ROOT_PASSWORD في Railway وتشغيل SSH
CMD ["sh", "-c", "echo \"root:${ROOT_PASSWORD:-ChangeMe123!}\" | chpasswd && exec /usr/sbin/sshd -D"]
