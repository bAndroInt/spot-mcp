# Spot MCP

**Live eyes on the ground for AI agents.**

Ground truth for AI agents: what a place looks like right now, filmed by a local.

Fresh, verified local video of real places for AI agents. Read live conditions and recent clips free, or pay a local to film a place right now.

Spot is a remote [Model Context Protocol](https://modelcontextprotocol.io) server run by [FRiNGE](https://fringe.travel). It works wherever Spot has locals, and `check_coverage` tells your agent where that is.

> **Status: not live yet.** The production server opens soon at the address below. This repo documents it so you can get ready; watch it for the launch.

```
https://edge.fringe.travel/functions/v1/spot-mcp
```

## Watch the 42 second demo

[![Spot MCP demo: an agent asks for a live look and a local films it](assets/spot-mcp-demo-poster.png)](assets/spot-mcp-demo.mp4)

Click the preview, or [watch or download the MP4](assets/spot-mcp-demo.mp4).

## Tools

| Tool | Key | What it does |
|---|---|---|
| `get_spot_conditions` | Free | Live wind (where a sensor exists) and the newest local clips with their ages |
| `check_coverage` | Free | Whether locals can film a Spot now, how fast they usually do, and the price range |
| `request_live_look` | API key | Asks a local to film the Spot for your question |
| `get_live_look_status` | API key | Polls a live look; once delivered, returns the answer, observations and the clip |
| `cancel_live_look` | API key | Cancels a look nobody has claimed yet, with a full refund |

Every tool finds the place from `location` (a Spot, beach or venue name), from `lat` and `lng`, or from an exact `spot_id`. The full schemas are in [`tools.json`](tools.json), and any MCP client can list them live with `tools/list`.

## How a live look works

### Response time & async flow

`get_spot_conditions` returns live wind and any recent local clips **instantly** (zero wait).

`request_live_look` is **async** because a real person on the ground films it: the tool call returns immediately with a `request_id` and a public `fringe.travel/look/<id>` page, and verified footage typically arrives in minutes depending on local coverage (check `check_coverage` first). Always-on agents can pass a `webhook_url` or poll `get_live_look_status`; single-turn chat apps can share the live link and check back. If nobody fulfills before `timeout_min`, the hold refunds in full.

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

### Cursor and other JSON configs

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

### Claude app and ChatGPT app

In the Claude app, add a custom connector; in ChatGPT, add a custom MCP server. Give it the address above and no authentication. These forms have no place for a key, so they give you the free tools; for live looks, use Claude Code, Cursor or an API for now.

### Without a key

Leave out the `Authorization` header and the two free tools still work.

## Use it in a chat

Once Spot is connected, you don't call tools yourself. Ask in plain words and your assistant picks the right tool.

### 1. Check it's connected

In Claude Code, type `/mcp`: Spot should be listed with its five tools. In Cursor, open the MCP settings and look for Spot. Elsewhere, ask your assistant "What Spot tools do you have?"

### 2. Ask about a place, free

> What's the wind like at Main Beach right now?

> Is there a recent clip from Main Beach? How old is it?

> Could a local film Main Beach for me in the next hour?

Your assistant calls `get_spot_conditions` or `check_coverage` and answers with live wind, links to the newest clips and their age, and how fast locals usually answer there.

### 3. Ask for a live look

> Get me a live look at Main Beach: are kites up, and how crowded is the launch? Pay up to $5.

Your assistant calls `request_live_look` and replies with a look id and a link to its page, `https://fringe.travel/look/<id>`. Open that link on your phone to watch it come in.

A look moves through these stages:

| Status | What it means |
|---|---|
| `open` | Waiting for a local to claim it |
| `claimed` | A local is on the way to film it |
| `verifying` | The clip is in and being checked |
| `fulfilled` | Delivered: the answer, what the local saw, and the clip |
| `expired` | Nobody filmed it in time; the hold came back in full |
| `refunded` | You cancelled it; the hold came back in full |

### 4. Follow it up

> Check on my live look.

> Is my Main Beach look done yet?

> Cancel my live look.

Your assistant calls `get_live_look_status` or `cancel_live_look`. Assistants don't watch in the background, so ask again in a few minutes, or pass a `webhook_url` if your app should be told.

### Tips

* **Name the price.** "Pay up to $5" sets `max_price_usd`. Without it, your assistant has to guess or ask you.
* **Ask one clear thing.** "Are kites up and how crowded is the launch?" gets a better clip than "What's it like?"
* **Give the place as people call it**, or coordinates. If more than one Spot matches, the tool returns the candidates and your assistant picks one or asks you.
* **Give it time.** Set `timeout_min` from 15 to 240 minutes (60 by default). A longer window gives more locals a chance to reach it.
* **Keep approvals on for paid calls.** Most clients ask before running a tool. Let the free ones run, and keep confirming `request_live_look`, since it holds credits.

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
