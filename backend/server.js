// Khadamni backend: full API for job seekers and employers.
// Needs Node.js 22+ and `npm install` (firebase-admin, used only for push notifications). Run with:  node server.js
// Data is stored in ./data/db.json, uploaded files in ./uploads/.

const http = require("http");
const fs = require("fs");
const path = require("path");
const crypto = require("crypto");
const seed = require("./seed");
const push = require("./push");
const { hashPassword, verifyPassword, newToken, hashToken } = require("./auth");

const PORT = Number(process.env.PORT) || 3000;
const DATA_DIR = process.env.DATA_DIR || path.join(__dirname, "data");
const DB_FILE = path.join(DATA_DIR, "db.json");
const UPLOAD_DIR = process.env.UPLOAD_DIR || path.join(__dirname, "uploads");
const MAX_UPLOAD_BYTES = 5 * 1024 * 1024; // 5 MB
const SESSION_DAYS = 30;

const ROLES = ["job_seeker", "employer"];
const JOB_TYPES = ["Full-time", "Part-time", "Freelance", "Internship"];
const WORK_MODES = ["On-site", "Hybrid", "Remote"];
const ORG_TYPES = [
  "Company",
  "Startup",
  "Small business",
  "Non-profit",
  "Individual",
];
const APPLICATION_STATUSES = ["Pending", "Reviewed", "Accepted", "Rejected"];
const POST_STATUSES = ["Active", "Closed"];

const CV_EXT = [".pdf", ".doc", ".docx"];
const IMAGE_EXT = [".png", ".jpg", ".jpeg", ".webp"];
const MIME = {
  ".pdf": "application/pdf",
  ".doc": "application/msword",
  ".docx":
    "application/vnd.openxmlformats-officedocument.wordprocessingml.document",
  ".png": "image/png",
  ".jpg": "image/jpeg",
  ".jpeg": "image/jpeg",
  ".webp": "image/webp",
};

// ---------- storage ----------
fs.mkdirSync(DATA_DIR, { recursive: true });
fs.mkdirSync(UPLOAD_DIR, { recursive: true });
let db;
try {
  db = JSON.parse(fs.readFileSync(DB_FILE, "utf8"));
} catch {
  db = seed(UPLOAD_DIR);
  saveDb();
}
if (!Array.isArray(db.deviceTokens)) db.deviceTokens = [];
function saveDb() {
  const tmp = DB_FILE + ".tmp";
  fs.writeFileSync(tmp, JSON.stringify(db, null, 2));
  fs.renameSync(tmp, DB_FILE);
}
const newId = (prefix) => prefix + crypto.randomBytes(6).toString("hex");

// Sends a push to all of the user's phones. Called without `await`: it never throws and
// the API response does not wait for it. Returns a tracked promise (tests wait for it).
function notifyUser(userId, { title, body, data }) {
  return push.track(
    (async () => {
      try {
        const send = push.getSender();
        const tokens = db.deviceTokens
          .filter((t) => t.userId === userId)
          .map((t) => t.token);
        if (!send || !tokens.length) return;
        const { invalidTokens } = await send({
          tokens,
          notification: { title, body },
          data,
        });
        if (invalidTokens && invalidTokens.length) {
          db.deviceTokens = db.deviceTokens.filter(
            (t) => !invalidTokens.includes(t.token),
          );
          saveDb();
        }
      } catch (err) {
        console.error("Push failed:", err.message);
      }
    })(),
  );
}

// ---------- helpers ----------
class HttpError extends Error {
  constructor(status, message) {
    super(message);
    this.status = status;
  }
}

const CORS = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Methods": "GET,POST,PUT,PATCH,DELETE,OPTIONS",
  "Access-Control-Allow-Headers": "Content-Type, Authorization",
};

function send(res, status, body) {
  res.writeHead(status, {
    "Content-Type": "application/json; charset=utf-8",
    ...CORS,
  });
  res.end(body === undefined ? "" : JSON.stringify(body));
}

function readBody(req, limit = MAX_UPLOAD_BYTES + 64 * 1024) {
  return new Promise((resolve, reject) => {
    const chunks = [];
    let size = 0;
    req.on("data", (c) => {
      size += c.length;
      if (size > limit) {
        reject(new HttpError(413, "File is too large (max 5 MB)."));
        req.destroy();
        return;
      }
      chunks.push(c);
    });
    req.on("end", () => resolve(Buffer.concat(chunks)));
    req.on("error", reject);
  });
}

