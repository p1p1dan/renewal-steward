/**
 * 续费管家同步 API（Cloudflare Workers + D1）。
 * 与 Docker 版 sync-server/app.py 的路由和请求体保持一致。
 */
const ENTITY_TYPES = {
  "credit-cards": "creditCard",
  "static-ips": "staticIp",
  "servers": "server",
  "deployed-apps": "deployedApp",
  "domains": "domain",
  "claude-teams": "claudeTeam",
  "subscriptions": "subscription",
  "ledger-entries": "ledgerEntry",
};
const TYPE_TO_COLL = Object.fromEntries(
  Object.entries(ENTITY_TYPES).map(([k, v]) => [v, k]),
);
const BACKUP_KEYS = {
  creditCard: "creditCards",
  staticIp: "staticIps",
  server: "servers",
  deployedApp: "deployedApps",
  domain: "domains",
  claudeTeam: "claudeTeams",
  subscription: "subscriptions",
  ledgerEntry: "ledgerEntries",
};
const FK_GUID_FIELDS = {
  staticIp: { serverGuid: "server", domainGuid: "domain" },
  deployedApp: { serverGuid: "server" },
  domain: { creditCardGuid: "creditCard", staticIpGuid: "staticIp" },
  claudeTeam: {
    creditCardGuid: "creditCard",
    domainGuid: "domain",
    staticIpGuid: "staticIp",
  },
  subscription: { creditCardGuid: "creditCard" },
};
const SCHEMA_SQL = `
CREATE TABLE IF NOT EXISTS records (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  guid TEXT NOT NULL UNIQUE,
  entity_type TEXT NOT NULL,
  data TEXT NOT NULL,
  updated_at TEXT NOT NULL,
  deleted INTEGER NOT NULL DEFAULT 0
);
CREATE INDEX IF NOT EXISTS idx_records_type ON records(entity_type, deleted);
CREATE INDEX IF NOT EXISTS idx_records_updated ON records(updated_at);
`;

const CORS = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Methods": "GET, POST, PUT, PATCH, DELETE, OPTIONS",
  "Access-Control-Allow-Headers": "Authorization, Content-Type, X-API-Token",
  "Access-Control-Max-Age": "86400",
};

export default {
  async fetch(request, env) {
    if (request.method === "OPTIONS") {
      return new Response(null, { status: 204, headers: CORS });
    }
    try {
      return await handle(request, env);
    } catch (err) {
      const msg = err && err.message ? err.message : String(err);
      const status = err && err.status ? err.status : 500;
      return json({ error: msg }, status);
    }
  },
};

