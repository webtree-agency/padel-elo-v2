FROM public.ecr.aws/docker/library/node:22-alpine

WORKDIR /app

# ffmpeg für die Video-Transkodierung des Umkleide-Displays
RUN apk add --no-cache ffmpeg

COPY package.json package-lock.json ./

RUN npm install

COPY . .

EXPOSE 3000

# Beim Ausliefern übernimmt der neue Container erst, wenn er antwortet. Ohne diesen Test
# schaltet Swarm sofort um und Besucher sehen "Bad Gateway". Nie `HEALTHCHECK NONE`, nie `curl`:
# das fehlt im Abbild. Danach zählt nur noch der offene Port, damit ein Aussetzer der
# Datenbank keine laufende Seite neu startet.
HEALTHCHECK --interval=15s --timeout=10s --start-period=180s --start-interval=2s --retries=5 \
  CMD if [ -f /tmp/bereit ]; then nc -z 127.0.0.1 3000; else wget -T 8 -qO /dev/null http://127.0.0.1:3000/ && touch /tmp/bereit; fi || exit 1

CMD ["node", "server.js"]
