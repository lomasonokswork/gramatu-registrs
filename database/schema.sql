CREATE TYPE eksemplara_stavoklis AS ENUM ('Labs', 'Apmierinošs', 'Slikts', 'Norakstits');
CREATE TYPE darbinieka_loma AS ENUM ('Bibliotekārs', 'Administrators');


CREATE TABLE filiale (
    id INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    nosaukums VARCHAR(100) UNIQUE NOT NULL CHECK (BTRIM(nosaukums) <> ''),
    adrese VARCHAR(255) NULL,
    aktivs BOOLEAN NOT NULL DEFAULT TRUE
);

CREATE TABLE gramata (
    id INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    nosaukums VARCHAR(255) NOT NULL CHECK (BTRIM(nosaukums) <> ''),
    isbn VARCHAR(17) UNIQUE NULL,
    izdosanas_gads SMALLINT NULL CHECK (izdosanas_gads BETWEEN 1450 AND 2100),
    izdevejs VARCHAR(100) NULL
);

CREATE TABLE autors (
    id INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    vards VARCHAR(50) NOT NULL,
    uzvards VARCHAR(50) NOT NULL,
    CHECK (BTRIM(vards) <> '' AND BTRIM(uzvards) <> '')
);

CREATE TABLE gramata_autors (
    gramata_id INT NOT NULL REFERENCES gramata(id) ON DELETE CASCADE,
    autors_id INT NOT NULL REFERENCES autors(id),
    PRIMARY KEY (gramata_id, autors_id)
);
CREATE INDEX gramata_autors_autors_idx ON gramata_autors (autors_id);

CREATE TABLE eksemplars (
    id INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    gramata_id INT NOT NULL REFERENCES gramata(id),
    filiale_id INT NOT NULL REFERENCES filiale(id),
    inventara_nr VARCHAR(20) UNIQUE NOT NULL CHECK (BTRIM(inventara_nr) <> ''),
    stavoklis eksemplara_stavoklis NOT NULL
);
CREATE INDEX eksemplars_gramata_idx ON eksemplars (gramata_id);
CREATE INDEX eksemplars_filiale_idx ON eksemplars (filiale_id);

CREATE TABLE lasitajs (
    id INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    vards VARCHAR(50) NOT NULL,
    uzvards VARCHAR(50) NOT NULL,
    lasitaja_nr VARCHAR(20) UNIQUE NOT NULL,
    epasts VARCHAR(100) NOT NULL
        CHECK (epasts ~ '^[^@[:space:]]+@[^@[:space:]]+\.[^@[:space:]]+$'),
    talrunis VARCHAR(20),
    registracijas_datums DATE NOT NULL DEFAULT CURRENT_DATE,
    aktivs BOOLEAN NOT NULL DEFAULT TRUE,
    CHECK (BTRIM(vards) <> '' AND BTRIM(uzvards) <> '' AND BTRIM(lasitaja_nr) <> '')
);

CREATE UNIQUE INDEX lasitajs_epasts_uq ON lasitajs (LOWER(epasts));

CREATE TABLE darbinieks (
    id INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    vards VARCHAR(50) NOT NULL,
    uzvards VARCHAR(50) NOT NULL,
    lietotajvards VARCHAR(50) UNIQUE NOT NULL,
    paroles_hash VARCHAR(255) NOT NULL,
    loma darbinieka_loma NOT NULL,
    CHECK (BTRIM(vards) <> '' AND BTRIM(uzvards) <> ''
           AND BTRIM(lietotajvards) <> '' AND BTRIM(paroles_hash) <> '')
);
CREATE UNIQUE INDEX darbinieks_lietotajvards_lower_uq ON darbinieks (LOWER(lietotajvards));

CREATE TABLE izsniegsana (
    id INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    eksemplars_id INT NOT NULL REFERENCES eksemplars(id),
    lasitajs_id INT NOT NULL REFERENCES lasitajs(id),
    darbinieks_id INT NOT NULL REFERENCES darbinieks(id),
    izsniegsanas_datums TIMESTAMP NOT NULL DEFAULT NOW(),
    atdosanas_termins DATE NOT NULL,
    atgriesanas_datums TIMESTAMP NULL,
    CHECK (atdosanas_termins >= izsniegsanas_datums::date),
    CHECK (atgriesanas_datums IS NULL OR atgriesanas_datums >= izsniegsanas_datums)
);
CREATE INDEX izsniegsana_eksemplars_idx ON izsniegsana (eksemplars_id);
CREATE INDEX izsniegsana_lasitajs_idx   ON izsniegsana (lasitajs_id);
CREATE INDEX izsniegsana_darbinieks_idx ON izsniegsana (darbinieks_id);