async function handle(request, env) {
  const url = new URL(request.url);
  const path = url.pathname.replace(/\/+$/, "") || "/";

  if (path === "/health" || path === "/") {
    // public
  } else if (path.startsWith("/v1")) {
    const expected = (env.API_TOKEN || "").trim();
    const got = extractToken(request);
    if (!expected || !tokensEqual(got, expected)) {
      return json({ error: "unauthorized" }, 401);
    }
  }

  await ensureSchema(env.DB);

  if (request.method === "GET" && path === "/") {
    return new Response(
      "续费管家同步服务运行中。健康检查见 /health。\n",
      { headers: { ...CORS, "Content-Type": "text/plain; charset=utf-8" } },
    );
  }
  if (request.method === "GET" && path === "/health") {
    return json({ ok: true, service: "renewal-steward-sync", version: "1.4.0" });
  }
  if (request.method === "GET" && path === "/v1/status") {
    const live = await env.DB.prepare(
      "SELECT COUNT(*) AS n FROM records WHERE deleted = 0",
    ).first();
    const tombs = await env.DB.prepare(
      "SELECT COUNT(*) AS n FROM records WHERE deleted = 1",
    ).first();
    return json({
      ok: true,
      serverTime: toIso(new Date()),
      liveRecords: live?.n ?? 0,
      tombstones: tombs?.n ?? 0,
    });
  }
  if (request.method === "POST" && path === "/v1/sync") {
    return syncAll(request, env);
  }
  if (request.method === "GET" && path === "/v1/upcoming") {
    return upcoming(url, env);
  }
  if (request.method === "GET" && path === "/v1/backup") {
    return exportBackup(env);
  }
  if (
    (request.method === "PUT" && path === "/v1/backup") ||
    (request.method === "POST" && path === "/v1/backup/import")
  ) {
    return importBackup(request, url, env);
  }

  const collMatch = path.match(/^\/v1\/([^/]+)$/);
  const itemMatch = path.match(/^\/v1\/([^/]+)\/(\d+)$/);
  if (collMatch) {
    const entity = ENTITY_TYPES[collMatch[1]];
    if (!entity) return json({ error: "未知资源" }, 404);
    if (request.method === "GET") {
      const rows = await env.DB.prepare(
        "SELECT * FROM records WHERE entity_type = ? AND deleted = 0 ORDER BY id",
      )
        .bind(entity)
        .all();
      return json({ items: (rows.results || []).map(publicRow) });
    }
    if (request.method === "POST") {
      return createOne(request, env, entity);
    }
    return json({ error: "method not allowed" }, 405);
  }
  if (itemMatch) {
    const entity = ENTITY_TYPES[itemMatch[1]];
    const recId = Number(itemMatch[2]);
    if (!entity) return json({ error: "未知资源" }, 404);
    if (request.method === "GET") {
      const row = await getLiveById(env.DB, entity, recId);
      if (!row) return json({ error: "记录不存在" }, 404);
      return json(publicRow(row));
    }
    if (request.method === "PUT" || request.method === "PATCH") {
      return updateOne(request, env, entity, recId);
    }
    if (request.method === "DELETE") {
      return deleteOne(env, entity, recId);
    }
    return json({ error: "method not allowed" }, 405);
  }
  return json({ error: "not found" }, 404);
}

function json(body, status = 200) {
  return new Response(JSON.stringify(body), {
    status,
    headers: { ...CORS, "Content-Type": "application/json; charset=utf-8" },
  });
}

function httpError(status, message) {
  const err = new Error(message);
  err.status = status;
  return err;
}

function extractToken(request) {
  const header = request.headers.get("authorization") || "";
  if (header.toLowerCase().startsWith("bearer ")) return header.slice(7).trim();
  return (request.headers.get("x-api-token") || "").trim();
}

function tokensEqual(a, b) {
  const enc = new TextEncoder();
  const ba = enc.encode(a);
  const bb = enc.encode(b);
  const len = Math.max(ba.length, bb.length, 1);
  let out = ba.length ^ bb.length;
  for (let i = 0; i < len; i++) {
    out |= (ba[i] || 0) ^ (bb[i] || 0);
  }
  return out === 0;
}

function toIso(dt) {
  return new Date(dt).toISOString().replace(/\\.000Z$/, "Z");
}

function parseUtc(value) {
  if (value == null || value === "") return null;
  if (value instanceof Date) {
    return Number.isNaN(value.getTime()) ? null : value;
  }
  if (typeof value !== "string") return null;
  const raw = value.trim();
  const dt = new Date(raw);
  return Number.isNaN(dt.getTime()) ? null : dt;
}

function incomingWins(incoming, existing) {
  if (!incoming) return false;
  if (!existing) return true;
  return incoming.getTime() > existing.getTime();
}

async function ensureSchema(db) {
  await db.prepare(`CREATE TABLE IF NOT EXISTS records (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    guid TEXT NOT NULL UNIQUE,
    entity_type TEXT NOT NULL,
    data TEXT NOT NULL,
    updated_at TEXT NOT NULL,
    deleted INTEGER NOT NULL DEFAULT 0
  )`).run();
  await db.prepare("CREATE INDEX IF NOT EXISTS idx_records_type ON records(entity_type, deleted)").run();
  await db.prepare("CREATE INDEX IF NOT EXISTS idx_records_updated ON records(updated_at)").run();
}

