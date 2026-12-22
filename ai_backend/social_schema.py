"""Tables for the showcase (spec 5.2). Added with CREATE TABLE IF NOT EXISTS.

Friends tables and the FTS index are not part of the launch slice.
"""
from __future__ import annotations

import sqlite3

SCHEMA = """
CREATE TABLE IF NOT EXISTS authors (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    kind TEXT NOT NULL,
    user_id INTEGER UNIQUE REFERENCES users(id) ON DELETE CASCADE,
    pf_sub TEXT UNIQUE,
    public_id TEXT NOT NULL UNIQUE,
    display_name TEXT NOT NULL,
    avatar TEXT,
    public_name TEXT,
    public_avatar TEXT,
    locale TEXT,
    rules_version TEXT,
    rules_accepted_at TEXT,
    age_confirmed_at TEXT,
    suspended_until TEXT,
    suspension_reason TEXT,
    created_at TEXT NOT NULL,
    last_signed_at TEXT
);
CREATE TABLE IF NOT EXISTS social_profiles (
    author_id INTEGER PRIMARY KEY REFERENCES authors(id) ON DELETE CASCADE,
    handle TEXT NOT NULL UNIQUE,
    streak_visibility TEXT NOT NULL DEFAULT 'off',
    platepal_suggestions INTEGER NOT NULL DEFAULT 0,
    handle_lookup INTEGER NOT NULL DEFAULT 1,
    handle_changed_at TEXT
);
CREATE TABLE IF NOT EXISTS posts (
    id TEXT PRIMARY KEY,
    author_id INTEGER NOT NULL REFERENCES authors(id) ON DELETE CASCADE,
    origin TEXT NOT NULL,
    audience TEXT NOT NULL,
    status TEXT NOT NULL,
    scan TEXT NOT NULL DEFAULT 'none',
    friends_visible INTEGER NOT NULL DEFAULT 1,
    payload TEXT NOT NULL,
    content_hash TEXT NOT NULL,
    title TEXT,
    lang TEXT,
    media_id TEXT,
    dish_ref TEXT,
    created_at TEXT NOT NULL,
    submitted_at TEXT,
    published_at TEXT,
    closed_at TEXT,
    imports INTEGER NOT NULL DEFAULT 0,
    like_count INTEGER NOT NULL DEFAULT 0,
    comment_count INTEGER NOT NULL DEFAULT 0,
    comments_open INTEGER NOT NULL DEFAULT 0,
    scan_attempts INTEGER DEFAULT 0,
    scan_next_at TEXT,
    scan_note TEXT,
    scan_categories TEXT
);
DROP INDEX IF EXISTS idx_posts_author_dish;
CREATE UNIQUE INDEX IF NOT EXISTS idx_posts_author_dish_open
    ON posts(author_id, dish_ref)
    WHERE dish_ref IS NOT NULL AND status IN ('in_review', 'published', 'live_friends');
CREATE INDEX IF NOT EXISTS posts_public ON posts(status, published_at DESC, id);
CREATE TABLE IF NOT EXISTS post_media (
    id TEXT PRIMARY KEY,
    owner_id INTEGER NOT NULL REFERENCES authors(id) ON DELETE CASCADE,
    post_id TEXT,
    sha256 TEXT NOT NULL,
    width INTEGER NOT NULL,
    height INTEGER NOT NULL,
    bytes INTEGER NOT NULL,
    colour TEXT,
    encrypted INTEGER NOT NULL DEFAULT 0,
    created_at TEXT NOT NULL
);
CREATE TABLE IF NOT EXISTS moderation_events (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    post_id TEXT,
    author_id INTEGER,
    actor TEXT NOT NULL,
    admin_id INTEGER,
    action TEXT NOT NULL,
    scope TEXT,
    reason_code TEXT,
    note TEXT,
    automated_detection INTEGER NOT NULL DEFAULT 0,
    model TEXT,
    content_hash TEXT,
    created_at TEXT NOT NULL
);
CREATE INDEX IF NOT EXISTS idx_moderation_events_post ON moderation_events(post_id);
CREATE TABLE IF NOT EXISTS statements (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    event_id INTEGER NOT NULL,
    author_id INTEGER,
    post_id TEXT,
    restriction TEXT NOT NULL,
    ground TEXT NOT NULL,
    clause TEXT,
    facts TEXT,
    automated_detection INTEGER NOT NULL DEFAULT 0,
    automated_decision INTEGER NOT NULL DEFAULT 0,
    redress_until TEXT,
    delivered_via TEXT,
    sent_at TEXT,
    seen_at TEXT,
    locale TEXT
);
CREATE TABLE IF NOT EXISTS notices (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    target_type TEXT NOT NULL,
    target_id TEXT NOT NULL,
    reporter_author_id INTEGER,
    reporter_email TEXT,
    reporter_name TEXT,
    category TEXT NOT NULL,
    explanation TEXT,
    good_faith INTEGER NOT NULL DEFAULT 1,
    snapshot TEXT,
    status TEXT NOT NULL DEFAULT 'open',
    created_at TEXT NOT NULL,
    decided_at TEXT,
    decision_event_id INTEGER,
    complaint_token_hash TEXT
);
CREATE TABLE IF NOT EXISTS complaints (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    kind TEXT NOT NULL,
    event_id INTEGER NOT NULL,
    author_id INTEGER,
    text TEXT,
    status TEXT NOT NULL DEFAULT 'open',
    created_at TEXT NOT NULL,
    decided_at TEXT,
    admin_id INTEGER,
    answer TEXT
);
CREATE TABLE IF NOT EXISTS admin_accounts (
    user_id INTEGER PRIMARY KEY REFERENCES users(id) ON DELETE CASCADE,
    totp_secret TEXT NOT NULL,
    totp_confirmed_at TEXT,
    created_at TEXT NOT NULL,
    last_totp_counter INTEGER
);
CREATE TABLE IF NOT EXISTS admin_recovery_codes (
    user_id INTEGER NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    code_hash TEXT NOT NULL,
    used_at TEXT
);
CREATE TABLE IF NOT EXISTS admin_sessions (
    token_hash TEXT PRIMARY KEY,
    user_id INTEGER NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    created_at TEXT NOT NULL,
    last_seen_at TEXT NOT NULL,
    ip_hash TEXT
);
CREATE TABLE IF NOT EXISTS showcase_visits (
    month TEXT NOT NULL,
    visitor_key TEXT NOT NULL,
    PRIMARY KEY (month, visitor_key)
);
CREATE TABLE IF NOT EXISTS showcase_stats (
    month TEXT PRIMARY KEY,
    recipients INTEGER NOT NULL DEFAULT 0
);
"""


def init_schema(conn: sqlite3.Connection) -> None:
    conn.executescript(SCHEMA)
