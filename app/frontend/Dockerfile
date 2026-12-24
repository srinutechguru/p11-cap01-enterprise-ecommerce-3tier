FROM nginx:1.27-alpine
LABEL maintainer="srinutechguru@gmail.com"
LABEL org.opencontainers.image.source="https://github.com/srinutechguru/p11-cap01-enterprise-ecommerce-3tier"

RUN addgroup -S stggroup && adduser -S stguser -G stggroup
COPY nginx.conf /etc/nginx/nginx.conf
COPY index.html /usr/share/nginx/html/index.html
RUN chown -R stguser:stggroup /usr/share/nginx/html /etc/nginx/nginx.conf /var/cache/nginx /var/log/nginx

USER stguser
EXPOSE 8080
HEALTHCHECK --interval=15s --timeout=3s CMD wget -qO- http://localhost:8080/health || exit 1
CMD ["nginx", "-g", "daemon off;"]
