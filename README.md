# SRE Pre-Test

## Challenge 1: Count HTTP 500 errors

Counts HTTP 500 errors from the last 10 minutes in every `*.log` file in a directory.

```bash
cd challenge-1
./generate-logs.sh                        # optional: fresh dummy logs into ./logs (needs Docker)
./count-500.sh logs                       # last 10 minutes from now
./count-500.sh . "2023-02-17 09:45:00"    # sample log from the brief, at a fixed time
```

Usage: `./count-500.sh [DIR] [NOW]`. `DIR` defaults to `.`, and `NOW` defaults to the current time.

```
$ ./count-500.sh logs "2026-12-18 17:25:00"
Executed at 2026-12-18T17:25:00.000

There were        0 HTTP 500 errors in ./171800-access.log in the last 10 minutes.
There were       20 HTTP 500 errors in ./171900-access.log in the last 10 minutes.
There were       22 HTTP 500 errors in ./172000-access.log in the last 10 minutes.
There were       22 HTTP 500 errors in ./172100-access.log in the last 10 minutes.
There were       16 HTTP 500 errors in ./172200-access.log in the last 10 minutes.
```

How it works:
- `date` gives the time window.
- `awk` reads the status (`$9`) and the timestamp (`$4`) of each line, then counts the 500s inside the window.

It runs on Linux and macOS, and assumes the logs and the machine are in the same timezone.

Dummy logs come from [kscarlett/nginx-log-generator](https://github.com/kscarlett/nginx-log-generator), split into one file per minute.

## Challenge 2: Welcome page behind an nginx reverse proxy

```bash
cd challenge-2
docker compose up -d --build
curl http://localhost:8080    # Welcome Fellas!
docker compose down
```

```
browser → localhost:8080 → reverse-proxy (nginx) → web (nginx + index.html)
```

- `web`: serves `index.html` (`Dockerfile`).
- `reverse-proxy`: reverse proxy to `web` (`nginx.conf`). It is the only service with a published port.
- Both run on the `webnet` network.