function inviteMap(raw) {
  let value = raw;
  if (typeof value === "string") {
    try {
      value = JSON.parse(value);
    } catch {
      return {};
    }
  }
  if (!value || typeof value !== "object" || Array.isArray(value)) return {};
  const out = {};
  for (const [key, item] of Object.entries(value)) {
    const email = String(key).trim().toLowerCase();
    if (!email.includes("@")) continue;
    let text = item == null ? "" : String(item).trim();
    if (text.length >= 10) text = text.slice(0, 10);
    if (text.length === 10 && text[4] === "-" && text[7] === "-") out[email] = text;
  }
  return out;
}

function inviteDate(raw) {
  if (raw == null) return null;
  let text = String(raw).trim();
  if (text.length >= 10) text = text.slice(0, 10);
  if (text.length === 10 && text[4] === "-" && text[7] === "-") return text;
  return null;
}

function keepInviteFields(data, entity) {
  if (entity === "claudeTeam") {
    if ("seatInvitedAt" in data) data.seatInvitedAt = inviteMap(data.seatInvitedAt);
    if ("notedMemberInvites" in data) data.notedMemberInvites = inviteMap(data.notedMemberInvites);
    if ("invitedAt" in data) data.invitedAt = inviteDate(data.invitedAt);
  } else if (entity === "domain" && "mailboxInvites" in data) {
    data.mailboxInvites = inviteMap(data.mailboxInvites);
  }
}

const PRESERVE_IF_ABSENT = {
  claudeTeam: ["seatInvitedAt", "notedMemberInvites", "invitedAt"],
  domain: ["mailboxInvites"],
};

function preserveMemberFields(entity, incoming, existingData) {
  for (const key of PRESERVE_IF_ABSENT[entity] || []) {
    if (!(key in incoming) && existingData && key in existingData) {
      incoming[key] = existingData[key];
    }
  }
  return incoming;
}

function parseData(row) {
  try {
    return JSON.parse(row.data || "{}") || {};
  } catch {
    return {};
  }
}

function recordOf(row) {
  return {
    guid: row.guid,
    entityType: row.entity_type,
    updatedAt: row.updated_at,
    deleted: Boolean(row.deleted),
    data: parseData(row),
    id: row.id,
  };
}

function publicRow(row) {
  return {
    id: row.id,
    guid: row.guid,
    updatedAt: row.updated_at,
    ...parseData(row),
  };
}

async function getByGuid(db, guid) {
  return db.prepare("SELECT * FROM records WHERE guid = ?").bind(guid).first();
}

async function getLiveById(db, entity, recId) {
  return db
    .prepare(
      "SELECT * FROM records WHERE id = ? AND entity_type = ? AND deleted = 0",
    )
    .bind(recId, entity)
    .first();
}

async function guidOf(db, entity, recId) {
  if (recId == null || recId === "") return null;
  const row = await getLiveById(db, entity, Number(recId));
  return row ? row.guid : null;
}

function normalizePayload(entity, payload) {
  const data = { ...payload };
  for (const k of ["id", "guid", "entityType", "deleted", "updatedAt", "data"]) {
    delete data[k];
  }
  return data;
}

