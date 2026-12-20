"""Send one prompt to the project's opt-in Vibe container."""
import fcntl
import socket
import subprocess
import sys
from pathlib import Path

LIMIT = 32768
TIMEOUT = 180


def reply(prompt):
    if not prompt.strip() or len(prompt) > LIMIT:
        return b"1Expected 1 to 32768 bytes of prompt text.\n"
    try:
        result = subprocess.run(
            [Path.home() / ".venv/bin/vibe", "-p", "--max-turns", "1",
             "--enabled-tools", "__no_tools__"],
            input=prompt, stdout=subprocess.PIPE, timeout=TIMEOUT,
        )
    except subprocess.TimeoutExpired:
        return b"1Vibe timed out.\n"
    if result.returncode:
        return b"1Vibe failed. Check the relay terminal for details.\n"
    return b"0" + result.stdout


def serve(path):
    with socket.socket(socket.AF_UNIX) as server:
        server.bind(str(path))
        server.listen(1)
        print("Vibe relay ready. Press Ctrl-C to stop.", flush=True)
        while True:
            conn, _ = server.accept()
            with conn:
                try:
                    conn.settimeout(10)
                    with conn.makefile("rb") as stream:
                        conn.sendall(reply(stream.read(LIMIT + 1)))
                except OSError as error:
                    print(error, file=sys.stderr)


def ask(prompt):
    with socket.socket(socket.AF_UNIX) as client:
        client.settimeout(TIMEOUT + 15)
        client.connect(str(Path.home() / ".vibe-relay/socket"))
        client.sendall(prompt)
        client.shutdown(socket.SHUT_WR)
        with client.makefile("rb") as stream:
            status = stream.read(1)
            if not status:
                sys.exit("Vibe relay disconnected.")
            output = sys.stdout if status == b"0" else sys.stderr
            output.buffer.write(stream.read())
            return int(status)


if __name__ == "__main__":
    try:
        if sys.argv[1:] == ["--serve"]:
            path = Path("/relay/socket")
            with path.with_suffix(".lock").open("a") as lock:
                fcntl.flock(lock, fcntl.LOCK_EX | fcntl.LOCK_NB)
                path.unlink(missing_ok=True)
                try:
                    serve(path)
                finally:
                    path.unlink(missing_ok=True)
        else:
            data = " ".join(sys.argv[1:]).encode() if sys.argv[1:] else sys.stdin.buffer.read(LIMIT + 1)
            sys.exit(ask(data))
    except KeyboardInterrupt:
        sys.exit(130)
    except OSError as error:
        sys.exit(f"Vibe relay unavailable ({error}).")
