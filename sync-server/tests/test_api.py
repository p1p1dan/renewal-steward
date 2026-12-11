import os
import sys
import tempfile
from pathlib import Path

# 必须在 import app 之前设置
TMP = tempfile.mkdtemp(prefix="renewal-sync-test-")
os.environ["DATA_DIR"] = TMP
os.environ["API_TOKEN"] = "test-token-1234567890"

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))

from fastapi.testclient import TestClient  # noqa: E402
import app as sync_app  # noqa: E402

client = TestClient(sync_app.app)
AUTH = {"Authorization": "Bearer test-token-1234567890"}


def test_health_no_auth():
    res = client.get("/health")
    assert res.status_code == 200
    assert res.json()["ok"] is True


def test_v1_requires_token():
    assert client.get("/v1/status").status_code == 401
    assert client.get("/v1/status", headers={"X-API-Token": "wrong"}).status_code == 401


def test_status_ok():
    res = client.get("/v1/status", headers=AUTH)
    assert res.status_code == 200
    body = res.json()
    assert body["ok"] is True
    assert "serverTime" in body


def test_team_crud_seat_emails_and_upcoming():
    created = client.post(
        "/v1/claude-teams",
        headers=AUTH,
        json={
            "account": "team@example.com",
            "seatCount": 5,
            "seatEmails": ["a@example.com", "b@example.com"],
            "expiryDate": "2099-01-15",
            "fee": 150,
            "currency": "USD",
        },
    )
    assert created.status_code == 201, created.text
    team = created.json()
    assert team["seatCount"] == 5
    assert team["seatEmails"] == ["a@example.com", "b@example.com"]
    rec_id = team["id"]

    got = client.get(f"/v1/claude-teams/{rec_id}", headers=AUTH)
    assert got.status_code == 200
    assert got.json()["account"] == "team@example.com"

    listed = client.get("/v1/claude-teams", headers=AUTH).json()["items"]
    assert any(i["id"] == rec_id for i in listed)

    patched = client.put(
        f"/v1/claude-teams/{rec_id}",
        headers=AUTH,
        json={"seatEmails": ["a@example.com", "", "c@example.com"], "seatCount": 5},
    )
    assert patched.status_code == 200
    assert patched.json()["seatEmails"] == ["a@example.com", "", "c@example.com"]

    soon = client.get("/v1/upcoming?days=30", headers=AUTH).json()["items"]
    # 2099 不应出现在 30 天窗口
    assert all(i["guid"] != team["guid"] for i in soon)

    client.put(
        f"/v1/claude-teams/{rec_id}",
        headers=AUTH,
        json={"expiryDate": "2020-01-01"},
    )
    soon = client.get("/v1/upcoming?days=30", headers=AUTH).json()["items"]
    assert any(i["guid"] == team["guid"] for i in soon)

    deleted = client.delete(f"/v1/claude-teams/{rec_id}", headers=AUTH)
    assert deleted.status_code == 200
    assert client.get(f"/v1/claude-teams/{rec_id}", headers=AUTH).status_code == 404


def test_lww_sync_newer_wins_and_tie_keeps_server():
    guid = "11111111-1111-4111-8111-111111111111"
    first = client.post(
        "/v1/sync",
        headers=AUTH,
        json={
            "records": [
                {
                    "guid": guid,
                    "entityType": "domain",
                    "updatedAt": "2026-01-01T00:00:00Z",
                    "deleted": False,
                    "data": {"name": "old.example", "expiryDate": "2026-06-01"},
                }
            ]
        },
    )
    assert first.status_code == 200
    # 更旧的客户端写入应被拒绝
    older = client.post(
        "/v1/sync",
        headers=AUTH,
        json={
            "records": [
                {
                    "guid": guid,
                    "entityType": "domain",
                    "updatedAt": "2025-01-01T00:00:00Z",
                    "deleted": False,
                    "data": {"name": "should-not-win.example"},
                }
            ]
        },
    )
    assert older.status_code == 200
    assert older.json()["rejected"] >= 1
    names = [r["data"]["name"] for r in older.json()["records"] if r["guid"] == guid]
    assert names == ["old.example"]

    # 平局：相同时间戳，服务器保留
    tie = client.post(
        "/v1/sync",
        headers=AUTH,
        json={
            "records": [
                {
                    "guid": guid,
                    "entityType": "domain",
                    "updatedAt": "2026-01-01T00:00:00Z",
                    "deleted": False,
                    "data": {"name": "tie.example"},
                }
            ]
        },
    )
    assert tie.json()["rejected"] >= 1
    names = [r["data"]["name"] for r in tie.json()["records"] if r["guid"] == guid]
    assert names == ["old.example"]

    newer = client.post(
        "/v1/sync",
        headers=AUTH,
        json={
            "records": [
                {
                    "guid": guid,
                    "entityType": "domain",
                    "updatedAt": "2026-06-01T00:00:00Z",
                    "deleted": False,
                    "data": {"name": "new.example", "expiryDate": "2027-01-01"},
                }
            ]
        },
    )
    assert newer.json()["accepted"] >= 1
    names = [r["data"]["name"] for r in newer.json()["records"] if r["guid"] == guid]
    assert names == ["new.example"]


