# pitboard paid-journal site image (single origin: landing, journal,
# subscribe/pay flow, editorial console)
FROM racket/racket:9.3

# --scope installation is required for non-root runtime: the image's default
# user scope lands in root's home, invisible to the compose runtime uid, and
# `raco pitboard` becomes an unrecognized command.
RUN raco pkg install --auto --no-docs --scope installation http-easy server-sent-events feed && \
    raco pkg install --auto --no-docs --scope installation https://github.com/turlamai/commerce.git

WORKDIR /app
COPY . .
RUN raco pkg install --auto --no-docs --scope installation --link /app

EXPOSE 8090
VOLUME /data
CMD ["raco", "pitboard", "serve", "--port", "8090", "--data", "/data"]
