-- ============================================================
-- mini_linkedin — setup.sql (MODIFIED FOR LARAVEL)
-- ============================================================

-- We assume the DB is already created by Laravel/Env, 
-- but we keep this for safety.
CREATE DATABASE IF NOT EXISTS mini_linkedin
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE mini_linkedin;

-- ------------------------------------------------------------
-- 1. USERS (Table creation removed)
-- IMPORTANT: Run 'php artisan migrate' before running this file 
-- so the users table exists with the 'role' column.
-- ------------------------------------------------------------

-- ------------------------------------------------------------
-- 2. PROFILS (one per candidat)
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS profils (
  id           INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  user_id      BIGINT UNSIGNED NOT NULL UNIQUE, -- Changed to BIGINT for Laravel
  titre        VARCHAR(150),
  bio          TEXT,
  localisation VARCHAR(100),
  disponible   TINYINT(1)   NOT NULL DEFAULT 1,
  created_at   TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at   TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
);

-- ------------------------------------------------------------
-- 3. COMPETENCES
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS competences (
  id         INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  nom        VARCHAR(100) NOT NULL,
  categorie  VARCHAR(100),
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

-- ------------------------------------------------------------
-- 4. PROFIL_COMPETENCE (pivot)
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS profil_competence (
  profil_id      INT UNSIGNED NOT NULL,
  competence_id  INT UNSIGNED NOT NULL,
  niveau         ENUM('débutant','intermédiaire','expert') NOT NULL DEFAULT 'débutant',
  PRIMARY KEY (profil_id, competence_id),
  FOREIGN KEY (profil_id)     REFERENCES profils(id)     ON DELETE CASCADE,
  FOREIGN KEY (competence_id) REFERENCES competences(id) ON DELETE CASCADE
);

-- ------------------------------------------------------------
-- 5. OFFRES
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS offres (
  id           INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  user_id      BIGINT UNSIGNED NOT NULL,          -- Changed to BIGINT for Laravel
  titre        VARCHAR(150) NOT NULL,
  description  TEXT,
  localisation VARCHAR(100),
  type         ENUM('CDI','CDD','stage')       NOT NULL DEFAULT 'CDI',
  actif        TINYINT(1)  NOT NULL DEFAULT 1,
  created_at   TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at   TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
);

-- ------------------------------------------------------------
-- 6. CANDIDATURES
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS candidatures (
  id         INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  offre_id   INT UNSIGNED NOT NULL,
  profil_id  INT UNSIGNED NOT NULL,
  message    TEXT,
  statut     ENUM('en_attente','acceptee','refusee') NOT NULL DEFAULT 'en_attente',
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  UNIQUE KEY uq_candidature (offre_id, profil_id),
  FOREIGN KEY (offre_id)  REFERENCES offres(id)   ON DELETE CASCADE,
  FOREIGN KEY (profil_id) REFERENCES profils(id)  ON DELETE CASCADE
);

-- ============================================================
-- SAMPLE DATA
-- ============================================================

-- Insert into the table Laravel created
INSERT INTO users (name, email, password, role, created_at, updated_at) VALUES
  ('Admin One',       'admin@test.com',     '$2y$12$YourHashHere000000000000000000000000000000000000000000000', 'admin', NOW(), NOW()),
  ('Alice Recruteur', 'alice@corp.com',      '$2y$12$YourHashHere000000000000000000000000000000000000000000000', 'recruteur', NOW(), NOW()),
  ('Bob Recruteur',   'bob@startup.io',      '$2y$12$YourHashHere000000000000000000000000000000000000000000000', 'recruteur', NOW(), NOW()),
  ('Candidat One',    'cand1@mail.com',      '$2y$12$YourHashHere000000000000000000000000000000000000000000000', 'candidat', NOW(), NOW()),
  ('Candidat Two',    'cand2@mail.com',      '$2y$12$YourHashHere000000000000000000000000000000000000000000000', 'candidat', NOW(), NOW());

INSERT INTO profils (user_id, titre, bio, localisation, disponible) VALUES
  (4, 'Développeur Full-Stack', 'Passionné par Laravel et Vue.js', 'Casablanca', 1),
  (5, 'Designer UX/UI',         'Spécialisée Figma et Adobe XD',   'Rabat',      1);

INSERT INTO competences (nom, categorie) VALUES
  ('Laravel',    'Backend'),
  ('Vue.js',     'Frontend'),
  ('MySQL',      'Base de données'),
  ('Figma',      'Design'),
  ('Docker',     'DevOps');

INSERT INTO profil_competence (profil_id, competence_id, niveau) VALUES
  (1, 1, 'expert'),
  (1, 2, 'intermédiaire'),
  (1, 3, 'intermédiaire'),
  (2, 4, 'expert'),
  (2, 2, 'débutant');

INSERT INTO offres (user_id, titre, description, localisation, type, actif) VALUES
  (2, 'Développeur Laravel Senior',  'API REST pour plateforme SaaS',         'Casablanca', 'CDI',   1),
  (2, 'Stagiaire Frontend Vue.js',   'Stage de 6 mois, équipe produit',        'Casablanca', 'stage', 1),
  (3, 'Développeur Full-Stack',      'Startup fintech, stack Laravel + Vue',   'Rabat',      'CDD',   1);

INSERT INTO candidatures (offre_id, profil_id, message, statut) VALUES
  (1, 1, 'Très motivé, 4 ans d expérience Laravel', 'en_attente');