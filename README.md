# weewx-docker

Extended version of Felddy's Docker image https://github.com/felddy/weewx-docker. This repository adds some Weewx's extensions to a new Docker image based on https://hub.docker.com/r/felddy/weewx.

## Extensions

1. Skin NeoWX Material
   https://neoground.com/projects/neowx-material?lang=en

1. [Windy](https://www.windy.com/) API sender
   https://github.com/matthewwall/weewx-windy

1. [Android mobile application](https://play.google.com/store/apps/details?id=com.odiousapps.weewxweather) data-exporter
   https://github.com/evilbunny2008/weeWXWeatherApp

1. [Interceptor](https://github.com/matthewwall/weewx-interceptor) driver and [MQTT](https://github.com/matthewwall/weewx-mqtt) publisher

The extensions and skins are in `root/` and are copied to `/opt/weewx`. `rsync` and an SSH client are installed for uploads.

## WeeWX 5

The image is based on `felddy/weewx:5.6.2` and runs as user `weewx` (1000), not as root. When you upgrade from the 4.5.1 image (tag `sha-422bbaa`):

- back up `weewx.conf` and `weewx.sdb`
- in `weewx.conf` set `WEEWX_ROOT = /opt/weewx`
- user 1000 must be able to write to `/data`
- set the time zone with `TZ`; `TIMEZONE`, `WEEWX_UID` and `WEEWX_GID` are no longer used
- the SSH key for rsync belongs in `/home/weewx/.ssh/id_rsa`; host keys are saved in `/data/ssh_known_hosts`

## Kubernetes deployment

This repository also contains a template `k8s-deployment.yml` for running in Kubernetes environment (in my case [k3s.io](https://k3s.io/) running on a Raspberry Pi with the hostPath and nodePort all-range enabled `--kube-apiserver-arg service-node-port-range=1-65535`).

Goals:

- create StatefulSet with 2 containers - Weewx and Caddy webserver/proxy
- `mountPath: /data` where weewx.conf and weewx.sdb are expected
- `mountPath: /srv` with `subPath: public_html` where static website data are generated and this is served by Caddy
- Weewx's Interceptor API port is internally served on the port 8088 that is exposed on a host on same port
- Caddy webserver runs internally on the port 80 that is exposed on a host on the port 8080
