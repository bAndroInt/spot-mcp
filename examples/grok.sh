#!/bin/sh
# Spot as a remote MCP tool through the xAI Responses API.
# Set XAI_API_KEY and SPOT_API_KEY, and pick a model that supports remote MCP tools.
curl https://api.x.ai/v1/responses \
  -H "Authorization: Bearer $XAI_API_KEY" \
  -H "Content-Type: application/json" \
  -d '{
    "model": "<GROK_MODEL>",
    "input": "Is it windy at Bulabog Beach right now?",
    "tools": [{
      "type": "mcp",
      "server_label": "spot",
      "server_url": "https://edge.fringe.travel/functions/v1/spot-mcp",
      "authorization": "'"$SPOT_API_KEY"'"
    }]
  }'
