# Minimal client for Roblox Studio's built-in MCP server (macOS, Windows, Linux).
# Studio must be open with a place, and "Enable Studio as MCP server" must be on
# (Assistant > ... > Manage MCP Servers).
import base64
import json
import os
import select
import subprocess
import sys
import time

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import env  # noqa: E402


class Studio:
    def __init__(self, place="Place1"):
        self.p = subprocess.Popen(env.studio_mcp_cmd(), stdin=subprocess.PIPE, stdout=subprocess.PIPE,
                                  stderr=subprocess.DEVNULL)
        self.n, self.buf = 0, b""
        self.rpc("initialize", {"protocolVersion": "2025-03-26", "capabilities": {},
                                "clientInfo": {"name": "in-this-town", "version": "1"}})
        self.send({"jsonrpc": "2.0", "method": "notifications/initialized"})
        for _ in range(40):  # the proxy needs a few seconds to find the open Studio
            studios = json.loads(self.tool("list_roblox_studios", {}, raw=True)[0]["text"])["studios"]
            found = [s for s in studios if s["name"] == place] if place else studios
            if found:
                self.id = found[0]["id"]
                self.place = found[0]["name"]
                return
            time.sleep(1)
        raise RuntimeError("no open Studio place named %r. Open your place in Studio, or pass the name you "
                           "saved it under: Studio(place=\"MyPlace\"). Names seen: %s"
                           % (place, [s["name"] for s in studios]))

    def send(self, msg):
        self.p.stdin.write((json.dumps(msg) + "\n").encode())
        self.p.stdin.flush()

    def rpc(self, method, params, timeout=60):
        self.n += 1
        self.send({"jsonrpc": "2.0", "id": self.n, "method": method, "params": params})
        end = time.time() + timeout
        while time.time() < end:
            while b"\n" in self.buf:
                line, self.buf = self.buf.split(b"\n", 1)
                try:
                    d = json.loads(line)
                except ValueError:
                    continue
                if d.get("id") == self.n:
                    if "error" in d:
                        raise RuntimeError(d["error"])
                    return d["result"]
            chunk = self._read()
            if chunk is None:
                continue
            if not chunk:
                raise RuntimeError("StudioMCP closed")
            self.buf += chunk
        raise TimeoutError(method + " timed out (is the Studio window visible?)")

    def _read(self):
        """One chunk of the server's output, or None if nothing arrived within a second."""
        if sys.platform == "win32":  # select() does not take pipes on Windows
            return self.p.stdout.read1(1 << 20)
        return self.p.stdout.read1(1 << 20) if select.select([self.p.stdout], [], [], 1)[0] else None

    def tool(self, name, args, raw=False):
        r = self.rpc("tools/call", {"name": name, "arguments": args})
        if r.get("isError"):
            raise RuntimeError(r["content"][0].get("text", "")[:800])
        return r["content"] if raw else r

    def luau(self, code):
        c = self.tool("execute_luau", {"code": code, "datamodel_type": "Edit", "studio_id": self.id}, raw=True)
        return c[0].get("text", "") if c else ""

    def capture(self, cam):
        """PNG bytes from a camera given as [x, y, z, lookX, lookY, lookZ]."""
        pos, look = cam[:3], cam[3:]
        for _ in range(5):
            try:
                for c in self.tool("screen_capture", {"studio_id": self.id, "capture_id": "f%d" % self.n,
                                                      "camera_position": pos, "look_at_position": look}, raw=True):
                    if c["type"] == "image":
                        return base64.b64decode(c["data"])
            except (RuntimeError, TimeoutError) as e:
                print("capture retry:", e)
            time.sleep(1)
        raise RuntimeError("screen capture failed 5 times")

    def close(self):
        try:
            self.p.kill()
        except Exception:
            pass


if __name__ == "__main__":
    s = Studio(sys.argv[1] if len(sys.argv) > 1 else "Place1")
    print("connected to", s.place, "->", s.luau('return "Studio says hello"'))
    s.close()
