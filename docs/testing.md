# Manual test matrix

These are planned manual scenarios, not claimed test results. Run them in a non-production n8n instance with budget controls.

| Scenario | Input / fault | Expected branch | Expected result | HTTP | Manual checks |
|---|---|---|---|---:|---|
| Valid request | `examples/valid-request.json` | Validation true | Completed media | 200 | IDs, audio/video, duration, readable MP4 |
| Missing field | Remove `brand` | Validation false | Validation error | 400 | No paid nodes execute |
| Unsupported platform | `platform=facebook` | Validation false | Validation error | 400 | No paid nodes execute |
| Unsupported duration | `duration_seconds=7` | Validation false | Validation error | 400 | No paid nodes execute |
| AI output valid | Schema-valid package within limit | AI true | AI package used | 200 | Script word count; both Sora/TTS start |
| AI output invalid | Over-limit/malformed package | AI false | Fallback used | 200 | Fallback limit; both Sora/TTS start |
| Video completed | Mock/status reaches completed | Completed output | Download and mux | 200 | Poll count and binary.video |
| Video failed | Mock/status is failed | Failed output | Clear stop error | n/a | No download/mux |
| In progress timeout | Mock 10 in-progress replies | Poll loop | Clear timeout | n/a | Exactly 10 checks, 30-second wait |
| Unknown status | Mock unsupported status | Status evaluator | Clear unknown-status error | n/a | No loop |
| TTS failure | Force credential/API error | TTS branch | Execution fails | n/a | Sora branch cannot yield false success |
| Video download failure | Invalid/missing content response | Download branch | Execution fails | n/a | No video file/mux |
| File write failure | Make `/files` unwritable | Write node | Execution fails | n/a | Permission error is visible |
| FFmpeg failure | Supply corrupt input | Execute Command | Execution fails | n/a | stderr and no success response |
| Missing audio in final | Produce video-only test file | Media validator | Invalid media error | n/a | `has_audio=false` |
| Final read succeeds | Valid final MP4 | Read node | Completed record | 200 | `binary.data`, media_validation, path |

For API-independent checking, use mocked HTTP responses or disabled paid nodes in a copy of the workflow. Do not treat static JSON validation as an end-to-end test.
