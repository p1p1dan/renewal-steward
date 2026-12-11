"""续费管家自托管同步服务。数据只存在 DATA_DIR 下的 SQLite，不上传公共云。"""

from __future__ import annotations

import json
import os
import sqlite3
import uuid
from contextlib import contextmanager
from datetime import datetime, timezone
from typing import Any

from fastapi import FastAPI, HTTPException, Request
from fastapi.middleware.cors import CORSMiddleware
from fastapi.responses import JSONResponse, PlainTextResponse

ENTITY_TYPES = {
    "credit-cards": "creditCard",
    "static-ips": "staticIp",
    "servers": "server",
    "deployed-apps": "deployedApp",
    "domains": "domain",
    "claude-teams": "claudeTeam",
    "subscriptions": "subscription",
    "ledger-entries": "ledgerEntry",
}
TYPE_TO_COLL = {v: k for k, v in ENTITY_TYPES.items()}
BACKUP_KEYS = {
    "creditCard": "creditCards",
    "staticIp": "staticIps",
    "server": "servers",
    "deployedApp": "deployedApps",
    "domain": "domains",
    "claudeTeam": "claudeTeams",
    "subscription": "subscriptions",
    "ledgerEntry": "ledgerEntries",
}
FK_GUID_FIELDS = {
    "staticIp": {"serverGuid": "server", "domainGuid": "domain"},
    "deployedApp": {"serverGuid": "server"},
    "domain": {"creditCardGuid": "creditCard", "staticIpGuid": "staticIp"},
    "claudeTeam": {
        "creditCardGuid": "creditCard",
        "domainGuid": "domain",
        "staticIpGuid": "staticIp",
    },
    "subscription": {"creditCardGuid": "creditCard"},
}

def utc_now() -> datetime:
    return datetime.now(timezone.utc)


def to_iso(dt: datetime) -> str:
    if dt.tzinfo is None:
        dt = dt.replace(tzinfo=timezone.utc)
    return dt.astimezone(timezone.utc).isoformat().replace("+00:00", "Z")


def parse_utc(value: Any) -> datetime | None:
    if value is None or value == "":
        return None
    if isinstance(value, datetime):
        return value if value.tzinfo else value.replace(tzinfo=timezone.utc)
    if not isinstance(value, str):
        return None
    raw = value.strip()
    if raw.endswith("Z"):
        raw = raw[:-1] + "+00:00"
    try:
        dt = datetime.fromisoformat(raw)
    except ValueError:
        return None
    if dt.tzinfo is None:
        dt = dt.replace(tzinfo=timezone.utc)
    return dt.astimezone(timezone.utc)


def incoming_wins(incoming: datetime | None, existing: datetime | None) -> bool:
    """Last-write-wins：较新者胜；时间相同或无法比较时服务器（已有）胜。"""
    if incoming is None:
        return False
    if existing is None:
        return True
    return incoming > existing


def data_dir() -> str:
    return os.environ.get("DATA_DIR") or os.path.join(os.path.dirname(__file__), "data")


def db_path() -> str:
    os.makedirs(data_dir(), exist_ok=True)
    return os.path.join(data_dir(), "renewal_steward.db")


def api_token() -> str:
    return (os.environ.get("API_TOKEN") or "").strip()


@contextmanager
def connect():
    con = sqlite3.connect(db_path())
    con.row_factory = sqlite3.Row
    con.execute("PRAGMA journal_mode=WAL")
    con.execute("PRAGMA foreign_keys=ON")
    con.execute(
        """
        CREATE TABLE IF NOT EXISTS records (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          guid TEXT NOT NULL UNIQUE,
          entity_type TEXT NOT NULL,
          data TEXT NOT NULL,
          updated_at TEXT NOT NULL,
          deleted INTEGER NOT NULL DEFAULT 0
        )
        """
    )
    con.execute(
        "CREATE INDEX IF NOT EXISTS idx_records_type ON records(entity_type, deleted)"
    )
    con.execute(
        "CREATE INDEX IF NOT EXISTS idx_records_updated ON records(updated_at)"
    )
    try:
        yield con
        con.commit()
    except Exception:
        con.rollback()
        raise
    finally:
        con.close()


