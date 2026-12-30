#!/usr/bin/env bash
# Holatni aniqlaydi va nima qilish kerakligini aytadi: hodisa = yoq | toxtadi | davom | tuzaldi
set -u
MANZIL="${MANZIL:-https://nomutpioqqvlbctlgqqa.supabase.co/functions/v1/xabar}"; [ "${SINOV:-false}" = "true" ] && MANZIL="https://toxtagan-server.invalid/"
KOD=000
for i in 1 2 3; do KOD=$(curl -s -o /dev/null -w '%{http_code}' --max-time 25 "$MANZIL" || true); [ "$KOD" = "200" ] && break; [ $i = 3 ] || sleep "${KUTISH:-20}"; done
ESKI=$(jq -r .holat holat.json); OLDIN=$(jq -r '.xabar // 0' holat.json); HOZIR=$(date +%s); HODISA=yoq; XABAR=$OLDIN
if [ "$KOD" = "200" ]; then YANGI=ishlayapti; [ "$ESKI" = "toxtagan" ] && HODISA=tuzaldi
else YANGI=toxtagan; if [ "$ESKI" != "toxtagan" ]; then HODISA=toxtadi; elif [ $((HOZIR-OLDIN)) -gt 21600 ]; then HODISA=davom; fi; fi
case $HODISA in toxtadi|davom) XABAR=$HOZIR;; esac
[ "$YANGI" = "$ESKI" ] && [ $HODISA = yoq ] || jq -n --arg h "$YANGI" --arg k "$KOD" --argjson v "$HOZIR" --argjson x "$XABAR" '{holat:$h,http:$k,vaqt:$v,xabar:$x}' > holat.json
echo "Holat: $YANGI (HTTP $KOD), hodisa: $HODISA"; echo "hodisa=$HODISA" >> "$GITHUB_OUTPUT"; echo "kod=$KOD" >> "$GITHUB_OUTPUT"