async function readJson(req) {
  const buf = await readBody(req, 1024 * 1024);
  if (!buf.length) return {};
  try {
    const v = JSON.parse(buf.toString("utf8"));
    return v && typeof v === "object" ? v : {};
  } catch {
    throw new HttpError(400, "Invalid JSON body.");
  }
}

// Minimal multipart/form-data parser: returns { fields, files }.
async function readMultipart(req) {
  const ct = req.headers["content-type"] || "";
  const m = ct.match(/boundary=(?:"([^"]+)"|([^;]+))/i);
  if (!ct.startsWith("multipart/form-data") || !m) {
    throw new HttpError(400, "Expected multipart/form-data.");
  }
  const boundary = Buffer.from("--" + (m[1] || m[2]));
  const body = await readBody(req);
  const fields = {};
  const files = {};
  let pos = body.indexOf(boundary);
  while (pos !== -1) {
    const start = pos + boundary.length;
    if (body.slice(start, start + 2).toString() === "--") break; // closing boundary
    const headerEnd = body.indexOf("\r\n\r\n", start);
    if (headerEnd === -1) break;
    const headers = body.slice(start + 2, headerEnd).toString("utf8");
    const next = body.indexOf(boundary, headerEnd);
    if (next === -1) break;
    const content = body.slice(headerEnd + 4, next - 2); // strip trailing \r\n
    const name = (headers.match(/name="([^"]*)"/i) || [])[1];
    const filename = (headers.match(/filename="([^"]*)"/i) || [])[1];
    if (name) {
      if (filename !== undefined)
        files[name] = { filename: path.basename(filename), data: content };
      else fields[name] = content.toString("utf8");
    }
    pos = next;
  }
  return { fields, files };
}

function storeFile(file, allowedExt, label) {
  const ext = path.extname(file.filename).toLowerCase();
  if (!allowedExt.includes(ext)) {
    throw new HttpError(
      400,
      `${label} must be one of: ${allowedExt.join(", ")}`,
    );
  }
  if (!file.data.length) throw new HttpError(400, `${label} is empty.`);
  if (file.data.length > MAX_UPLOAD_BYTES)
    throw new HttpError(413, "File is too large (max 5 MB).");
  const stored = newId("f_") + ext;
  fs.writeFileSync(path.join(UPLOAD_DIR, stored), file.data);
  return { url: "/uploads/" + stored, originalName: file.filename };
}

function removeUpload(url) {
  if (!url || !url.startsWith("/uploads/")) return;
  fs.rm(path.join(UPLOAD_DIR, path.basename(url)), { force: true }, () => {});
}

const EMAIL_RE = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
const clean = (v, max = 2000) =>
  typeof v === "string" ? v.trim().slice(0, max) : "";
const pick = (v, allowed, label) => {
  if (!allowed.includes(v))
    throw new HttpError(400, `${label} must be one of: ${allowed.join(", ")}`);
  return v;
};
const emailTaken = (email, exceptId) =>
  db.users.some(
    (u) => u.id !== exceptId && u.email.toLowerCase() === email.toLowerCase(),
  );

const publicUser = ({ passwordHash, ...u }) => u;

function findOpportunity(id) {
  const o = db.opportunities.find((x) => x.id === id);
  if (!o) throw new HttpError(404, "Opportunity not found.");
  return o;
}
const withCount = (o) => ({
  ...o,
  applicantsCount: db.applications.filter((a) => a.opportunityId === o.id)
    .length,
});
const byNewest = (a, b) => b.createdAt.localeCompare(a.createdAt);

// ---------- auth ----------
function currentUser(req) {
  const m = (req.headers.authorization || "").match(/^Bearer\s+(\S+)$/i);
  if (!m) return null;
  const tokenHash = hashToken(m[1]);
  const session = db.sessions.find((s) => s.tokenHash === tokenHash);
  if (!session || new Date(session.expiresAt) < new Date()) return null;
  return db.users.find((u) => u.id === session.userId) || null;
}

