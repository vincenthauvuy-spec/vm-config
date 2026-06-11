-- ─────────────────────────────────────────────────
-- LOCMNS - Script d'initialisation BDD
-- Exécuté une seule fois au 1er démarrage du conteneur
-- ─────────────────────────────────────────────────

-- Encodage UTF-8
ALTER DATABASE locmns CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

-- Note : La création des tables est gérée par Hibernate (spring.jpa.hibernate.ddl-auto)
-- Ce fichier sert uniquement à l'initialisation du charset et
-- à l'insertion de données de démarrage si besoin.

-- Exemple : données de référence (à adapter selon ton projet)
-- INSERT INTO role (nom) VALUES ('ADMIN'), ('GESTIONNAIRE'), ('UTILISATEUR')
-- ON DUPLICATE KEY UPDATE nom = VALUES(nom);
