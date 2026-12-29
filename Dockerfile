# WeeWX 5.6 with rsync, MQTT, the Interceptor driver and our skins. Settings, database and website stay in /data.
FROM felddy/weewx:5.6.2
USER root
RUN apt-get update && apt-get install -y --no-install-recommends rsync openssh-client && rm -rf /var/lib/apt/lists/* \
 && env -u PIP_TARGET /opt/venv/bin/python3 -m pip install --no-cache-dir 'paho-mqtt<2' \
 && mkdir -p /home/weewx/.ssh && chown weewx:weewx /home/weewx/.ssh && chmod 700 /home/weewx/.ssh \
 && printf 'Host *\n    IdentityFile /home/weewx/.ssh/id_rsa\n    StrictHostKeyChecking accept-new\n    UserKnownHostsFile /data/ssh_known_hosts\n    ConnectTimeout 15\n    ServerAliveInterval 10\n' > /etc/ssh/ssh_config.d/weewx.conf
# WEEWX_ROOT in weewx.conf: extensions in bin/user, skins in skins
COPY root/ /opt/weewx/
RUN /opt/venv/bin/python3 -m compileall -q /opt/weewx/bin
USER weewx
EXPOSE 8088
