-- BelleVie - Modelagem do Banco de Dados (MySQL)
-- Protótipo acadêmico para futura evolução

DROP DATABASE IF EXISTS bellevie_db;
CREATE DATABASE bellevie_db CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE bellevie_db;

-- 1. Tabela de Usuários (Pacientes e Equipe Médica/Administrativa)
CREATE TABLE IF NOT EXISTS users (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    role ENUM('patient', 'receptionist', 'doctor', 'admin') NOT NULL DEFAULT 'patient',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB;

-- 2. Tabela de Dados Adicionais de Pacientes
CREATE TABLE IF NOT EXISTS patients (
    user_id INT PRIMARY KEY,
    birth_date DATE NOT NULL,
    gender VARCHAR(20) NULL,
    phone VARCHAR(20) NOT NULL,
    document VARCHAR(20) NOT NULL UNIQUE, -- CPF/RG
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
) ENGINE=InnoDB;

-- 3. Tabela de Dados de Especialidades
CREATE TABLE IF NOT EXISTS specialties (
    id VARCHAR(50) PRIMARY KEY, -- ex: 'ginecologia', 'obstetricia'
    name VARCHAR(100) NOT NULL,
    slug VARCHAR(100) NOT NULL UNIQUE,
    description TEXT NULL
) ENGINE=InnoDB;

-- 4. Tabela de Médicas
CREATE TABLE IF NOT EXISTS doctors (
    user_id INT PRIMARY KEY,
    crm VARCHAR(20) NOT NULL UNIQUE,
    biography TEXT NULL,
    profile_picture VARCHAR(255) NULL,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
) ENGINE=InnoDB;

-- 5. Serviços (Consultas, Exames, Procedimentos)
CREATE TABLE IF NOT EXISTS services (
    id VARCHAR(50) PRIMARY KEY, -- ex: 'consulta-ginecologica'
    name VARCHAR(100) NOT NULL,
    slug VARCHAR(100) NOT NULL UNIQUE,
    type ENUM('Consulta', 'Exame', 'Procedimento') NOT NULL,
    specialty_id VARCHAR(50) NOT NULL,
    duration_minutes INT NOT NULL DEFAULT 45,
    description TEXT NULL,
    price DECIMAL(10,2) NULL,
    FOREIGN KEY (specialty_id) REFERENCES specialties(id)
) ENGINE=InnoDB;

-- 6. Tabela Associativa Médicas e Serviços
CREATE TABLE IF NOT EXISTS doctor_services (
    doctor_id INT NOT NULL,
    service_id VARCHAR(50) NOT NULL,
    PRIMARY KEY (doctor_id, service_id),
    FOREIGN KEY (doctor_id) REFERENCES doctors(user_id) ON DELETE CASCADE,
    FOREIGN KEY (service_id) REFERENCES services(id) ON DELETE CASCADE
) ENGINE=InnoDB;

-- 7. Disponibilidade de Horários por Profissional
CREATE TABLE IF NOT EXISTS doctor_availability (
    id INT AUTO_INCREMENT PRIMARY KEY,
    doctor_id INT NOT NULL,
    day_of_week ENUM('segunda', 'terca', 'quarta', 'quinta', 'sexta', 'sabado', 'domingo') NOT NULL,
    start_time TIME NOT NULL,
    end_time TIME NOT NULL,
    FOREIGN KEY (doctor_id) REFERENCES doctors(user_id) ON DELETE CASCADE
) ENGINE=InnoDB;

-- 8. Bloqueios de Agenda (Férias, Feriados, Indisponibilidades)
CREATE TABLE IF NOT EXISTS schedule_blocks (
    id INT AUTO_INCREMENT PRIMARY KEY,
    doctor_id INT NOT NULL,
    start_date DATETIME NOT NULL,
    end_date DATETIME NOT NULL,
    reason VARCHAR(255) NULL,
    FOREIGN KEY (doctor_id) REFERENCES doctors(user_id) ON DELETE CASCADE
) ENGINE=InnoDB;

-- 9. Agendamentos
CREATE TABLE IF NOT EXISTS appointments (
    id VARCHAR(50) PRIMARY KEY, -- ex: 'BV-1623490000000'
    patient_id INT NOT NULL,
    doctor_id INT NOT NULL,
    service_id VARCHAR(50) NOT NULL,
    appointment_date DATE NOT NULL,
    appointment_time TIME NOT NULL,
    notes VARCHAR(255) NULL,
    status ENUM('Pendente', 'Confirmado', 'Remarcado', 'Cancelado', 'Realizado', 'Falta') NOT NULL DEFAULT 'Confirmado',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (patient_id) REFERENCES users(id),
    FOREIGN KEY (doctor_id) REFERENCES doctors(user_id),
    FOREIGN KEY (service_id) REFERENCES services(id)
) ENGINE=InnoDB;

-- 10. Histórico de Mudanças de Status (Auditoria de Agendamento)
CREATE TABLE IF NOT EXISTS appointment_status_history (
    id INT AUTO_INCREMENT PRIMARY KEY,
    appointment_id VARCHAR(50) NOT NULL,
    status VARCHAR(50) NOT NULL,
    changed_by INT NOT NULL,
    notes VARCHAR(255) NULL,
    changed_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (appointment_id) REFERENCES appointments(id) ON DELETE CASCADE,
    FOREIGN KEY (changed_by) REFERENCES users(id)
) ENGINE=InnoDB;

-- 11. Termos de Consentimento (LGPD)
CREATE TABLE IF NOT EXISTS consent_terms (
    id INT AUTO_INCREMENT PRIMARY KEY,
    patient_id INT NOT NULL,
    term_version VARCHAR(20) NOT NULL DEFAULT 'v1.0',
    accepted_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    ip_address VARCHAR(45) NULL,
    FOREIGN KEY (patient_id) REFERENCES users(id) ON DELETE CASCADE
) ENGINE=InnoDB;

-- 12. Logs de Auditoria do Sistema
CREATE TABLE IF NOT EXISTS audit_logs (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NULL,
    action VARCHAR(100) NOT NULL,
    table_name VARCHAR(50) NULL,
    record_id VARCHAR(50) NULL,
    details TEXT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE SET NULL
) ENGINE=InnoDB;

-- Inserção de Dados Fictícios Iniciais (Seeders)

-- Especialidades
INSERT INTO specialties (id, name, slug, description) VALUES
('ginecologia', 'Ginecologia', 'ginecologia', 'Saúde preventiva da mulher, anticoncepção e exames de rotina.'),
('obstetricia', 'Obstetrícia', 'obstetricia', 'Acompanhamento gestacional completo e parto seguro.'),
('exames', 'Exames e Procedimentos', 'exames-procedimentos', 'Exames diagnósticos rápidos e pequenos procedimentos.');

-- Serviços
INSERT INTO services (id, name, slug, type, specialty_id, duration_minutes, description) VALUES
('consulta-ginecologica', 'Consulta ginecológica', 'consulta-ginecológica', 'Consulta', 'ginecologia', 45, 'Avaliação clínica, orientação preventiva e encaminhamentos quando necessário.'),
('pre-natal', 'Pré-natal', 'pre-natal', 'Consulta', 'obstetricia', 50, 'Acompanhamento gestacional com histórico, rotina de exames e orientações.'),
('ultrassom', 'Ultrassonografia pélvica/transvaginal', 'ultrassom', 'Exame', 'exames', 35, 'Exame de imagem com preparo informado pela recepção após o agendamento.'),
('diu', 'Avaliação para DIU/implante', 'avaliacao-diu', 'Procedimento', 'ginecologia', 40, 'Consulta de orientação e avaliação de indicação para métodos contraceptivos.');

-- Usuários Médicas (Dra. Beatriz, Dra. Jéssica, Dra. Marina)
INSERT INTO users (id, name, email, password_hash, role) VALUES
(2, 'Dra. Beatriz Cardoso', 'beatriz.cardoso@example.com', '$2y$10$xyz', 'doctor'),
(3, 'Dra. Jéssica Amaral', 'jessica.amaral@example.com', '$2y$10$xyz', 'doctor'),
(4, 'Dra. Marina Alves', 'marina.alves@example.com', '$2y$10$xyz', 'doctor');

-- Dados Médicas
INSERT INTO doctors (user_id, crm, biography) VALUES
(2, 'CRM-SP 123456', 'Médica ginecologista e obstetra focada em parto humanizado.'),
(3, 'CRM-SP 654321', 'Especialista em ginecologia preventiva, colposcopia e ultrassonografia.'),
(4, 'CRM-SP 789012', 'Médica dedicada à obstetrícia de alto risco e medicina fetal.');

-- Associação de Serviços com Médicas
INSERT INTO doctor_services (doctor_id, service_id) VALUES
(2, 'consulta-ginecologica'),
(2, 'pre-natal'),
(3, 'consulta-ginecologica'),
(3, 'ultrassom'),
(3, 'diu'),
(4, 'pre-natal'),
(4, 'ultrassom');

-- Disponibilidade Médicas
INSERT INTO doctor_availability (doctor_id, day_of_week, start_time, end_time) VALUES
(2, 'segunda', '08:00:00', '18:00:00'),
(2, 'terca', '08:00:00', '18:00:00'),
(2, 'quarta', '08:00:00', '18:00:00'),
(2, 'sexta', '08:00:00', '18:00:00'),
(3, 'terca', '08:00:00', '18:00:00'),
(3, 'quinta', '08:00:00', '18:00:00'),
(3, 'sexta', '08:00:00', '18:00:00'),
(3, 'sabado', '08:00:00', '12:00:00'),
(4, 'segunda', '08:00:00', '18:00:00'),
(4, 'quarta', '08:00:00', '18:00:00'),
(4, 'quinta', '08:00:00', '18:00:00');

-- Usuário Paciente de teste (Ana Souza, senha '123456')
INSERT INTO users (id, name, email, password_hash, role) VALUES
(1, 'Ana Souza', 'ana@example.com', '$2y$10$tM2xK9d/gN3/iE9J2mR3eu4sWw6ZfM2E.11JzFj7L7.E0fD1vG7g.', 'patient');

INSERT INTO patients (user_id, birth_date, gender, phone, document) VALUES
(1, '1995-04-12', 'Feminino', '(11) 99999-9999', '123.456.789-00');
