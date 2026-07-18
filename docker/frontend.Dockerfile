FROM ghcr.io/cirruslabs/flutter:stable

WORKDIR /workspace/frontend

COPY frontend /workspace/frontend
RUN flutter pub get

CMD ["flutter", "analyze"]