function requireUser(req, role) {
  const user = currentUser(req);
  if (!user) throw new HttpError(401, "Please log in again.");
  if (role && user.role !== role) {
    throw new HttpError(
      403,
      role === "employer"
        ? "Only employers can do this."
        : "Only job seekers can do this.",
    );
  }
  return user;
}

function createSession(user) {
  const token = newToken();
  const now = Date.now();
  // Drop this user's expired sessions while we're here.
  db.sessions = db.sessions.filter(
    (s) => new Date(s.expiresAt) > new Date(now),
  );
  db.sessions.push({
    tokenHash: hashToken(token),
    userId: user.id,
    createdAt: new Date(now).toISOString(),
    expiresAt: new Date(now + SESSION_DAYS * 86400000).toISOString(),
  });
  saveDb();
  return { token, user: publicUser(user) };
}

function requireOwnPost(user, opportunityId) {
  const o = findOpportunity(opportunityId);
  if (o.employerId !== user.id)
    throw new HttpError(403, "This post belongs to another employer.");
  return o;
}

// Validates the "Add New Opportunity" form.
function opportunityFields(body, partial = false) {
  const out = {};
  const text = (key, label, max, required = true) => {
    if (partial && !(key in body)) return;
    const v = clean(body[key], max);
    if (required && !v) throw new HttpError(400, `${label} is required.`);
    out[key] = v;
  };
  text("title", "Title", 120);
  text("company", "Company name", 120);
  text("location", "Location", 120);
  text("description", "Description", 5000);
  text("aboutCompany", "About the company", 2000, false);
  if (!partial || "organizationType" in body) {
    out.organizationType = pick(
      body.organizationType,
      ORG_TYPES,
      "Organization type",
    );
  }
  if (!partial || "type" in body)
    out.type = pick(body.type, JOB_TYPES, "Type of work");
  if (!partial || "workMode" in body)
    out.workMode = pick(body.workMode, WORK_MODES, "Work mode");
  if (!partial || "skills" in body) {
    const raw = Array.isArray(body.skills)
      ? body.skills.join(",")
      : clean(body.skills, 1000);
    const skills = raw
      .split(/[,\n]+/)
      .map((s) => s.trim())
      .filter(Boolean)
      .slice(0, 30);
    if (!skills.length)
      throw new HttpError(400, "Add at least one required skill.");
    out.skills = skills;
  }
  if (!partial || "contactEmail" in body) {
    const email = clean(body.contactEmail, 200);
    if (!EMAIL_RE.test(email))
      throw new HttpError(400, "A valid contact email is required.");
    out.contactEmail = email;
  }
  if (partial && "status" in body)
    out.status = pick(body.status, POST_STATUSES, "Status");
  return out;
}

// Rank active opportunities by how many of the user's skills they mention.
function recommend(user) {
  const words = (user.skills || "")
    .toLowerCase()
    .split(/[,;]+/)
    .flatMap((s) => s.trim().split(/\s+/))
    .filter((w) => w.length > 2);
  const score = (o) => {
    const hay = [o.title, o.description, ...(o.skills || [])]
      .join(" ")
      .toLowerCase();
    return words.reduce((n, w) => n + (hay.includes(w) ? 1 : 0), 0);
  };
  return db.opportunities
    .filter((o) => o.status === "Active")
    .map((o) => ({ o, s: score(o) }))
    .sort((a, b) => b.s - a.s || byNewest(a.o, b.o))
    .map(({ o }) => withCount(o));
}

// ---------- routes ----------
const routes = [];
const route = (method, pattern, handler) => {
  const keys = [];
  const re = new RegExp(
    "^" +
      pattern.replace(/:(\w+)/g, (_, k) => (keys.push(k), "([^/]+)")) +
      "/?$",
  );
  routes.push({ method, re, keys, handler });
};

route("GET", "/api/health", () => ({ ok: true }));

route("GET", "/api/options", () => ({
  locations: [
    ...new Set(
      db.opportunities
        .filter((o) => o.status === "Active")
        .map((o) => o.location),
    ),
  ].sort(),
  types: JOB_TYPES,
  workModes: WORK_MODES,
  organizationTypes: ORG_TYPES,
  applicationStatuses: APPLICATION_STATUSES,
}));