CREATE UNIQUE INDEX izsniegsana_viens_aktivs_uq
    ON izsniegsana (eksemplars_id) WHERE atgriesanas_datums IS NULL;

CREATE TABLE eksemplara_parvietojums (
    id INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    eksemplars_id INT NOT NULL REFERENCES eksemplars(id),
    no_filiales_id INT NOT NULL REFERENCES filiale(id),
    uz_filiali_id INT NOT NULL REFERENCES filiale(id),
    parvietots TIMESTAMP NOT NULL DEFAULT NOW(),
    darbinieks_id INT NOT NULL REFERENCES darbinieks(id),
    CHECK (no_filiales_id <> uz_filiali_id)
);
CREATE INDEX parvietojums_eksemplars_idx ON eksemplara_parvietojums (eksemplars_id);

INSERT INTO filiale (nosaukums, adrese) VALUES
('Galvenā bibliotēka', NULL),
('Otrā filiāle', NULL);

INSERT INTO autors (vards, uzvards) VALUES
('Rūdolfs', 'Blaumanis'),
('Vilis', 'Plūdons'),
('Anna', 'Brigadere'),
('Jānis', 'Jaunsudrabiņš'),
('Andra', 'Neiburga');

INSERT INTO gramata (nosaukums, isbn, izdosanas_gads, izdevejs) VALUES
('Indrāni', '978-9934-0-1234-5', 1904, 'Zvaigzne ABC'),
('Mežvidi', NULL, 1926, 'Liesma'),
('Sprīdītis', '978-9934-0-2345-6', 1903, 'Zvaigzne ABC'),
('Baltā grāmata', NULL, 1921, 'Jumava'),
('Stāsti par mums', '978-9934-0-3456-7', 2015, 'Dienas Grāmata');

INSERT INTO gramata_autors (gramata_id, autors_id) VALUES
(1, 1),
(2, 2),
(3, 3),
(4, 4),
(5, 5),
(5, 1);

INSERT INTO eksemplars (gramata_id, filiale_id, inventara_nr, stavoklis) VALUES
(1, 1, 'INV-0001', 'Labs'),
(1, 1, 'INV-0002', 'Apmierinošs'),
(2, 1, 'INV-0003', 'Slikts'),
(3, 1, 'INV-0004', 'Labs'),
(3, 1, 'INV-0005', 'Labs'),
(4, 1, 'INV-0006', 'Apmierinošs'),
(5, 1, 'INV-0007', 'Labs');

INSERT INTO lasitajs (vards, uzvards, lasitaja_nr, epasts, talrunis, registracijas_datums, aktivs) VALUES
('Anna', 'Bērziņa', 'L-0001', 'anna.berzina@example.com', '+37120000001', '2023-01-15', TRUE),
('Mārtiņš', 'Ozols', 'L-0002', 'martins.ozols@example.com', '+37120000002', '2023-03-02', TRUE),
('Laura', 'Kalniņa', 'L-0003', 'laura.kalnina@example.com', '+37120000003', '2024-06-20', TRUE),
('Pēteris', 'Liepa', 'L-0004', 'peteris.liepa@example.com', NULL, '2022-09-10', FALSE);

INSERT INTO darbinieks (vards, uzvards, lietotajvards, paroles_hash, loma) VALUES
('Ilze', 'Zariņa', 'ilze', 'TESTA_HASH_1', 'Administrators'),
('Jānis', 'Krūmiņš', 'janis', 'TESTA_HASH_2', 'Bibliotekārs');

INSERT INTO izsniegsana (eksemplars_id, lasitajs_id, darbinieks_id, izsniegsanas_datums, atdosanas_termins, atgriesanas_datums) VALUES
(1, 1, 2, '2026-10-01 10:15:00', '2026-10-29', '2026-10-25 14:30:00'),
(4, 2, 2, '2026-11-05 09:40:00', '2026-12-03', NULL),
(7, 3, 1, '2026-11-10 16:05:00', '2026-12-08', NULL),
(2, 1, 1, '2026-09-01 11:00:00', '2026-09-29', '2026-10-05 12:20:00');