def init_db() -> None:
    with connect() as con:
        con.execute(
            """
            CREATE TABLE IF NOT EXISTS records (
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              guid TEXT NOT NULL UNIQUE,
              entity_type TEXT NOT NULL,
              data TEXT NOT NULL,
              updated_at TEXT NOT NULL,
              deleted INTEGER NOT NULL DEFAULT 0
            )
            """
        )
        con.execute(
            "CREATE INDEX IF NOT EXISTS idx_records_type ON records(entity_type, deleted)"
        )
        con.execute(
            "CREATE INDEX IF NOT EXISTS idx_records_updated ON records(updated_at)"
        )


app = FastAPI(
    title="续费管家同步 API",
    version="1.2.0",
    description="自托管同步与资料代填接口。所有 /v1 请求需在 Authorization: Bearer <token> 或 X-API-Token 中携带密钥。冲突策略为按 updatedAt 的 last-write-wins，时间相同则服务器获胜。",
)
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_methods=["*"],
    allow_headers=["*"],
)


@app.on_event("startup")
def _startup() -> None:
    if not api_token() or api_token() in {"please-change-me-with-openssl-rand-hex-32", "please-change-me"}:
        raise RuntimeError(
            "请设置环境变量 API_TOKEN（例如：openssl rand -hex 32），不要使用示例值。"
        )
    init_db()


def _extract_token(request: Request) -> str:
    header = request.headers.get("authorization") or ""
    if header.lower().startswith("bearer "):
        return header[7:].strip()
    return (request.headers.get("x-api-token") or "").strip()


@app.middleware("http")
async def auth_middleware(request: Request, call_next):
    path = request.url.path
    if path in {"/health", "/docs", "/redoc", "/openapi.json"} or path.startswith("/docs"):
        return await call_next(request)
    if path.startswith("/v1"):
        expected = api_token()
        got = _extract_token(request)
        if not expected or got != expected:
            # 使用恒定时间比较
            import hmac

            if not expected or not hmac.compare_digest(got, expected):
                return JSONResponse({"error": "unauthorized"}, status_code=401)
    return await call_next(request)


@app.get("/health")
def health():
    return {"ok": True, "service": "renewal-steward-sync", "version": "1.2.0"}


@app.get("/v1/status")
def status():
    with connect() as con:
        live = con.execute("SELECT COUNT(*) AS n FROM records WHERE deleted = 0").fetchone()["n"]
        tombs = con.execute("SELECT COUNT(*) AS n FROM records WHERE deleted = 1").fetchone()["n"]
    return {
        "ok": True,
        "serverTime": to_iso(utc_now()),
        "liveRecords": live,
        "tombstones": tombs,
    }


def _row_to_record(row: sqlite3.Row, include_deleted: bool = True) -> dict[str, Any]:
    data = json.loads(row["data"] or "{}")
    rec = {
        "guid": row["guid"],
        "entityType": row["entity_type"],
        "updatedAt": row["updated_at"],
        "deleted": bool(row["deleted"]),
        "data": data,
        "id": row["id"],
    }
    if not include_deleted and rec["deleted"]:
        return rec
    return rec


def _public(row: sqlite3.Row) -> dict[str, Any]:
    data = json.loads(row["data"] or "{}")
    body = {
        "id": row["id"],
        "guid": row["guid"],
        "updatedAt": row["updated_at"],
        **data,
    }
    return body


def _get_by_guid(con: sqlite3.Connection, guid: str) -> sqlite3.Row | None:
    return con.execute("SELECT * FROM records WHERE guid = ?", (guid,)).fetchone()


def _get_live_by_id(con: sqlite3.Connection, entity: str, rec_id: int) -> sqlite3.Row | None:
    return con.execute(
        "SELECT * FROM records WHERE id = ? AND entity_type = ? AND deleted = 0",
        (rec_id, entity),
    ).fetchone()


def _guid_of(con: sqlite3.Connection, entity: str, rec_id: int | None) -> str | None:
    if rec_id is None:
        return None
    row = _get_live_by_id(con, entity, int(rec_id))
    return row["guid"] if row else None


