-- ============================================================
-- BASE DE DONNEES : magasina
-- Theme N°4 — Commerce en ligne
-- Conforme au modele impose dans le sujet
-- ============================================================

CREATE DATABASE IF NOT EXISTS magasina
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE magasina;

-- ── Table client ─────────────────────────────────────────────
CREATE TABLE client (
  id_client   INT PRIMARY KEY AUTO_INCREMENT,
  nom         VARCHAR(80)  NOT NULL,
  prenom      VARCHAR(80)  NOT NULL,
  adresse     VARCHAR(200) NOT NULL,
  code_postal VARCHAR(10)  NOT NULL,
  ville       VARCHAR(100) NOT NULL,
  email       VARCHAR(150) NOT NULL UNIQUE,
  mot_de_passe VARCHAR(255) NOT NULL,
  tel         VARCHAR(20)  NULL
);

-- ── Table produit ─────────────────────────────────────────────
-- Note : la marque est un attribut direct (pas de table separee,
--        conforme a la simplification demandee dans le sujet)
CREATE TABLE produit (
  id_produit  INT PRIMARY KEY AUTO_INCREMENT,
  designation VARCHAR(200) NOT NULL,
  marque      VARCHAR(80)  NOT NULL,
  prix        DECIMAL(8,2) NOT NULL,
  categorie   ENUM('informatique','video','divers') NOT NULL,
  description TEXT         NULL,
  stock       INT          NOT NULL DEFAULT 0,
  photo_url   VARCHAR(255) NULL
);

-- ── Table commande ────────────────────────────────────────────
CREATE TABLE commande (
  id_commande      INT PRIMARY KEY AUTO_INCREMENT,
  id_client        INT          NOT NULL,
  date_commande    DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  montant_total    DECIMAL(10,2) NOT NULL,
  adresse_livraison VARCHAR(200) NULL,
  cp_livraison     VARCHAR(10)  NULL,
  ville_livraison  VARCHAR(100) NULL,
  statut           ENUM('en_attente','validee','expediee','annulee')
                   NOT NULL DEFAULT 'en_attente',
  FOREIGN KEY (id_client) REFERENCES client(id_client)
);

-- ── Table ligne (lignes de commande) ──────────────────────────
CREATE TABLE ligne (
  id_ligne     INT PRIMARY KEY AUTO_INCREMENT,
  id_commande  INT          NOT NULL,
  id_produit   INT          NOT NULL,
  quantite     INT          NOT NULL,
  prix_unitaire DECIMAL(8,2) NOT NULL,
  FOREIGN KEY (id_commande) REFERENCES commande(id_commande) ON DELETE CASCADE,
  FOREIGN KEY (id_produit)  REFERENCES produit(id_produit)
);

-- ── Table administrateur ──────────────────────────────────────
CREATE TABLE administrateur (
  id_admin     INT PRIMARY KEY AUTO_INCREMENT,
  email        VARCHAR(150) NOT NULL UNIQUE,
  mot_de_passe VARCHAR(255) NOT NULL,
  nom          VARCHAR(100) NOT NULL
);

-- ============================================================
-- DONNEES DE TEST
-- ============================================================

-- Produits informatique
INSERT INTO produit (designation, marque, prix, categorie, stock) VALUES
  ('Ordinateur Portable 15" Core i5', 'Dell',    699.99, 'informatique', 5),
  ('Ordinateur Portable 14" Ryzen 5', 'HP',      579.00, 'informatique', 8),
  ('Ecran 27" 4K IPS',                'LG',      349.00, 'informatique', 12),
  ('Clavier Mecanique RGB',           'Logitech', 89.99, 'informatique', 20),
  ('Souris Sans Fil Ergonomique',     'Logitech', 49.90, 'informatique', 30),
  ('Disque SSD 1To',                  'Samsung', 119.00, 'informatique', 15),
  ('Memoire RAM 16Go DDR5',           'Corsair',  79.99, 'informatique', 25),
  ('Webcam HD 1080p',                 'Logitech', 59.99, 'informatique', 18);

-- Produits video
INSERT INTO produit (designation, marque, prix, categorie, stock) VALUES
  ('TV OLED 55"',                     'LG',      899.00, 'video', 4),
  ('TV QLED 50" 4K',                  'Samsung', 649.00, 'video', 6),
  ('Barre de Son 2.1 300W',           'Sony',    199.00, 'video', 10),
  ('Projecteur Full HD',              'Epson',   449.00, 'video', 3),
  ('Lecteur Blu-Ray 4K',              'Sony',    149.00, 'video', 7),
  ('Camera de Surveillance 4K',       'Arlo',    179.00, 'video', 9);

-- Produits divers (accessoires/consommables)
INSERT INTO produit (designation, marque, prix, categorie, stock) VALUES
  ('Cable HDMI 2.1 2m',               'Belkin',   19.90, 'divers', 50),
  ('Hub USB-C 7 ports',               'Anker',    39.90, 'divers', 35),
  ('Sac a Dos Ordinateur 15"',        'Samsonite',59.00, 'divers', 20),
  ('Tapis de Souris XXL',             'Steelseries',24.99,'divers',40),
  ('Multiprise Parafoudre 6 prises',  'Belkin',   34.90, 'divers', 22),
  ('Nettoyant Ecran 250ml',           'Screen-Kleen',9.99,'divers',60);

-- Admin par defaut (mot de passe : admin123 — hache par bcrypt dans l'appli)
-- Ce hash est fourni a titre indicatif, Rails regenere via has_secure_password
INSERT INTO administrateur (email, mot_de_passe, nom) VALUES
  ('admin@magasina.fr', '$2a$12$placeholder_hash_replace_by_rails', 'Administrateur');
