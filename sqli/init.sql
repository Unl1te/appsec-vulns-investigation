CREATE TABLE users (
  id SERIAL PRIMARY KEY,
  username TEXT,
  email TEXT,
  password TEXT
);
INSERT INTO users (username, email, password) VALUES
('alice', 'alice@example.com', 'secret1'),
('bob',   'bob@example.com',   'secret2'),
('admin', 'admin@example.com', 'SuperSecretAdminPass');