// --- auth ---
route("POST", "/api/auth/register", async ({ req }) => {
  const b = await readJson(req);
  const role = pick(b.role, ROLES, "Role");
  const fullName = clean(b.fullName, 120);
  const email = clean(b.email, 200).toLowerCase();
  const phone = clean(b.phone, 40);
  const password = typeof b.password === "string" ? b.password : "";
  if (!fullName) throw new HttpError(400, "Full name is required.");
  if (!EMAIL_RE.test(email))
    throw new HttpError(400, "A valid email address is required.");
  if (password.length < 8)
    throw new HttpError(400, "Password must be at least 8 characters.");
  if (emailTaken(email))
    throw new HttpError(409, "An account with this email already exists.");
  const user = {
    id: newId("u_"),
    role,
    fullName,
    email,
    phone,
    skills: "",
    companyName: role === "employer" ? clean(b.companyName, 120) : "",
    avatarUrl: null,
    passwordHash: hashPassword(password),
    createdAt: new Date().toISOString(),
  };
  db.users.push(user);
  return [201, createSession(user)];
});

route("POST", "/api/auth/login", async ({ req }) => {
  const b = await readJson(req);
  const email = clean(b.email, 200).toLowerCase();
  const password = typeof b.password === "string" ? b.password : "";
  const user = db.users.find((u) => u.email.toLowerCase() === email);
  if (!user || !verifyPassword(password, user.passwordHash)) {
    throw new HttpError(401, "Incorrect email or password.");
  }
  return createSession(user);
});

route("POST", "/api/auth/logout", ({ req }) => {
  const m = (req.headers.authorization || "").match(/^Bearer\s+(\S+)$/i);
  if (m) {
    const h = hashToken(m[1]);
    db.sessions = db.sessions.filter((s) => s.tokenHash !== h);
    db.deviceTokens = db.deviceTokens.filter((t) => t.sessionHash !== h);
    saveDb();
  }
  return [204, undefined];
});

// --- current user / profile ---
route("GET", "/api/me", ({ req }) => publicUser(requireUser(req)));

route("PUT", "/api/me", async ({ req }) => {
  const user = requireUser(req);
  const b = await readJson(req);
  if ("fullName" in b) {
    const v = clean(b.fullName, 120);
    if (!v) throw new HttpError(400, "Full name is required.");
    user.fullName = v;
  }
  if ("email" in b) {
    const v = clean(b.email, 200).toLowerCase();
    if (!EMAIL_RE.test(v))
      throw new HttpError(400, "A valid email address is required.");
    if (emailTaken(v, user.id))
      throw new HttpError(409, "That email is already in use.");
    user.email = v;
  }
  if ("phone" in b) user.phone = clean(b.phone, 40);
  if ("skills" in b) user.skills = clean(b.skills, 1000);
  if ("companyName" in b && user.role === "employer")
    user.companyName = clean(b.companyName, 120);
  saveDb();
  return publicUser(user);
});

route("POST", "/api/me/avatar", async ({ req }) => {
  const user = requireUser(req);
  const { files } = await readMultipart(req);
  if (!files.avatar) throw new HttpError(400, "No image uploaded.");
  const stored = storeFile(files.avatar, IMAGE_EXT, "Photo");
  removeUpload(user.avatarUrl);
  user.avatarUrl = stored.url;
  saveDb();
  return publicUser(user);
});

// A phone belongs to the last user who registered its token.
route("POST", "/api/me/device-tokens", async ({ req }) => {
  const user = requireUser(req);
  const b = await readJson(req);
  const token = typeof b.token === "string" ? b.token.trim() : "";
  if (!token || token.length > 4096)
    throw new HttpError(400, "A device token is required.");
  const sessionHash = hashToken(
    req.headers.authorization.match(/^Bearer\s+(\S+)$/i)[1],
  );
  const row = db.deviceTokens.find((t) => t.token === token);
  if (row) {
    row.userId = user.id;
    row.sessionHash = sessionHash;
  } else {
    db.deviceTokens.push({
      token,
      userId: user.id,
      sessionHash,
      createdAt: new Date().toISOString(),
    });
  }
  saveDb();
  return [204, undefined];
});