def _id_of(con: sqlite3.Connection, guid: str | None) -> int | None:
    if not guid:
        return None
    row = _get_by_guid(con, guid)
    if row is None or row["deleted"]:
        return None
    return int(row["id"])


def _normalize_payload(con: sqlite3.Connection, entity: str, payload: dict[str, Any]) -> dict[str, Any]:
    data = dict(payload)
    data.pop("id", None)
    data.pop("guid", None)
    data.pop("entityType", None)
    data.pop("deleted", None)
    data.pop("updatedAt", None)
    data.pop("data", None)
    # 允许用服务器整数 id 填写关联，转成 guid
    id_to_guid = {
        "creditCardId": ("creditCardGuid", "creditCard"),
        "staticIpId": ("staticIpGuid", "staticIp"),
        "serverId": ("serverGuid", "server"),
        "domainId": ("domainGuid", "domain"),
        "linkedId": ("linkedGuid", None),
    }
    for id_key, (guid_key, typ) in id_to_guid.items():
        if id_key in data and data[id_key] is not None and not data.get(guid_key):
            typ_use = typ
            if typ_use is None:
                typ_use = data.get("linkedType")
                # API 可能用 ResourceType 名字
                aliases = {
                    "creditCard": "creditCard",
                    "staticIp": "staticIp",
                    "server": "server",
                    "deployedApp": "deployedApp",
                    "domain": "domain",
                    "claudeTeam": "claudeTeam",
                }
                typ_use = aliases.get(str(typ_use or ""))
            if typ_use:
                g = _guid_of(con, typ_use, int(data[id_key]))
                if g:
                    data[guid_key] = g
    if entity == "claudeTeam":
        emails = data.get("seatEmails") or []
        if isinstance(emails, str):
            try:
                emails = json.loads(emails)
            except json.JSONDecodeError:
                emails = []
        if not isinstance(emails, list):
            emails = []
        data["seatEmails"] = [str(e).strip() if e is not None else "" for e in emails]
        try:
            data["seatCount"] = max(1, min(99, int(data.get("seatCount") or 1)))
        except (TypeError, ValueError):
            data["seatCount"] = 1
        # 截到席位数以内，去掉末尾空邮箱
        emails = data["seatEmails"][: data["seatCount"]]
        while emails and not str(emails[-1]).strip():
            emails.pop()
        data["seatEmails"] = emails
        _keep_invite_fields(data, entity)
    elif entity == "domain":
        _keep_invite_fields(data, entity)
    return data


def _invite_map(raw: Any) -> dict[str, str]:
    if isinstance(raw, str):
        try:
            raw = json.loads(raw)
        except json.JSONDecodeError:
            return {}
    if not isinstance(raw, dict):
        return {}
    out: dict[str, str] = {}
    for key, value in raw.items():
        email = str(key).strip().lower()
        if "@" not in email:
            continue
        text = "" if value is None else str(value).strip()
        if len(text) >= 10:
            text = text[:10]
        if len(text) == 10 and text[4] == "-" and text[7] == "-":
            out[email] = text
    return out


def _invite_date(raw: Any) -> str | None:
    if raw is None:
        return None
    text = str(raw).strip()
    if len(text) >= 10:
        text = text[:10]
    if len(text) == 10 and text[4] == "-" and text[7] == "-":
        return text
    return None


def _keep_invite_fields(data: dict[str, Any], entity: str) -> None:
    """只在请求带了这些字段时规范化，缺省时不要写成空对象，避免部分更新把邀请日清掉。"""
    if entity == "claudeTeam":
        if "seatInvitedAt" in data:
            data["seatInvitedAt"] = _invite_map(data.get("seatInvitedAt"))
        if "notedMemberInvites" in data:
            data["notedMemberInvites"] = _invite_map(data.get("notedMemberInvites"))
        if "invitedAt" in data:
            data["invitedAt"] = _invite_date(data.get("invitedAt"))
    elif entity == "domain" and "mailboxInvites" in data:
        data["mailboxInvites"] = _invite_map(data.get("mailboxInvites"))


