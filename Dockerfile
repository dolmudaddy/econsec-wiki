# Railway 병행 배포용 (GitHub Pages 배포는 .github/workflows/pages.yml이 별도로 담당)
# 1단계: wiki/ → site/ 정적 사이트 빌드
FROM python:3.12-slim AS build
WORKDIR /app
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt
COPY scripts/ scripts/
COPY wiki/ wiki/
# 사이트 루트가 "/"이므로 404.html의 홈 링크를 절대 경로로 생성
ENV SITE_BASE=/
RUN python scripts/build_site.py

# 2단계: Caddy로 정적 서빙 (Railway가 주는 PORT에서 대기)
FROM caddy:alpine
COPY Caddyfile /etc/caddy/Caddyfile
COPY --from=build /app/site /srv
