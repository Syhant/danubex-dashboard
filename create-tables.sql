-- Bot Instances tablosu
CREATE TABLE IF NOT EXISTS bot_instances (
    id SERIAL PRIMARY KEY,
    user_id INTEGER REFERENCES users(id) ON DELETE CASCADE,
    name VARCHAR(255) NOT NULL,
    strategy VARCHAR(100) NOT NULL,
    exchange VARCHAR(50) NOT NULL,
    trading_pair VARCHAR(50) NOT NULL,
    config JSON NOT NULL,
    status VARCHAR(20) DEFAULT 'idle',
    container_id VARCHAR(255),
    performance JSON DEFAULT '{"totalProfit": 0, "totalTrades": 0, "winRate": 0}'::json,
    started_at TIMESTAMP,
    stopped_at TIMESTAMP,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Trades tablosu
CREATE TABLE IF NOT EXISTS trades (
    id SERIAL PRIMARY KEY,
    bot_id INTEGER REFERENCES bot_instances(id) ON DELETE CASCADE,
    user_id INTEGER REFERENCES users(id) ON DELETE CASCADE,
    exchange VARCHAR(50) NOT NULL,
    symbol VARCHAR(50) NOT NULL,
    side VARCHAR(10) NOT NULL CHECK (side IN ('buy', 'sell')),
    price DECIMAL(20, 8) NOT NULL,
    amount DECIMAL(20, 8) NOT NULL,
    fee DECIMAL(20, 8),
    fee_asset VARCHAR(20),
    profit DECIMAL(20, 8),
    order_id VARCHAR(255),
    executed_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Commission Logs tablosu
CREATE TABLE IF NOT EXISTS commission_logs (
    id SERIAL PRIMARY KEY,
    user_id INTEGER REFERENCES users(id),
    sponsor_id INTEGER REFERENCES users(id),
    trade_id INTEGER REFERENCES trades(id),
    trade_amount DECIMAL(20, 8) NOT NULL,
    platform_commission DECIMAL(20, 8) NOT NULL,
    sponsor_commission DECIMAL(20, 8),
    user_profit DECIMAL(20, 8) NOT NULL,
    status VARCHAR(20) DEFAULT 'pending' CHECK (status IN ('pending', 'paid', 'cancelled')),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Exchange Credentials tablosu
CREATE TABLE IF NOT EXISTS exchange_credentials (
    id SERIAL PRIMARY KEY,
    user_id INTEGER REFERENCES users(id) ON DELETE CASCADE,
    exchange VARCHAR(50) NOT NULL,
    api_key VARCHAR(255) NOT NULL,
    api_secret TEXT NOT NULL,
    passphrase VARCHAR(255),
    testnet BOOLEAN DEFAULT false,
    is_active BOOLEAN DEFAULT true,
    permissions JSON DEFAULT '["SPOT"]'::json,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(user_id, exchange)
);

-- Index'ler
CREATE INDEX IF NOT EXISTS idx_users_email ON users(email);
CREATE INDEX IF NOT EXISTS idx_users_referral ON users(referral_code);
CREATE INDEX IF NOT EXISTS idx_bot_user ON bot_instances(user_id);
CREATE INDEX IF NOT EXISTS idx_trades_bot ON trades(bot_id);
CREATE INDEX IF NOT EXISTS idx_trades_user ON trades(user_id);