_PRESERVE_IF_ABSENT = {
    "claudeTeam": ("seatInvitedAt", "notedMemberInvites", "invitedAt"),
    "domain": ("mailboxInvites",),
}


def _preserve_member_fields(entity: str, incoming: dict[str, Any], existing_data: dict[str, Any]) -> None:
    for key in _PRESERVE_IF_ABSENT.get(entity, ()):
        if key not in incoming and key in existing_data:
            incoming[key] = existing_data[key]


def _upsert(
    con: sqlite3.Connection,
    *,
    guid: str,
    entity: str,
    data: dict[str, Any],
    updated_at: datetime,
    deleted: bool,
) -> sqlite3.Row:
    existing = _get_by_guid(con, guid)
    iso = to_iso(updated_at)
    payload = json.dumps(data, ensure_ascii=False)
    if existing is None:
        con.execute(
            "INSERT INTO records(guid, entity_type, data, updated_at, deleted) VALUES (?,?,?,?,?)",
            (guid, entity, payload, iso, 1 if deleted else 0),
        )
    else:
        existing_ts = parse_utc(existing["updated_at"])
        if not incoming_wins(updated_at, existing_ts):
            return existing
        con.execute(
            "UPDATE records SET entity_type=?, data=?, updated_at=?, deleted=? WHERE guid=?",
            (entity, payload, iso, 1 if deleted else 0, guid),
        )
    row = _get_by_guid(con, guid)
    assert row is not None
    return row


@app.post("/v1/sync")
async def sync_all(request: Request):
    body = await request.json()
    incoming = body.get("records") or []
    if not isinstance(incoming, list):
        raise HTTPException(400, "records 必须是数组")
    accepted = rejected = created = 0
    with connect() as con:
        for item in incoming:
            if not isinstance(item, dict):
                rejected += 1
                continue
            guid = str(item.get("guid") or "").strip()
            entity = str(item.get("entityType") or "").strip()
            if not guid or entity not in TYPE_TO_COLL:
                rejected += 1
                continue
            ts = parse_utc(item.get("updatedAt")) or utc_now()
            deleted = bool(item.get("deleted"))
            data = item.get("data") if isinstance(item.get("data"), dict) else {}
            data = _normalize_payload(con, entity, data)
            existing = _get_by_guid(con, guid)
            if existing is not None and not deleted:
                _preserve_member_fields(entity, data, json.loads(existing["data"] or "{}"))
            if existing is None:
                _upsert(con, guid=guid, entity=entity, data=data, updated_at=ts, deleted=deleted)
                created += 1
                accepted += 1
            elif incoming_wins(ts, parse_utc(existing["updated_at"])):
                _upsert(con, guid=guid, entity=entity, data=data, updated_at=ts, deleted=deleted)
                accepted += 1
            else:
                rejected += 1
        rows = con.execute("SELECT * FROM records").fetchall()
    records = [_row_to_record(r) for r in rows]
    return {
        "serverTime": to_iso(utc_now()),
        "accepted": accepted,
        "rejected": rejected,
        "created": created,
        "records": records,
    }


@app.get("/v1/upcoming")
def upcoming(days: int = 30):
    days = max(0, min(days, 3650))
    today = utc_now().date()
    items = []
    with connect() as con:
        rows = con.execute(
            "SELECT * FROM records WHERE deleted = 0 AND entity_type IN "
            "('domain','staticIp','server','deployedApp','claudeTeam','subscription')"
        ).fetchall()
        for row in rows:
            data = json.loads(row["data"] or "{}")
            exp = _expiry_of(data)
            if exp is None:
                continue
            delta = (exp.date() - today).days
            if delta > days:
                continue
            title = (
                data.get("name")
                or data.get("account")
                or data.get("address")
                or row["guid"]
            )
            items.append(
                {
                    "id": row["id"],
                    "guid": row["guid"],
                    "entityType": row["entity_type"],
                    "title": title,
                    "expiryDate": data.get("expiryDate"),
                    "daysUntil": delta,
                    "fee": data.get("fee"),
                    "currency": data.get("currency"),
                }
            )
    items.sort(key=lambda x: (x["daysUntil"], x["title"] or ""))
    return {"days": days, "items": items}


