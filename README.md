# AI Short-Form Video Generation Pipeline

An n8n portfolio project that turns a structured content brief into a validated vertical advertising video. It reduces manual handoffs between copy generation, visual generation, voiceover, media assembly, and delivery while keeping validation and failures visible in one workflow.

## Key features

- Validates and normalizes webhook input.
- Produces schema-constrained content with the OpenAI Responses API.
- Enforces voiceover limits of 6, 14, or 22 words for 4, 8, or 12 seconds.
- Uses a deterministic short-script fallback when AI output fails validation.
- Runs Sora video generation and OpenAI TTS from both content branches.
- Polls asynchronous video jobs with a 30-second interval and a 10-attempt limit.
- Handles completed, failed, in-progress, unknown, and timeout states.
- Writes execution-scoped binary files, merges audio/video, and validates the result with FFprobe.
- Returns HTTP 200 only after the final MP4 has been read and validated.

## Business use cases

Social media agencies, small-business content teams, marketing departments, and automated campaign prototyping can use the pattern to shorten the path from brief to reviewable creative.

## Architecture

```mermaid
flowchart TD
  W[Webhook brief] --> N[Normalize and validate]
  N -->|invalid| E[HTTP 400]
  N -->|valid| A[Structured AI content]
  A --> V{Package valid?}
  V -->|yes| P[Prepared AI package]
  V -->|no| F[Safe fallback package]
  P --> S[Sora job]
  F --> S
  P --> T[TTS voiceover]
  F --> T
  S --> L[Bounded polling]
  L -->|failed or invalid status| X[Stop with error]
  L -->|completed| D[Download video]
  D --> M[Write video]
  T --> U[Write audio]
  M --> J[Merge branches]
  U --> J
  J --> C[FFmpeg mux]
  C --> Q[FFprobe]
  Q --> R[Validate streams, duration, size]
  R --> B[Read final MP4]
  B --> O[HTTP 200 completed]
```

## Tech stack

n8n 2.29.8, OpenAI Responses API, OpenAI Video API/Sora, OpenAI Text-to-Speech, FFmpeg, FFprobe, Docker, and webhooks.

## Input contract

POST JSON to the workflow webhook:

```json
{
  "brand": "BrightSmile Dental",
  "topic": "A calm and comfortable dental checkup",
  "audience": "Adults who feel nervous about dental visits",
  "platform": "instagram_reels",
  "tone": "warm and reassuring",
  "duration_seconds": 4,
  "call_to_action": "Book your consultation"
}
```

Supported platforms are `instagram_reels`, `tiktok`, and `youtube_shorts`; duration must be `4`, `8`, or `12`.

Validation error (HTTP 400):

```json
{"success":false,"status":"validation_error","message":"Check brand, topic, audience, platform, tone, duration_seconds, and call_to_action."}
```

Successful response (HTTP 200):

```json
{"success":true,"status":"completed","request_id":"content_<execution>_<timestamp>","video_job_id":"<openai-video-job-id>","message":"Video generation and media validation completed successfully."}
```

The response intentionally does not embed the binary video. The workflow reads it into n8n and records `/files/n8n-final-<execution-id>.mp4`; adapt delivery to object storage in production.

## Setup

1. Copy `.env.example` to `.env` and fill in the n8n host values.
2. Build and start: `docker compose -f compose.example.yaml up --build -d`.
3. Open n8n and create OpenAI credentials in **Credentials**. No OpenAI key belongs in the workflow or Compose file.
4. Import `workflows/ai-short-form-video-generation.json`.
5. Assign the OpenAI credential to the Responses, Sora, status, download, and TTS nodes.
6. Confirm Execute Command is allowed, then activate the workflow only after reviewing paid API usage.

The Docker image includes FFmpeg and FFprobe. Compose mounts `./files:/files` and sets `N8N_RESTRICT_FILE_ACCESS_TO=/files`. A persistent volume stores n8n state. This workflow requires self-hosted n8n because hosted environments may not expose Execute Command or local binaries.

## Environment variables

See `.env.example`. `N8N_VERSION` should remain `2.29.8` for the documented compatibility target. `N8N_RUNNERS_AUTH_TOKEN` is a placeholder for deployments that use task runners; generate a strong value when applicable.

## Test scenarios

The manual matrix and verified run details are in [docs/testing.md](docs/testing.md).

### Verified 4-second end-to-end run

On July 28, 2026, the workflow completed a live OpenAI-backed run using the AI-generated content package:

- requested and final duration: 4 seconds;
- total workflow time: approximately 3 minutes 13 seconds;
- final file size: 1,761,739 bytes (about 1.68 MB);
- voiceover completed without being cut off;
- audio and video were manually checked and found synchronized;
- approximate API cost: EUR 0.40.

The n8n execution reached `Respond: Completed`. Postman did not retain the final HTTP response because the request exceeded its 30-second response timeout; this is a client-side limitation and does not change the successful workflow execution shown below.

![Successful n8n execution](evidence/successful-execution.png)

[Download the verified 4-second MP4 sample](evidence/sample-final-4s.mp4)

Only the 4-second scenario is claimed as a verified live run. The 8- and 12-second scenarios remain planned tests.

## Error handling and security

Invalid briefs return HTTP 400. Invalid AI content takes the fallback branch. Paid API, download, filesystem, FFmpeg, and FFprobe failures stop execution. Polling stops after 10 checks and unknown statuses fail clearly. See [docs/security.md](docs/security.md) for credential, webhook, logging, rate-limit, cost-control, and privacy guidance.

## Known limitations

- Requires self-hosted n8n with Execute Command enabled.
- FFmpeg and FFprobe must exist inside the n8n container.
- Sora availability and pricing depend on the OpenAI account.
- Generated media may require human review; this project has no approval interface.
- Temporary local storage is not preferred for production.
- Exact speech timing depends on generated voiceover; FFmpeg pads short audio and caps output duration.
- The webhook execution remains open while polling and media processing complete.

## Future improvements

Object storage, Telegram/Slack approval, database job tracking, signed download URLs, monitoring, scheduled cleanup, and configurable voices/formats are reasonable next steps; none are implemented here.

## Portfolio summary

This project demonstrates API orchestration, asynchronous bounded polling, binary file handling, schema and media validation, fallback logic, FFmpeg processing, Docker customization, and explicit error handling in a portable n8n export.

## License

MIT.
