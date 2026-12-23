#!/bin/bash
# Saytı serverdə açır, görüntü və səsi YouTube yayınına göndərir
SITE_URL="${SITE_URL:-https://sifari-production.up.railway.app/}"
RTMP_URL="${RTMP_URL:-rtmp://a.rtmp.youtube.com/live2}"
FPS="${FPS:-24}"
BITRATE="${BITRATE:-2500}"

if [ -z "$STREAM_KEY" ]; then
  echo "STREAM_KEY yoxdur. Railway > Variables bölməsinə əlavə edin."
  sleep 3600; exit 1
fi

export DISPLAY=:99
rm -f /tmp/.X99-lock
Xvfb :99 -screen 0 1280x720x24 -nolisten tcp &
pulseaudio -n -D --exit-idle-time=-1 \
  -L "module-null-sink sink_name=yayim" -L "module-native-protocol-unix"
sleep 3
export PULSE_SINK=yayim

# Chrome bağlansa, yenidən açılır
while true; do
  chromium --no-sandbox --kiosk --lang=az --disable-features=Translate,TranslateUI --no-first-run --disable-gpu --disable-dev-shm-usage \
    --autoplay-policy=no-user-gesture-required \
    --user-data-dir=/tmp/chrome --window-position=0,0 --window-size=1280,720 \
    "$SITE_URL" >/dev/null 2>&1
  echo "Chrome yenidən açılır"; sleep 3
done &
sleep 8

# Yayım kəsilsə, yenidən qoşulur (açar log-da gizlədilir)
while true; do
  echo "Yayım başlayır: $SITE_URL"
  ffmpeg -hide_banner -loglevel warning \
    -thread_queue_size 512 -f x11grab -draw_mouse 0 -framerate "$FPS" -video_size 1280x720 -i :99 \
    -thread_queue_size 512 -f pulse -i yayim.monitor \
    -c:v libx264 -preset veryfast -pix_fmt yuv420p -g $((FPS * 2)) \
    -b:v "${BITRATE}k" -maxrate "${BITRATE}k" -bufsize "$((BITRATE * 2))k" \
    -c:a aac -b:a 128k -ar 44100 \
    -f flv "$RTMP_URL/$STREAM_KEY" 2>&1 | sed -u "s|$STREAM_KEY|***|g"
  echo "Yayım kəsildi, 10 saniyəyə yenidən"; sleep 10
done
