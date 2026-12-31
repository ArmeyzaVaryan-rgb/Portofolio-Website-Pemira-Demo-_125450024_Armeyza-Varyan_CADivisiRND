-- =========================================================
-- E-VOTING KAMPUS - DATABASE FULL INSTALL
-- Kompatibel dengan PHP Native + MySQL + XAMPP
-- Cara pakai: Import file ini ke phpMyAdmin
-- =========================================================

SET FOREIGN_KEY_CHECKS = 0;
DROP DATABASE IF EXISTS evoting;
SET FOREIGN_KEY_CHECKS = 1;

CREATE DATABASE evoting CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE evoting;

-- =========================================================
-- 1. TABEL USERS (Admin & Pemilih)
-- =========================================================
CREATE TABLE users (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    nim VARCHAR(80) NOT NULL UNIQUE,
    nama VARCHAR(150) NOT NULL,
    email VARCHAR(190) NULL UNIQUE,
    password VARCHAR(255) NOT NULL,
    role ENUM('admin','voter') NOT NULL DEFAULT 'voter',
    is_active TINYINT(1) NOT NULL DEFAULT 0,
    has_voted TINYINT(1) NOT NULL DEFAULT 0,
    deleted_at TIMESTAMP NULL DEFAULT NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

-- =========================================================
-- 2. TABEL CANDIDATES (Kahim = election_id 1, Senator = 2)
-- =========================================================
CREATE TABLE candidates (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    election_id TINYINT UNSIGNED NOT NULL,
    nomor_urut INT UNSIGNED NOT NULL,
    nama VARCHAR(150) NOT NULL,
    foto_url VARCHAR(500) NULL,
    visi TEXT NOT NULL,
    misi TEXT NULL,
    misi_status ENUM('none','draft','approved') NOT NULL DEFAULT 'none',
    program_kerja TEXT NULL,
    program_kerja_status ENUM('none','draft','approved') NOT NULL DEFAULT 'none',
    is_active TINYINT(1) NOT NULL DEFAULT 1,
    UNIQUE KEY uq_candidates_nomor (election_id, nomor_urut)
) ENGINE=InnoDB;

-- =========================================================
-- 3. TABEL VOTES
-- 1 baris = 1 pilihan kandidat oleh 1 pemilih
-- =========================================================
CREATE TABLE votes (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    election_id TINYINT UNSIGNED NOT NULL,
    voter_id BIGINT UNSIGNED NOT NULL,
    candidate_id BIGINT UNSIGNED NOT NULL,
    vote_hash VARCHAR(64) NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE KEY uq_vote_hash (vote_hash),
    INDEX idx_votes_voter (voter_id),
    INDEX idx_votes_election (election_id),
    CONSTRAINT fk_votes_voter FOREIGN KEY (voter_id) REFERENCES users(id) ON DELETE CASCADE,
    CONSTRAINT fk_votes_candidate FOREIGN KEY (candidate_id) REFERENCES candidates(id) ON DELETE RESTRICT
) ENGINE=InnoDB;

-- =========================================================
-- 4. TABEL AUDIT_LOGS
-- =========================================================
CREATE TABLE audit_logs (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    user_id BIGINT UNSIGNED NULL,
    action VARCHAR(50) NOT NULL,
    description VARCHAR(500) NOT NULL,
    ip_address VARCHAR(45) NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_audit_user FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE SET NULL
) ENGINE=InnoDB;

-- =========================================================
-- 5. DATA AWAL (SEED)
-- Password untuk SEMUA akun contoh di bawah: "password"
-- =========================================================
SET @hash_pass = '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi';

-- Akun Admin (email HARUS cocok dengan file admin_accounts.php)
INSERT INTO users (nim, nama, email, password, role, is_active, has_voted) VALUES
('ADMIN001', 'Admin Utama', 'armeyzauyy@gmail.com', @hash_pass, 'admin', 1, 0),
('ADMIN002', 'Admin Pemilih', 'eyy2911@gmail.com', @hash_pass, 'admin', 1, 0);

-- Akun Pemilih Uji Coba (sudah aktif)
INSERT INTO users (nim, nama, email, password, role, is_active, has_voted) VALUES
('125450024', 'Pemilih Uji Coba', NULL, @hash_pass, 'voter', 1, 0);

-- Akun Pemilih Belum Aktif (untuk uji fitur aktivasi admin)
INSERT INTO users (nim, nama, email, password, role, is_active, has_voted) VALUES
('125450025', 'Pemilih Belum Aktif', NULL, @hash_pass, 'voter', 0, 0);

-- Kandidat Ketua Himpunan (election_id = 1)
INSERT INTO candidates (election_id, nomor_urut, nama, foto_url, visi, misi, misi_status, program_kerja, program_kerja_status, is_active) VALUES
(1, 1, 'Kandidat Kahim 1', '', 'Mewujudkan himpunan yang aktif dan transparan.', 'Meningkatkan komunikasi antar anggota
Transparansi laporan keuangan', 'approved', 'Rapat rutin bulanan
Publikasi laporan', 'approved', 1),
(1, 2, 'Kandidat Kahim 2', '', 'Himpunan yang kolaboratif dan inklusif.', 'Kolaborasi lintas divisi
Program pengembangan soft skill', 'approved', 'Workshop karier
Mentoring anggota baru', 'approved', 1);

-- Kandidat Senator (election_id = 2)
INSERT INTO candidates (election_id, nomor_urut, nama, foto_url, visi, misi, misi_status, program_kerja, program_kerja_status, is_active) VALUES
(2, 1, 'Kandidat Senator 1', '', 'Aspirasi mahasiswa tersampaikan dengan baik.', 'Menampung aspirasi secara rutin
Koordinasi dengan senat fakultas', 'approved', 'Forum aspirasi bulanan
Laporan ke senat', 'approved', 1),
(2, 2, 'Kandidat Senator 2', '', 'Sinergi mahasiswa dan organisasi.', 'Menjembatani mahasiswa dan himpunan
Program kolaborasi bersama', 'approved', 'Diskusi terbuka
Proyek kolaborasi', 'approved', 1);

-- =========================================================
-- 6. VERIFIKASI
-- =========================================================
SELECT 'Database evoting berhasil dibuat.' AS status;
SELECT COUNT(*) AS total_users FROM users;
SELECT COUNT(*) AS total_candidates FROM candidates;
