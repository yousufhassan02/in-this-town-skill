"""The free offline voice model (Kokoro), downloaded once to ~/.cache/kokoro (about 340 MB).

    python <skill>/tools/kokoro_model.py        download it now (or say it is already here)

The two files come from the kokoro-onnx project's own release page. Each download is checked against
the SHA-256 below, so a truncated or swapped file is deleted instead of used.
"""
import hashlib
import os
import sys
import urllib.request

CACHE = os.path.join(os.path.expanduser("~"), ".cache", "kokoro")
FILES = {
    "kokoro-v1.0.onnx": ("https://github.com/thewh1teagle/kokoro-onnx/releases/download/model-files-v1.0/kokoro-v1.0.onnx",
                         "7d5df8ecf7d4b1878015a32686053fd0eebe2bc377234608764cc0ef3636a6c5"),
    "voices-v1.0.bin": ("https://github.com/thewh1teagle/kokoro-onnx/releases/download/model-files-v1.0/voices-v1.0.bin",
                        "bca610b8308e8d99f32e6fe4197e7ec01679264efed0cac9140fe9c29f1fbf7d"),
}


def _sha256(path):
    h = hashlib.sha256()
    with open(path, "rb") as f:
        for block in iter(lambda: f.read(1 << 20), b""):
            h.update(block)
    return h.hexdigest()


def ensure(quiet=False):
    """Paths to (model, voices), downloading them the first time. Raises SystemExit if a file is corrupt."""
    os.makedirs(CACHE, exist_ok=True)
    out = []
    for name, (url, want) in FILES.items():
        path = os.path.join(CACHE, name)
        if os.path.exists(path):
            if _sha256(path) != want:
                sys.exit("%s is damaged (its checksum does not match). Delete it and run this again:\n    %s"
                         % (path, path))
        else:
            if not quiet:
                print("downloading the free voice model:", name, "(this happens once)", flush=True)
            tmp = path + ".part"
            urllib.request.urlretrieve(url, tmp)
            if _sha256(tmp) != want:
                os.remove(tmp)
                sys.exit("the download of %s did not match its checksum; try again." % name)
            os.replace(tmp, path)
        out.append(path)
    return out[0], out[1]


if __name__ == "__main__":
    m, v = ensure()
    print("voice model ready:\n ", m, "\n ", v)
