CREATE TABLE users (
                    id INTEGER PRIMARY KEY AUTOINCREMENT,
                    token_hash TEXT NOT NULL UNIQUE,
                    created_at TEXT NOT NULL,
                    ip_hash TEXT NOT NULL
                , email TEXT, password_hash TEXT, plan TEXT NOT NULL DEFAULT 'free');
CREATE TABLE requests (
                    id INTEGER PRIMARY KEY AUTOINCREMENT,
                    user_id INTEGER NOT NULL REFERENCES users(id) ON DELETE CASCADE,
                    month TEXT NOT NULL,
                    ts TEXT NOT NULL,
                    model TEXT NOT NULL,
                    status TEXT NOT NULL,
                    prompt_tokens INTEGER NOT NULL DEFAULT 0,
                    completion_tokens INTEGER NOT NULL DEFAULT 0,
                    cost_usd REAL NOT NULL DEFAULT 0,
                    upstream_id TEXT NOT NULL DEFAULT ''
                );
CREATE INDEX idx_requests_user_month
                    ON requests(user_id, month, status);
CREATE INDEX idx_users_ip_created
                    ON users(ip_hash, created_at);
CREATE TABLE auth_sessions (
                    token_hash TEXT PRIMARY KEY,
                    user_id INTEGER NOT NULL REFERENCES users(id) ON DELETE CASCADE,
                    created_at TEXT NOT NULL,
                    last_seen_at TEXT NOT NULL
                );
CREATE INDEX idx_auth_sessions_user
                    ON auth_sessions(user_id);
CREATE TABLE cloud_dishes (
                    owner_id INTEGER NOT NULL REFERENCES users(id) ON DELETE CASCADE,
                    dish_id TEXT NOT NULL,
                    payload TEXT NOT NULL,
                    updated_at TEXT NOT NULL,
                    PRIMARY KEY (owner_id, dish_id)
                );
CREATE TABLE dish_shares (
                    owner_id INTEGER NOT NULL,
                    dish_id TEXT NOT NULL,
                    recipient_email TEXT NOT NULL,
                    created_at TEXT NOT NULL,
                    PRIMARY KEY (owner_id, dish_id, recipient_email),
                    FOREIGN KEY (owner_id, dish_id)
                        REFERENCES cloud_dishes(owner_id, dish_id) ON DELETE CASCADE
                );
CREATE INDEX idx_dish_shares_recipient
                    ON dish_shares(recipient_email);
CREATE TABLE password_resets (
                    id INTEGER PRIMARY KEY AUTOINCREMENT,
                    user_id INTEGER NOT NULL REFERENCES users(id) ON DELETE CASCADE,
                    code_hash TEXT NOT NULL,
                    created_at TEXT NOT NULL,
                    expires_at TEXT NOT NULL,
                    used_at TEXT
                );
CREATE INDEX idx_password_resets_user
                    ON password_resets(user_id);
CREATE UNIQUE INDEX idx_users_email ON users(email) WHERE email IS NOT NULL;
