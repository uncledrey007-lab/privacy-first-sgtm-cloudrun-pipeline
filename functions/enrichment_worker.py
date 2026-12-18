import base64, hashlib, json
from datetime import datetime, timezone

def enrich_event(cloud_event):
    raw = json.loads(base64.b64decode(cloud_event.data["message"]["data"]).decode())
    email = raw.pop("email", "").strip().lower()
    raw["user_sha256"] = hashlib.sha256(email.encode()).hexdigest() if email else None
    raw["processed_at"] = datetime.now(timezone.utc).isoformat()
    return raw
