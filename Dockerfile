# ── Stage 1: build ────────────────────────────────────────────────────────────
# Using multi-stage keeps the final image minimal (nginx:alpine = ~10 MB)
FROM nginx:alpine AS final

# Remove default NGINX page
RUN rm /usr/share/nginx/html/*

# Copy our custom welcome page
COPY index.html /usr/share/nginx/html/index.html

# Expose port 80
EXPOSE 80

# nginx:alpine already sets CMD ["nginx", "-g", "daemon off;"]
# so no CMD override needed

# ── Build & push to GitHub Container Registry (GHCR) ─────────────────────────
# Run these commands locally (replace YOUR_GITHUB_USERNAME):
#
#   docker build -t ghcr.io/YOUR_GITHUB_USERNAME/nginx-welcome:latest .
#   echo $GITHUB_TOKEN | docker login ghcr.io -u YOUR_GITHUB_USERNAME --password-stdin
#   docker push ghcr.io/YOUR_GITHUB_USERNAME/nginx-welcome:latest
