#!/bin/sh
# Spot over plain HTTPS. Set SPOT_API_KEY for the keyed calls.
BASE=https://edge.fringe.travel/functions/v1/spot-mcp

# Free: live wind and the newest local clips
curl "$BASE/v1/spot-conditions?location=Bulabog%20Beach"

# Free: can locals film it now, and how fast
curl "$BASE/v1/coverage?location=Bulabog%20Beach"

# A live look, charged only when a verified clip arrives
curl -X POST "$BASE/v1/live-looks" \
  -H "Authorization: Bearer $SPOT_API_KEY" \
  -H "Content-Type: application/json" \
  -d '{"location":"Bulabog Beach","question":"Are kites up?","max_price_usd":5,"timeout_min":60}'

# Poll it (use the id from the reply above)
# curl -H "Authorization: Bearer $SPOT_API_KEY" "$BASE/v1/live-looks/<id>"