route("DELETE", "/api/me", ({ req }) => {
  const user = requireUser(req);
  const postIds = new Set(
    db.opportunities.filter((o) => o.employerId === user.id).map((o) => o.id),
  );
  const removed = db.applications.filter(
    (a) => a.userId === user.id || postIds.has(a.opportunityId),
  );
  removed.forEach((a) => removeUpload(a.cvUrl));
  removeUpload(user.avatarUrl);
  db.applications = db.applications.filter((a) => !removed.includes(a));
  db.opportunities = db.opportunities.filter((o) => !postIds.has(o.id));
  db.sessions = db.sessions.filter((s) => s.userId !== user.id);
  db.deviceTokens = db.deviceTokens.filter((t) => t.userId !== user.id);
  db.users = db.users.filter((u) => u.id !== user.id);
  saveDb();
  return [204, undefined];
});

// --- opportunities (job seeker side) ---
route("GET", "/api/opportunities", ({ query }) => {
  const q = (query.get("q") || "").trim().toLowerCase();
  const location = query.get("location") || "";
  const type = query.get("type") || "";
  return db.opportunities
    .filter((o) => {
      if (o.status !== "Active") return false;
      if (location && o.location !== location) return false;
      if (type && o.type !== type) return false;
      if (!q) return true;
      return [
        o.title,
        o.company,
        o.description,
        o.location,
        ...(o.skills || []),
      ]
        .join(" ")
        .toLowerCase()
        .includes(q);
    })
    .sort(byNewest)
    .map(withCount);
});

route("GET", "/api/opportunities/recommended", ({ req }) =>
  recommend(requireUser(req)),
);

route("GET", "/api/opportunities/:id", ({ params }) =>
  withCount(findOpportunity(params.id)),
);

// --- opportunities (employer side) ---
route("GET", "/api/employer/opportunities", ({ req }) => {
  const user = requireUser(req, "employer");
  return db.opportunities
    .filter((o) => o.employerId === user.id)
    .sort(byNewest)
    .map(withCount);
});

route("POST", "/api/opportunities", async ({ req }) => {
  const user = requireUser(req, "employer");
  const fields = opportunityFields(await readJson(req));
  const o = {
    id: newId("o_"),
    ...fields,
    employerId: user.id,
    status: "Active",
    createdAt: new Date().toISOString(),
  };
  db.opportunities.push(o);
  saveDb();
  return [201, withCount(o)];
});

route("PUT", "/api/opportunities/:id", async ({ req, params }) => {
  const user = requireUser(req, "employer");
  const o = requireOwnPost(user, params.id);
  Object.assign(o, opportunityFields(await readJson(req), true));
  saveDb();
  return withCount(o);
});

route("DELETE", "/api/opportunities/:id", ({ req, params }) => {
  const user = requireUser(req, "employer");
  const o = requireOwnPost(user, params.id);
  db.applications
    .filter((a) => a.opportunityId === o.id)
    .forEach((a) => removeUpload(a.cvUrl));
  db.applications = db.applications.filter((a) => a.opportunityId !== o.id);
  db.opportunities = db.opportunities.filter((x) => x.id !== o.id);
  saveDb();
  return [204, undefined];
});

route("GET", "/api/opportunities/:id/applicants", ({ req, params }) => {
  const user = requireUser(req, "employer");
  const o = requireOwnPost(user, params.id);
  return db.applications
    .filter((a) => a.opportunityId === o.id)
    .sort(byNewest)
    .map((a) => {
      const applicant = db.users.find((u) => u.id === a.userId);
      return {
        ...a,
        applicantSkills: applicant?.skills || "",
        applicantAvatarUrl: applicant?.avatarUrl || null,
      };
    });
});