async function resolveIdGuids(db, entity, data) {
  const idToGuid = {
    creditCardId: ["creditCardGuid", "creditCard"],
    staticIpId: ["staticIpGuid", "staticIp"],
    serverId: ["serverGuid", "server"],
    domainId: ["domainGuid", "domain"],
    linkedId: ["linkedGuid", null],
  };
  for (const [idKey, [guidKey, typ]] of Object.entries(idToGuid)) {
    if (data[idKey] != null && data[idKey] !== "" && !data[guidKey]) {
      let typUse = typ;
      if (typUse == null) typUse = String(data.linkedType || "");
      if (typUse) {
        const g = await guidOf(db, typUse, Number(data[idKey]));
        if (g) data[guidKey] = g;
      }
    }
  }
  if (entity === "claudeTeam") {
    let emails = data.seatEmails || [];
    if (typeof emails === "string") {
      try {
        emails = JSON.parse(emails);
      } catch {
        emails = [];
      }
    }
    if (!Array.isArray(emails)) emails = [];
    data.seatEmails = emails.map((e) => (e == null ? "" : String(e).trim()));
    let seatCount = Number(data.seatCount);
    if (!Number.isFinite(seatCount)) seatCount = 1;
    data.seatCount = Math.max(1, Math.min(99, Math.trunc(seatCount)));
    emails = data.seatEmails.slice(0, data.seatCount);
    while (emails.length && !String(emails[emails.length - 1]).trim()) emails.pop();
    data.seatEmails = emails;
    keepInviteFields(data, entity);
  }
  if (entity === "domain") keepInviteFields(data, entity);
  if (entity === "domain" && typeof data.mailboxEmails === "string") {
    try {
      data.mailboxEmails = JSON.parse(data.mailboxEmails);
    } catch {
      data.mailboxEmails = [];
    }
  }
  if (entity === "domain" && typeof data.nameservers === "string") {
    try {
      const parsed = JSON.parse(data.nameservers);
      if (Array.isArray(parsed)) data.nameservers = parsed;
    } catch {
      data.nameservers = data.nameservers
        .split(/[\\s,;]+/)
        .map((s) => s.trim())
        .filter(Boolean);
    }
  }
  return data;
}

async function upsert(db, { guid, entity, data, updatedAt, deleted }) {
  const existing = await getByGuid(db, guid);
  const iso = toIso(updatedAt);
  const payload = JSON.stringify(data);
  if (!existing) {
    await db
      .prepare(
        "INSERT INTO records(guid, entity_type, data, updated_at, deleted) VALUES (?,?,?,?,?)",
      )
      .bind(guid, entity, payload, iso, deleted ? 1 : 0)
      .run();
  } else {
    const existingTs = parseUtc(existing.updated_at);
    if (!incomingWins(updatedAt, existingTs)) return existing;
    await db
      .prepare(
        "UPDATE records SET entity_type=?, data=?, updated_at=?, deleted=? WHERE guid=?",
      )
      .bind(entity, payload, iso, deleted ? 1 : 0, guid)
      .run();
  }
  return getByGuid(db, guid);
}

async function syncAll(request, env) {
  const body = await request.json();
  const incoming = body.records || [];
  if (!Array.isArray(incoming)) throw httpError(400, "records 必须是数组");
  let accepted = 0;
  let rejected = 0;
  let created = 0;
  for (const item of incoming) {
    if (!item || typeof item !== "object") {
      rejected++;
      continue;
    }
    const guid = String(item.guid || "").trim();
    const entity = String(item.entityType || "").trim();
    if (!guid || !(entity in TYPE_TO_COLL)) {
      rejected++;
      continue;
    }
    const ts = parseUtc(item.updatedAt) || new Date();
    const deleted = Boolean(item.deleted);
    let data = item.data && typeof item.data === "object" ? item.data : {};
    data = await resolveIdGuids(env.DB, entity, normalizePayload(entity, data));
    const existing = await getByGuid(env.DB, guid);
    if (existing && !deleted) data = preserveMemberFields(entity, data, parseData(existing));
    if (!existing) {
      await upsert(env.DB, { guid, entity, data, updatedAt: ts, deleted });
      created++;
      accepted++;
    } else if (incomingWins(ts, parseUtc(existing.updated_at))) {
      await upsert(env.DB, { guid, entity, data, updatedAt: ts, deleted });
      accepted++;
    } else {
      rejected++;
    }
  }
  const rows = await env.DB.prepare("SELECT * FROM records").all();
  return json({
    serverTime: toIso(new Date()),
    accepted,
    rejected,
    created,
    records: (rows.results || []).map(recordOf),
  });
}