@app.get("/v1/backup")
def export_backup():
    with connect() as con:
        rows = con.execute("SELECT * FROM records WHERE deleted = 0 ORDER BY id").fetchall()
        grouped: dict[str, list[dict[str, Any]]] = {k: [] for k in BACKUP_KEYS.values()}
        guid_to_id = {r["guid"]: r["id"] for r in rows}
        for row in rows:
            data = json.loads(row["data"] or "{}")
            item = {
                "id": row["id"],
                "guid": row["guid"],
                "updatedAt": row["updated_at"],
                **data,
            }
            # 把 guid 关联还原成备份用的整数 id，方便直接导入 App
            for guid_key, typ in FK_GUID_FIELDS.get(row["entity_type"], {}).items():
                if item.get(guid_key):
                    id_key = guid_key.replace("Guid", "Id")
                    item[id_key] = guid_to_id.get(item[guid_key])
            if row["entity_type"] == "ledgerEntry" and item.get("linkedGuid"):
                item["linkedId"] = guid_to_id.get(item["linkedGuid"])
            key = BACKUP_KEYS[row["entity_type"]]
            grouped[key].append(item)
    return {
        "version": 3,
        "app": "renewal_steward",
        "exportedAt": to_iso(utc_now()),
        **grouped,
    }


@app.put("/v1/backup")
@app.post("/v1/backup/import")
async def import_backup(request: Request, mode: str = "replace"):
    doc = await request.json()
    if not isinstance(doc, dict):
        raise HTTPException(400, "备份必须是 JSON 对象")
    if doc.get("app") not in (None, "renewal_steward"):
        raise HTTPException(400, f"这不是续费管家的备份文件（app={doc.get('app')}）")
    replace = mode != "merge"
    mapping = {
        "creditCards": "creditCard",
        "staticIps": "staticIp",
        "servers": "server",
        "deployedApps": "deployedApp",
        "domains": "domain",
        "claudeTeams": "claudeTeam",
        "subscriptions": "subscription",
        "ledgerEntries": "ledgerEntry",
    }
    count = 0
    with connect() as con:
        if replace:
            con.execute("DELETE FROM records")
        id_to_guid: dict[tuple[str, int], str] = {}
        # 先扫一遍，给每条记录确定 guid
        buckets: list[tuple[str, dict[str, Any]]] = []
        for key, typ in mapping.items():
            for item in doc.get(key) or []:
                if not isinstance(item, dict):
                    continue
                guid = str(item.get("guid") or uuid.uuid4())
                if item.get("id") is not None:
                    id_to_guid[(typ, int(item["id"]))] = guid
                buckets.append((typ, {**item, "guid": guid}))
        order = [
            "creditCard",
            "server",
            "staticIp",
            "domain",
            "deployedApp",
            "claudeTeam",
            "subscription",
            "ledgerEntry",
        ]
        buckets.sort(key=lambda x: order.index(x[0]) if x[0] in order else 99)
        for typ, item in buckets:
            guid = item["guid"]
            ts = parse_utc(item.get("updatedAt")) or utc_now()
            data = _normalize_payload(con, typ, item)
            # 备份里的整数外键转 guid
            fk_src = {
                "creditCardId": ("creditCardGuid", "creditCard"),
                "staticIpId": ("staticIpGuid", "staticIp"),
                "serverId": ("serverGuid", "server"),
                "domainId": ("domainGuid", "domain"),
            }
            for id_key, (guid_key, typ2) in fk_src.items():
                if item.get(id_key) is not None and not data.get(guid_key):
                    data[guid_key] = id_to_guid.get((typ2, int(item[id_key])))
            if typ == "ledgerEntry" and item.get("linkedId") is not None and not data.get("linkedGuid"):
                linked_type = item.get("linkedType")
                if linked_type:
                    data["linkedGuid"] = id_to_guid.get((str(linked_type), int(item["linkedId"])))
            _upsert(con, guid=guid, entity=typ, data=data, updated_at=ts, deleted=False)
            count += 1
    return {"ok": True, "imported": count, "mode": "replace" if replace else "merge"}


