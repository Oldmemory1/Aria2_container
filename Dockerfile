FROM ubuntu:22.04

RUN sed -i 's|http://archive.ubuntu.com|http://mirrors.tuna.tsinghua.edu.cn|g' /etc/apt/sources.list \
    && sed -i 's|http://security.ubuntu.com|http://mirrors.tuna.tsinghua.edu.cn|g' /etc/apt/sources.list \
    && apt-get update \
    && apt-get upgrade -y \
    && apt-get install -y openssh-server curl gnupg aria2 nginx unzip \
    && rm -rf /var/lib/apt/lists/* \
    && sed -i -E 's/^#?PermitRootLogin .*/PermitRootLogin yes/' /etc/ssh/sshd_config \
    && sed -i -E 's/^#?PasswordAuthentication .*/PasswordAuthentication yes/' /etc/ssh/sshd_config \
    && sed -i -E 's/^#?UsePAM .*/UsePAM no/' /etc/ssh/sshd_config \
    && sed -i -E 's/^#?KbdInteractiveAuthentication .*/KbdInteractiveAuthentication yes/' /etc/ssh/sshd_config \
    && echo 'root:example_passwd' | chpasswd \
    && mkdir -p /run/sshd

RUN curl -fsSL https://deb.nodesource.com/setup_20.x | bash - \
    && apt-get install -y nodejs \
    && npm config set registry https://registry.npmmirror.com/ \
    && npm install -g @anthropic-ai/claude-code

RUN mkdir -p /etc/aria2 /downloads /run/nginx /run/aria2 \
    && touch /etc/aria2/aria2.session \
    && cat <<'EOF' > /etc/aria2/aria2.conf
enable-rpc=true
rpc-listen-port=6800
rpc-listen-all=true
dir=/downloads
file-allocation=none
disk-cache=32M
max-concurrent-downloads=5
max-connection-per-server=16
continue=true
save-session=/etc/aria2/aria2.session
input-file=/etc/aria2/aria2.session
save-session-interval=30
log-level=notice
log=/var/log/aria2.log
dht-listen-port=6881-6999
seed-ratio=1.0
bt-hash-check-seed=true
bt-max-peers=55
check-certificate=false
EOF

RUN mkdir -p /var/www/html/ariang \
    && curl -fsSL -o /tmp/ariang.zip https://github.com/mayswind/AriaNg/releases/download/1.3.8/AriaNg-1.3.8.zip \
    && unzip -q /tmp/ariang.zip -d /var/www/html/ariang/ \
    && rm /tmp/ariang.zip

COPY nginx-default.conf /etc/nginx/sites-available/default
COPY entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh


EXPOSE 80

ENTRYPOINT ["/entrypoint.sh"]
CMD ["sleep", "infinity"]