async function upcoming(url, env) {
  let days = Number(url.searchParams.get("days") || 30);
  if (!Number.isFinite(days)) days = 30;
  days = Math.max(0, Math.min(days, 3650));
  const today = new Date();
  const todayUtc = Date.UTC(today.getUTCFullYear(), today.getUTCMonth(), today.getUTCDate());
  const rows = await env.DB.prepare(
    "SELECT * FROM records WHERE deleted = 0 AND entity_type IN ('domain','staticIp','server','deployedApp','claudeTeam','subscription')",
  ).all();
  const items = [];
  for (const row of rows.results || []) {
    const data = parseData(row);
    const exp = expiryOf(data);
    if (!exp) continue;
    const expUtc = Date.UTC(exp.getUTCFullYear(), exp.getUTCMonth(), exp.getUTCDate());
    const delta = Math.round((expUtc - todayUtc) / 86400000);
    if (delta > days) continue;
    items.push({
      id: row.id,
      guid: row.guid,
      entityType: row.entity_type,
      title: data.name || data.account || data.address || row.guid,
      expiryDate: data.expiryDate,
      daysUntil: delta,
      fee: data.fee,
      currency: data.currency,
    });
  }
  items.sort((a, b) => a.daysUntil - b.daysUntil || String(a.title || "").localeCompare(String(b.title || "")));
  return json({ days, items });
}

function expiryOf(data) {
  const raw = data.expiryDate;
  if (!raw) return null;
  const s = String(raw).slice(0, 10);
  const m = /^(\\d{4})-(\\d{2})-(\\d{2})$/.exec(s);
  if (!m) return null;
  return new Date(Date.UTC(Number(m[1]), Number(m[2]) - 1, Number(m[3])));
}

async function exportBackup(env) {
  const rows = await env.DB.prepare(
    "SELECT * FROM records WHERE deleted = 0 ORDER BY id",
  ).all();
  const list = rows.results || [];
  const grouped = Object.fromEntries(Object.values(BACKUP_KEYS).map((k) => [k, []]));
  const guidToId = Object.fromEntries(list.map((r) => [r.guid, r.id]));
  for (const row of list) {
    const data = parseData(row);
    const item = { id: row.id, guid: row.guid, updatedAt: row.updated_at, ...data };
    const fks = FK_GUID_FIELDS[row.entity_type] || {};
    for (const [guidKey] of Object.entries(fks)) {
      if (item[guidKey]) {
        const idKey = guidKey.replace("Guid", "Id");
        item[idKey] = guidToId[item[guidKey]] ?? null;
      }
    }
    if (row.entity_type === "ledgerEntry" && item.linkedGuid) {
      item.linkedId = guidToId[item.linkedGuid] ?? null;
    }
    grouped[BACKUP_KEYS[row.entity_type]].push(item);
  }
  return json({
    version: 3,
    app: "renewal_steward",
    exportedAt: toIso(new Date()),
    ...grouped,
  });
}

