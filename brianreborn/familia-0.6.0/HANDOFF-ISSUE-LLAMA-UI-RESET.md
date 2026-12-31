# Handoff: reset Familia Llama UI deployment and validate from the real Firefox client

## Summary

The current Llama UI deployment cannot be considered validated. Previous checks relied on `curl` and terminal process state while the user was testing Firefox. That produced false confidence: HTTP 200 responses were reported as proof that the browser UI worked, but no successful Firefox render or prompt submission was demonstrated.

## Known evidence

- The gateway process was observed on `127.0.0.1:18080`.
- `curl http://localhost:18080/llama-ui` fell back from `::1` to IPv4 and returned HTML.
- Direct API probes returned 200, but these do not validate browser JavaScript, cookies, asset loading, CORS/CSP, or UI prompt submission.
- Attempts to capture Firefox using xdotool, X11 `xwd`, and KDE Spectacle did not produce an inspectable screenshot in this environment.
- Therefore browser behavior, the actual active URL, and the rendered error remain unknown.

## Required reset

1. Stop all Familia graph/router/gateway/model processes by exact PID and verify no listeners remain.
2. Remove only the generated runtime graph/cache and recreate it from the canonical installer/config; preserve source and user data.
3. Choose one explicit browser URL and bind family consistently (IPv4 or IPv6); do not rely on ambiguous `localhost` fallback.
4. Start the graph with a captured stdout/stderr/exit ledger.
5. Validate from the actual Firefox instance: page render, console, network requests, cookie, model list, and one prompt. Record screenshots or exported HAR/console evidence.
6. Only after that, repair implementation issues and commit the validated change set.

## Acceptance criteria

- Firefox visibly renders `/llama-ui`.
- No console errors or failed JS/assets requests.
- Prompt submission succeeds in Firefox and returns a model response.
- The exact URL, bind address, process PIDs, commit, and evidence artifacts are recorded.

## Do not repeat

Do not claim the UI works from curl/API probes alone, and do not claim Firefox was tested without inspectable browser evidence.
