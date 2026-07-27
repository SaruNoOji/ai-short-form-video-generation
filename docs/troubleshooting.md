# Troubleshooting

## Workflow cannot access a file

Confirm `./files:/files`, `N8N_RESTRICT_FILE_ACCESS_TO=/files`, directory ownership, and that every expression resolves to `/files/n8n-...-$execution.id`.

## Execute Command is unavailable

This project requires self-hosted n8n and an execution configuration that permits Execute Command. Hosted n8n plans may not support it.

## FFmpeg fails

Run `ffmpeg -version` inside the n8n container. Check that both branch files exist and have the same execution ID. Inspect stderr without publishing client data.

## FFprobe validation fails

The validator rejects malformed JSON, missing audio/video, zero duration, and zero size. Run the documented FFprobe command against the final file inside the container.

## Polling times out

The job did not complete within 10 checks at 30-second intervals. Check provider status and account access; increase limits only after considering webhook timeouts and cost.

## Credential error after import

Expected: the public export strips credential bindings. Create/select an OpenAI credential on each relevant node.

## Voiceover timing differs

TTS timing is nondeterministic. The mux pads short audio and caps the output at requested duration, but a long voiceover can still be cut; keep scripts within the enforced limits.
