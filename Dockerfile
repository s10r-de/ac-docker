# Active Collab

FROM ubuntu:24.04

# --- install packages
ENV DEBIAN_FRONTEND=noninteractive
RUN apt-get update && apt-get upgrade -y && \
  apt-get install -y curl gpg unzip patch nginx cron && \
  apt-get install -y php8.2 php-fpm \
  php-cgi \
  php-cli \
  php-common \
  php-curl \
  php-gd \
  php-gmp \
  php-mysqli \
  php-memcache \
  php-odbc \
  php-opcache \
  php-pspell \
  php-readline \
  php-snmp \
  php-tidy \
  php-xml \
  php-xmlrpc \
  php-bcmath \
  php-bz2 \
  php-dba \
  php-fpm \
  php-imap \
  php-intl \
  php-mbstring \
  php-phpdbg \
  php-soap \
  php-xsl \
  php-zip

# --- install elastic search
#RUN curl -fsSL https://artifacts.elastic.co/GPG-KEY-elasticsearch |\
#  gpg --dearmor -o /usr/share/keyrings/elastic.gpg
#RUN echo "deb [signed-by=/usr/share/keyrings/elastic.gpg] https://artifacts.elastic.co/packages/7.x/apt stable main" |\
#  tee -a /etc/apt/sources.list.d/elastic-7.x.list
#RUN apt-get update && \
#  apt-get install -y elasticsearch


# --- configure nginx
EXPOSE 8008

COPY <<nginxconf /etc/nginx/sites-available/active-collab
server {
	listen 8008 default_server;
	listen [::]:8008 default_server;
    server_name _;

    access_log /dev/stdout;
    error_log /dev/stderr;

    # https://activecollab.com/help/books/projects/files
    # max filesize is 2GB + 40% for base64 encoding
    client_max_body_size 2800M;

    #access_log /var/log/nginx/activecollab.access.log;
    #error_log /var/log/nginx/activecollab.error.log;
    set \$root_path /var/www/html/public;
    root \$root_path;
    index index.html index.htm index.php router.php;
    charset utf-8;

    if (!-e \$request_filename) {
        rewrite ^/assets/(.*)\$ /assets/\$1 last;
        rewrite ^/avatars/(.*)\$ /avatars/\$1 last;
        rewrite ^/wallpapers/(.*)\$ /wallpapers/\$1 last;
        rewrite ^/verify-existence\$ /verify.php last;
        rewrite ^/proxy.php\$ /proxy.php last;
        rewrite ^/api/v([0-9]*)/(.*)\$ /api.php?path_info=\$2&api_version=\$1 last;
        rewrite ^\$ /router.php last;
        rewrite ^(.*) /router.php?path_info=\$1 last;
    }

    location / {
        rewrite ^/verify-existence\$ /verify.php last;
        rewrite ^/proxy.php\$ /proxy.php last;
        rewrite ^/api/v([0-9]*)/(.*)\$ /api.php?path_info=\$2&api_version=\$1 last;
        rewrite ^/\$ /router.php last;
        try_files \$uri \$uri/ /router.php?path_info=\$uri&\$args;
    }

    location ~ ^/(assets|avatars|wallpapers|adminer.php)/ {
        root \$root_path;
    }

    location ~* \.php\$ {
        fastcgi_pass unix:/var/run/php/php8.3-fpm.sock;
        fastcgi_index index.php;
        fastcgi_param SCRIPT_FILENAME \$document_root\$fastcgi_script_name;
        include fastcgi_params;
    }
}
nginxconf
RUN ln -s /etc/nginx/sites-available/active-collab /etc/nginx/sites-enabled/active-collab
RUN rm -f /etc/nginx/sites-enabled/default

# --- configure cron
#
COPY <<CRON /root/activecollab-crontab
* * * * * /usr/bin/php '/var/www/html/tasks/cron_jobs/run_every_minute.php'
#*/3 * * * * /usr/bin/php '/var/www/html/tasks/cron_jobs/check_imap_every_3_minutes.php'
#0 * * * * /usr/bin/php '/var/www/html/tasks/cron_jobs/run_every_hour.php'
CRON
RUN crontab /root/activecollab-crontab

# probe script to check dependencies, remove for production!
#RUN curl -L -o /var/www/html/public/probe.php https://raw.githubusercontent.com/activecollab/activecollab-probe/refs/heads/master/probe.php
#RUN chown www-data:www-data /var/www/html/public/probe.php

# configure php
RUN sed -i 's/^upload_max_filesize.*$/upload_max_filesize=2800M/' /etc/php/8.3/fpm/php.ini
RUN sed -i 's/^post_max_size.*$/post_max_size=3000M/' /etc/php/8.3/fpm/php.ini



# --- cleanup
RUN apt-get -y autoremove && apt-get -y clean


# --- start script
COPY <<eof /start.sh
#!/bin/bash

if [ -z "\$ROOT_URL" ]
then
  echo "ERROR: you need to set the 'ROOT_URL' as env variable!"
  exit 1
fi

CONFIG_PHP="/var/www/html/config/config.empty.php"

# need to patch the root ROOT_URL
#
# defined('ROOT_URL') or define('ROOT_URL', 'http://activecollab.dev/public');

echo "patching config file '"\$CONFIG_PHP"' set ROOT_URL to '"\$ROOT_URL"' ..."
sed -i 's+http://activecollab.dev/public+'\$ROOT_URL'+' \$CONFIG_PHP

echo " * not starting cron ..."
#/etc/init.d/cron start

echo " * starting php-fpm ..."
/etc/init.d/php8.3-fpm start

echo " * running nginx in foreground..."
nginx -g "daemon off;"
eof
RUN chmod +x /start.sh

# --- volumes
VOLUME /var/log
VOLUME /var/www/html/config
VOLUME /var/www/html/logs
VOLUME /var/www/html/upload
VOLUME /var/www/html/thumbnails
VOLUME /var/www/html/work

# --- install ActiveCollab TAR Ball, it will be extracted on first startup
ADD --chown=www-data:www-data activecollab-7.4.375.tar.gz /var/www/html/
RUN chown www-data:www-data /var/www/html/*
# 
COPY activecollab.patch /tmp/
RUN chdir /var/www/html/ && patch -p1 < /tmp/activecollab.patch

# make the background color RED
COPY <<tmpcss /tmp/base_styles.css
#main_sidebar,
#main_page {
        background: #f33;
}
tmpcss
RUN cat /tmp/base_styles.css >> /var/www/html/activecollab/7.4.375/frontend/base_styles.css

USER root
WORKDIR /tmp
CMD ["/start.sh"]

