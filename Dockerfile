# Imagen base oficial y liviana de Nginx sobre Alpine Linux
FROM nginx:1.27-alpine

# Etiqueta descriptiva del servicio
LABEL service="agendaturnos" \
      description="Portal web estático de información y solicitud de horas médicas"

# Limpiar el contenido por defecto de Nginx y copiar los archivos estáticos del proyecto
RUN rm -rf /usr/share/nginx/html/*
COPY src/ /usr/share/nginx/html/

# Exponer el puerto HTTP interno del contenedor
EXPOSE 80

# Verificación de salud interna del contenedor usando la ruta verificacion.html
HEALTHCHECK --interval=10s --timeout=3s --start-period=5s --retries=3 \
  CMD wget -q -O /dev/null http://127.0.0.1/verificacion.html || exit 1