async function importBackup(request, url, env) {
  const doc = await request.json();
  if (!doc || typeof doc !== "object") throw httpError(400, "备份必须是 JSON 对象");
  if (doc.app != null && doc.app !== "renewal_steward") {
    throw httpError(400, `这不是续费管家的备份文件（app=${doc.app}）`);
  }
  const replace = (url.searchParams.get("mode") || "replace") !== "merge";
  const mapping = {
    creditCards: "creditCard",
    staticIps: "staticIp",
    servers: "server",
    deployedApps: "deployedApp",
    domains: "domain",
    claudeTeams: "claudeTeam",
    subscriptions: "subscription",
    ledgerEntries: "ledgerEntry",
  };
  if (replace) {
    await env.DB.prepare("DELETE FROM records").run();
  }
  const idToGuid = new Map();
  const buckets = [];
  for (const [key, typ] of Object.entries(mapping)) {
    for (const item of doc[key] || []) {
      if (!item || typeof item !== "object") continue;
      const guid = String(item.guid || crypto.randomUUID());
      if (item.id != null) idToGuid.set(`${typ}:${Number(item.id)}`, guid);
      buckets.push([typ, { ...item, guid }]);
    }
  }
  const order = [
    "creditCard",
    "server",
    "staticIp",
    "domain",
    "deployedApp",
    "claudeTeam",
    "subscription",
    "ledgerEntry",
  ];
  buckets.sort((a, b) => (order.indexOf(a[0]) === -1 ? 99 : order.indexOf(a[0])) - (order.indexOf(b[0]) === -1 ? 99 : order.indexOf(b[0])));
  let count = 0;
  const fkSrc = {
    creditCardId: ["creditCardGuid", "creditCard"],
    staticIpId: ["staticIpGuid", "staticIp"],
    serverId: ["serverGuid", "server"],
    domainId: ["domainGuid", "domain"],
  };
  for (const [typ, item] of buckets) {
    const guid = item.guid;
    const ts = parseUtc(item.updatedAt) || new Date();
    const data = await resolveIdGuids(env.DB, typ, normalizePayload(typ, item));
    for (const [idKey, [guidKey, typ2]] of Object.entries(fkSrc)) {
      if (item[idKey] != null && !data[guidKey]) {
        data[guidKey] = idToGuid.get(`${typ2}:${Number(item[idKey])}`) || null;
      }
    }
    if (typ === "ledgerEntry" && item.linkedId != null && !data.linkedGuid && item.linkedType) {
      data.linkedGuid = idToGuid.get(`${item.linkedType}:${Number(item.linkedId)}`) || null;
    }
    await upsert(env.DB, { guid, entity: typ, data, updatedAt: ts, deleted: false });
    count++;
  }
  return json({ ok: true, imported: count, mode: replace ? "replace" : "merge" });
}

async function createOne(request, env, entity) {
  const payload = await request.json();
  if (!payload || typeof payload !== "object") throw httpError(400, "请求体必须是 JSON 对象");
  const guid = String(payload.guid || crypto.randomUUID());
  const ts = parseUtc(payload.updatedAt) || new Date();
  if (await getByGuid(env.DB, guid)) throw httpError(409, "guid 已存在，请改用 PUT 更新");
  const data = await resolveIdGuids(env.DB, entity, normalizePayload(entity, payload));
  if (!data.createdAt) data.createdAt = toIso(ts);
  const row = await upsert(env.DB, { guid, entity, data, updatedAt: ts, deleted: false });
  return json(publicRow(row), 201);
}

async function updateOne(request, env, entity, recId) {
  const payload = await request.json();
  if (!payload || typeof payload !== "object") throw httpError(400, "请求体必须是 JSON 对象");
  const existing = await getLiveById(env.DB, entity, recId);
  if (!existing) throw httpError(404, "记录不存在");
  const current = parseData(existing);
  const incoming = await resolveIdGuids(env.DB, entity, normalizePayload(entity, payload));
  Object.assign(current, incoming);
  const ts = parseUtc(payload.updatedAt) || new Date();
  const row = await upsert(env.DB, {
    guid: existing.guid,
    entity,
    data: current,
    updatedAt: ts,
    deleted: false,
  });
  return json(publicRow(row));
}

async function deleteOne(env, entity, recId) {
  const existing = await getLiveById(env.DB, entity, recId);
  if (!existing) throw httpError(404, "记录不存在");
  const data = parseData(existing);
  await upsert(env.DB, {
    guid: existing.guid,
    entity,
    data,
    updatedAt: new Date(),
    deleted: true,
  });
  return json({ ok: true, guid: existing.guid });
}
