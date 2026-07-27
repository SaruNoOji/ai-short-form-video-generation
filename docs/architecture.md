# Architecture

The webhook normalizes fields before a strict validation gate. Valid briefs go to schema-constrained content generation; a second gate either accepts the package or builds a deterministic, duration-limited fallback. Both branches start Sora and TTS.

Sora is asynchronous. The workflow waits 30 seconds, requests status, and uses the Code node's run index to expose `poll_attempt` and `max_poll_attempts`. It accepts only `completed`, `failed`, or `in_progress`, and stops after 10 checks. Completed video and TTS binary data are written to execution-scoped paths under `/files`.

Merge waits for the audio and video branches. FFmpeg maps video from input 0 and audio from input 1, copies video, encodes AAC audio, pads short audio, caps duration, and enables faststart. FFprobe emits JSON; a Code node requires audio and video streams plus positive duration and size before n8n reads the MP4 and responds.

Local files are:

- `/files/n8n-video-<execution-id>.mp4`
- `/files/n8n-audio-<execution-id>.mp3`
- `/files/n8n-final-<execution-id>.mp4`

The final file remains available after the response. Use the cleanup script only after downstream delivery, or replace local persistence with object storage.
