#!/bin/sh
# Spot as a remote MCP tool through the OpenAI Responses API.
# Set OPENAI_API_KEY and SPOT_API_KEY, and pick a model that supports remote MCP tools.
curl https://api.openai.com/v1/responses \
  -H "Authorization: Bearer $OPENAI_API_KEY" \
  -H "Content-Type: application/json" \
  -d '{
    "model": "<OPENAI_MODEL>",
    "input": "Is it windy at Bulabog Beach right now?",
    "tools": [{
      "type": "mcp",
      "server_label": "spot",
      "server_url": "https://edge.fringe.travel/functions/v1/spot-mcp",
      "authorization": "'"$SPOT_API_KEY"'",
      "require_approval": "never"
    }]
  }'
