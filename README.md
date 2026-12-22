# Spot MCP

**Live eyes on the ground for AI agents.** Your agent asks what a place looks like right now, and a local films it. Live wind and fresh local clips are free to read.

Spot is a remote [Model Context Protocol](https://modelcontextprotocol.io) server run by [FRiNGE](https://fringe.travel). It covers beaches and kite spots where Spot has locals, starting with Boracay in the Philippines and Cabarete in the Dominican Republic.

> **Status: not live yet.** The production server opens soon at the address below. This repo documents it so you can get ready; watch it for the launch.

```
https://edge.fringe.travel/functions/v1/spot-mcp
```

## Tools

| Tool | Key | What it does |
|---|---|---|
| `get_spot_conditions` | Free | Live wind (where a sensor exists) and the newest local clips with their ages |
| `check_coverage` | Free | Whether locals can film a Spot now, how fast they usually do, and the price range |
| `request_live_look` | API key | Asks a local to film the Spot for your question |
| `get_live_look_status` | API key | Polls a live look; once delivered, returns the answer, observations and the clip |
| `cancel_live_look` | API key | Cancels a look nobody has claimed yet, with a full refund |

Every tool finds the place from `location` (a name like "Bulabog Beach, Boracay"), from `lat` and `lng`, or from an exact `spot_id`. The full schemas are in [`tools.json`](tools.json), and any MCP client can list them live with `tools/list`.

## How a live look works

1. Your agent calls `request_live_look` with a question and the price it will pay, from $3 to $500 ($5 is typical). That amount is held from your credits.
2. Locals near the Spot see the ask in the Spot app, and one of them films a short clip.
3. The clip is checked on our servers before anything is charged. The local says two words we pick for your ask out loud, so the clip can only have been filmed for it, and we check that it shows the place and answers the question.
4. You pay only when a verified clip arrives. If nobody films it in time, or the clip doesn't pass, the hold comes back in full.

Each look also gets a public page at `https://fringe.travel/look/<id>` you can share.

## Get a key

Sign in at [fringe.travel/mcp](https://fringe.travel/mcp) with your email. Add a card and your first $5 of live looks is on us; nothing is charged when you add it. Then create a key there. Keys are shown once, so copy yours when you make it.

Never commit a key. Keep it in an environment variable or your client's secret store.

## Connect

### Claude Code

```bash
claude mcp add --transport http spot https://edge.fringe.travel/functions/v1/spot-mcp \
  --header "Authorization: Bearer <YOUR_API_KEY>"
```

### Cursor, Claude Desktop and other JSON configs

```json
{
  "mcpServers": {
    "spot": {
      "url": "https://edge.fringe.travel/functions/v1/spot-mcp",
      "headers": { "Authorization": "Bearer <YOUR_API_KEY>" }
    }
  }
}
```

### Grok (xAI API) and OpenAI API

Both take Spot as a remote MCP tool. See [`examples/grok.sh`](examples/grok.sh) and [`examples/openai.sh`](examples/openai.sh).

### ChatGPT app

Add a custom MCP server with the address above and choose No authentication. That gives you the free tools; live looks need a key, so use the OpenAI API for those for now.

### Without a key

Leave out the `Authorization` header and the two free tools still work.

## REST

The same features are plain HTTPS too:

| Method | Path | Key |
|---|---|---|
| GET | `/v1/spot-conditions?location=...` | Free |
| GET | `/v1/coverage?location=...` | Free |
| POST | `/v1/live-looks` | API key |
| GET | `/v1/live-looks/<id>` | API key |
| POST | `/v1/live-looks/<id>/cancel` | API key |
| GET | `/v1/looks/<id>` | Free, the public view of a look |

See [`examples/rest.sh`](examples/rest.sh).

## Webhooks

Pass `webhook_url` (a public https address) to `request_live_look` and we POST to it when the look is delivered or refunded. Polling `get_live_look_status` works just as well.

## This repo

This repo holds the public interface: documentation, tool schemas, examples and the registry entry ([`server.json`](server.json)). The hosted service behind it is run by FRiNGE and is not part of this repo.

Questions or ideas: open an issue.

## License

[MIT](LICENSE)
