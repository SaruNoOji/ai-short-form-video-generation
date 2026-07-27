# Security

- Store API secrets only in n8n Credentials. Never place them in workflow JSON, Compose, examples, logs, or screenshots.
- This export removes credential IDs/names, webhook IDs, instance IDs, internal metadata, and pinned data.
- Add webhook authentication, TLS, allowlisting where practical, rate limiting, and request-size controls for production.
- `N8N_RESTRICT_FILE_ACCESS_TO=/files` limits file nodes; keep the mount dedicated to this workload.
- Do not log prompts or responses containing personal/client data. Use fictional examples and minimize submitted data.
- Configure OpenAI budget alerts, rate limits, maximum concurrency, and explicit authorization because video generation is paid.
- Keep execution data only as long as needed and redact it before support sharing.
- Run `scripts/cleanup-files.sh` on a controlled schedule only after output delivery. It refuses paths other than `/files`.
- Prefer private object storage, retention rules, malware scanning where relevant, and signed download URLs in production.
- Review generated media for policy, factual, brand, accessibility, and licensing concerns before publishing.

No real client data, production URL, or secret should be committed.
