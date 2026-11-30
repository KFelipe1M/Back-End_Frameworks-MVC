-- Script SQL oficial para criação e carga inicial no MySQL Workbench
-- Compatível com a modelagem ORM em app/models/user.py

CREATE DATABASE IF NOT EXISTS meu_banco_flask
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_unicode_ci;

USE meu_banco_flask;

CREATE TABLE IF NOT EXISTS usuarios (
    id INT AUTO_INCREMENT PRIMARY KEY,
    nome VARCHAR(100) NOT NULL,
    email VARCHAR(120) NOT NULL UNIQUE,
    senha VARCHAR(120) NOT NULL,
    tipo_usuario VARCHAR(20) NOT NULL DEFAULT 'comum'
);

INSERT IGNORE INTO usuarios (nome, email, senha, tipo_usuario) VALUES
    ('Administrador do Sistema', 'admin@email.com', 'admin123', 'admin'),
    ('Marlon Silva', 'marlon@email.com', 'senha123', 'comum');