def _list_entity(entity: str, include_deleted: bool = False) -> list[dict[str, Any]]:
    sql = "SELECT * FROM records WHERE entity_type = ?"
    args: list[Any] = [entity]
    if not include_deleted:
        sql += " AND deleted = 0"
    sql += " ORDER BY id"
    with connect() as con:
        rows = con.execute(sql, args).fetchall()
        return [_public(r) for r in rows]


@app.get("/v1/{collection}")
def list_collection(collection: str):
    entity = ENTITY_TYPES.get(collection)
    if not entity:
        raise HTTPException(404, "未知资源")
    return {"items": _list_entity(entity)}


@app.get("/v1/{collection}/{rec_id}")
def get_one(collection: str, rec_id: int):
    entity = ENTITY_TYPES.get(collection)
    if not entity:
        raise HTTPException(404, "未知资源")
    with connect() as con:
        row = _get_live_by_id(con, entity, rec_id)
        if row is None:
            raise HTTPException(404, "记录不存在")
        return _public(row)


@app.post("/v1/{collection}", status_code=201)
async def create_one(collection: str, request: Request):
    entity = ENTITY_TYPES.get(collection)
    if not entity:
        raise HTTPException(404, "未知资源")
    payload = await request.json()
    if not isinstance(payload, dict):
        raise HTTPException(400, "请求体必须是 JSON 对象")
    guid = str(payload.get("guid") or uuid.uuid4())
    ts = parse_utc(payload.get("updatedAt")) or utc_now()
    with connect() as con:
        if _get_by_guid(con, guid) is not None:
            raise HTTPException(409, "guid 已存在，请改用 PUT 更新")
        data = _normalize_payload(con, entity, payload)
        if "createdAt" not in data:
            data["createdAt"] = to_iso(ts)
        row = _upsert(con, guid=guid, entity=entity, data=data, updated_at=ts, deleted=False)
        return _public(row)


@app.put("/v1/{collection}/{rec_id}")
async def update_one(collection: str, rec_id: int, request: Request):
    entity = ENTITY_TYPES.get(collection)
    if not entity:
        raise HTTPException(404, "未知资源")
    payload = await request.json()
    if not isinstance(payload, dict):
        raise HTTPException(400, "请求体必须是 JSON 对象")
    with connect() as con:
        row = _get_live_by_id(con, entity, rec_id)
        if row is None:
            raise HTTPException(404, "记录不存在")
        current = json.loads(row["data"] or "{}")
        incoming = _normalize_payload(con, entity, payload)
        current.update(incoming)
        ts = parse_utc(payload.get("updatedAt")) or utc_now()
        # 机器人主动写入：即使没带时间戳也用当前时间，确保能覆盖本机旧值
        row = _upsert(
            con,
            guid=row["guid"],
            entity=entity,
            data=current,
            updated_at=ts,
            deleted=False,
        )
        return _public(row)


@app.delete("/v1/{collection}/{rec_id}")
def delete_one(collection: str, rec_id: int):
    entity = ENTITY_TYPES.get(collection)
    if not entity:
        raise HTTPException(404, "未知资源")
    with connect() as con:
        row = _get_live_by_id(con, entity, rec_id)
        if row is None:
            raise HTTPException(404, "记录不存在")
        data = json.loads(row["data"] or "{}")
        _upsert(
            con,
            guid=row["guid"],
            entity=entity,
            data=data,
            updated_at=utc_now(),
            deleted=True,
        )
    return {"ok": True, "guid": row["guid"]}


def _expiry_of(data: dict[str, Any]) -> datetime | None:
    raw = data.get("expiryDate")
    if not raw:
        return None
    try:
        return datetime.strptime(str(raw)[:10], "%Y-%m-%d").replace(tzinfo=timezone.utc)
    except ValueError:
        return None


@app.get("/", response_class=PlainTextResponse)
def root():
    return "续费管家同步服务运行中。API 文档见 /docs ，健康检查见 /health。\n"