def test_member_invite_fields_survive_partial_put_and_sync_without_them():
    created = client.post(
        "/v1/claude-teams",
        headers=AUTH,
        json={
            "account": "admin@example.com",
            "seatCount": 2,
            "seatEmails": ["aya@example.com"],
            "seatInvitedAt": {"Aya@example.com": "2026-01-09T00:00:00Z"},
            "invitedAt": "2026-01-09",
            "notedMemberInvites": {"stray@example.com": "2026-02-02"},
        },
    )
    assert created.status_code == 201, created.text
    body = created.json()
    assert body["seatInvitedAt"] == {"aya@example.com": "2026-01-09"}
    assert body["invitedAt"] == "2026-01-09"
    assert body["notedMemberInvites"] == {"stray@example.com": "2026-02-02"}

    patched = client.put(
        f"/v1/claude-teams/{body['id']}",
        headers=AUTH,
        json={
            "notes": "只改备注",
            "seatCount": 2,
            "seatEmails": ["aya@example.com"],
        },
    )
    assert patched.status_code == 200, patched.text
    assert patched.json()["seatInvitedAt"]["aya@example.com"] == "2026-01-09"
    assert patched.json()["notes"] == "只改备注"

    synced = client.post(
        "/v1/sync",
        headers=AUTH,
        json={
            "records": [
                {
                    "guid": body["guid"],
                    "entityType": "claudeTeam",
                    "updatedAt": "2099-01-01T00:00:00Z",
                    "deleted": False,
                    "data": {
                        "account": "admin@example.com",
                        "seatEmails": ["aya@example.com"],
                        "notes": "旧客户端没有邀请字段",
                    },
                }
            ]
        },
    )
    assert synced.status_code == 200, synced.text
    row = next(r for r in synced.json()["records"] if r["guid"] == body["guid"])
    assert row["data"]["seatInvitedAt"]["aya@example.com"] == "2026-01-09"
    assert row["data"]["notedMemberInvites"]["stray@example.com"] == "2026-02-02"
    assert row["data"]["notes"] == "旧客户端没有邀请字段"


def test_backup_roundtrip_with_relations():
    card = client.post(
        "/v1/credit-cards",
        headers=AUTH,
        json={"nickname": "测试卡", "lastFour": "4242", "brand": "visa"},
    ).json()
    domain = client.post(
        "/v1/domains",
        headers=AUTH,
        json={
            "name": "rel.example",
            "creditCardId": card["id"],
            "expiryDate": "2027-01-01",
        },
    ).json()
    assert domain["creditCardGuid"] == card["guid"]

    exported = client.get("/v1/backup", headers=AUTH).json()
    assert exported["app"] == "renewal_steward"
    assert any(c["guid"] == card["guid"] for c in exported["creditCards"])
    rel = next(d for d in exported["domains"] if d["guid"] == domain["guid"])
    assert rel["creditCardId"] == card["id"]

    imported = client.post(
        "/v1/backup/import?mode=replace",
        headers=AUTH,
        json=exported,
    )
    assert imported.status_code == 200
    assert imported.json()["imported"] >= 2
    items = client.get("/v1/domains", headers=AUTH).json()["items"]
    again = next(d for d in items if d["name"] == "rel.example")
    assert again["creditCardGuid"] == card["guid"]