// --- applications ---
route("POST", "/api/applications", async ({ req }) => {
  const user = requireUser(req, "job_seeker");
  const { fields, files } = await readMultipart(req);
  const opportunity = findOpportunity(clean(fields.opportunityId, 50));
  if (opportunity.status !== "Active")
    throw new HttpError(
      400,
      "This opportunity is no longer accepting applications.",
    );
  const fullName = clean(fields.fullName, 120);
  const email = clean(fields.email, 200);
  if (!fullName) throw new HttpError(400, "Full name is required.");
  if (!EMAIL_RE.test(email))
    throw new HttpError(400, "A valid email address is required.");
  if (!files.cv) throw new HttpError(400, "Please upload your CV.");
  if (
    db.applications.some(
      (a) => a.userId === user.id && a.opportunityId === opportunity.id,
    )
  ) {
    throw new HttpError(409, "You have already applied to this opportunity.");
  }
  const cv = storeFile(files.cv, CV_EXT, "CV");
  const application = {
    id: newId("a_"),
    opportunityId: opportunity.id,
    userId: user.id,
    fullName,
    email,
    coverMessage: clean(fields.coverMessage, 3000),
    cvUrl: cv.url,
    cvFileName: cv.originalName,
    status: "Pending",
    createdAt: new Date().toISOString(),
  };
  db.applications.push(application);
  saveDb();
  notifyUser(opportunity.employerId, {
    title: "New application",
    body: `${fullName} applied to ${opportunity.title}`,
    data: {
      type: "new_application",
      opportunityId: opportunity.id,
      userId: opportunity.employerId,
    },
  });
  return [201, application];
});

route("GET", "/api/applications/mine", ({ req }) => {
  const user = requireUser(req, "job_seeker");
  return db.applications
    .filter((a) => a.userId === user.id)
    .sort(byNewest)
    .map((a) => ({
      ...a,
      opportunity:
        db.opportunities.find((o) => o.id === a.opportunityId) || null,
    }));
});

route("PATCH", "/api/applications/:id", async ({ req, params }) => {
  const user = requireUser(req, "employer");
  const a = db.applications.find((x) => x.id === params.id);
  if (!a) throw new HttpError(404, "Application not found.");
  const opportunity = requireOwnPost(user, a.opportunityId);
  const b = await readJson(req);
  const oldStatus = a.status;
  a.status = pick(b.status, APPLICATION_STATUSES, "Status");
  saveDb();
  if (a.status !== oldStatus) {
    notifyUser(a.userId, {
      title: "Application update",
      body: `Your application for ${opportunity.title} is now ${a.status}.`,
      data: {
        type: "application_status",
        opportunityId: opportunity.id,
        userId: a.userId,
      },
    });
  }
  return a;
});

// Dev helper: restore the demo data.
route("POST", "/api/dev/reset", () => {
  db = seed(UPLOAD_DIR);
  saveDb();
  return { ok: true };
});

// ---------- server ----------
function serveUpload(res, pathname) {
  const file = path.join(
    UPLOAD_DIR,
    path.basename(decodeURIComponent(pathname)),
  );
  if (!fs.existsSync(file)) return send(res, 404, { error: "Not found." });
  res.writeHead(200, {
    "Content-Type":
      MIME[path.extname(file).toLowerCase()] || "application/octet-stream",
    ...CORS,
  });
  fs.createReadStream(file).pipe(res);
}

const server = http.createServer(async (req, res) => {
  const url = new URL(req.url, "http://localhost");
  try {
    if (req.method === "OPTIONS") return send(res, 204);
    if (req.method === "GET" && url.pathname.startsWith("/uploads/"))
      return serveUpload(res, url.pathname);
    for (const r of routes) {
      if (r.method !== req.method) continue;
      const m = url.pathname.match(r.re);
      if (!m) continue;
      const params = Object.fromEntries(
        r.keys.map((k, i) => [k, decodeURIComponent(m[i + 1])]),
      );
      const out = await r.handler({ req, params, query: url.searchParams });
      return Array.isArray(out) && typeof out[0] === "number"
        ? send(res, out[0], out[1])
        : send(res, 200, out);
    }
    send(res, 404, { error: "Route not found." });
  } catch (err) {
    if (err instanceof HttpError)
      return send(res, err.status, { error: err.message });
    console.error(err);
    send(res, 500, { error: "Something went wrong on the server." });
  }
});

if (require.main === module) {
  push.setSender(push.senderFromEnv(process.env));
  console.log(
    push.getSender()
      ? "Push notifications enabled"
      : "Push notifications disabled (GOOGLE_APPLICATION_CREDENTIALS is not set)",
  );
  server.listen(PORT, () =>
    console.log(`Khadamni API running on http://localhost:${PORT}`),
  );
}
module.exports = server;
