# Setup

## Requirements

- Docker Engine with Compose.
- An OpenAI account with access to the required Responses, TTS, and Video/Sora APIs.
- A deployment where paid generation cost and webhook exposure are controlled.

## Installation

1. Copy `.env.example` to `.env` and set host/protocol/webhook values.
2. Run `docker compose -f compose.example.yaml up --build -d`.
3. Verify inside the container: `ffmpeg -version` and `ffprobe -version`.
4. Open n8n at the configured host.
5. Create OpenAI credentials in the n8n Credentials UI.
6. Import `workflows/ai-short-form-video-generation.json`.
7. Assign the credential to all OpenAI/HTTP nodes that request it.
8. Review Execute Command policy, webhook authentication, API budgets, and retention before activation.

The safe export deliberately contains no credential IDs or names. Imported credential assignments are therefore expected.

## Import verification

Confirm that every node imports, the two outputs of `AI Package Valid?` reach both Sora and TTS, the Merge has two inputs, the webhook uses response-node mode, and `/files` is writable by the `node` user.
