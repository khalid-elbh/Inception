FROM debian:bookworm

RUN apt-get update && apt-get install -y nginx openssl && \
	apt-get clean && rm -rf /var/lib/apt/lists/*

COPY conf/nginx.conf /etc/nginx/conf.d/config.conf


RUN mkdir -p /etc/nginx/ssl && \
	openssl req -x509 -nodes -days 365 -out /etc/nginx/ssl/nginx.crt  -keyout /etc/nginx/ssl/nginx.key -subj "/CN=kel-bahr.42.fr"

RUN mkdir -p /var/run/nginx

EXPOSE 443

CMD [ "nginx", "-g", "daemon off;"]