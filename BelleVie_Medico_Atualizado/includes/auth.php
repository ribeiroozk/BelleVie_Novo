<?php
/**
 * BelleVie - Sistema simples de autenticação (protótipo)
 * Usuários são armazenados em um arquivo JSON local (database/users.json)
 * Em produção, isso seria substituído pelo banco de dados (ver database/schema.sql)
 */

declare(strict_types=1);

if (session_status() === PHP_SESSION_NONE) {
    session_start();
}

define('USERS_FILE', __DIR__ . '/../database/users.json');

function loadUsers(): array
{
    if (!file_exists(USERS_FILE)) {
        return [];
    }
    $content = file_get_contents(USERS_FILE);
    $data = json_decode($content, true);
    return is_array($data) ? $data : [];
}

function saveUsers(array $users): bool
{
    $dir = dirname(USERS_FILE);
    if (!is_dir($dir)) {
        mkdir($dir, 0775, true);
    }
    return file_put_contents(USERS_FILE, json_encode($users, JSON_PRETTY_PRINT | JSON_UNESCAPED_UNICODE)) !== false;
}

function findUserByEmail(string $email): ?array
{
    foreach (loadUsers() as $user) {
        if (strcasecmp($user['email'], $email) === 0) {
            return $user;
        }
    }
    return null;
}

function createUser(string $name, string $email, string $password): array
{
    $users = loadUsers();

    if (findUserByEmail($email) !== null) {
        return ['success' => false, 'message' => 'Este e-mail já está cadastrado.'];
    }

    $newUser = [
        'id' => count($users) > 0 ? max(array_column($users, 'id')) + 1 : 1,
        'name' => $name,
        'email' => $email,
        'password_hash' => password_hash($password, PASSWORD_DEFAULT),
        'role' => 'patient',
        'created_at' => date('Y-m-d H:i:s'),
    ];

    $users[] = $newUser;

    if (!saveUsers($users)) {
        return ['success' => false, 'message' => 'Não foi possível salvar o cadastro. Tente novamente.'];
    }

    return ['success' => true, 'user' => $newUser];
}

function attemptLogin(string $email, string $password): array
{
    $user = findUserByEmail($email);

    if ($user === null || !password_verify($password, $user['password_hash'])) {
        return ['success' => false, 'message' => 'E-mail ou senha incorretos.'];
    }

    $_SESSION['user'] = [
        'id' => $user['id'],
        'name' => $user['name'],
        'email' => $user['email'],
        'role' => $user['role'],
    ];

    return ['success' => true, 'user' => $user];
}

function currentUser(): ?array
{
    return $_SESSION['user'] ?? null;
}

function isLoggedIn(): bool
{
    return currentUser() !== null;
}

function logoutUser(): void
{
    unset($_SESSION['user']);
    session_destroy();
}

function requireLogin(string $redirectTo = 'login.php'): void
{
    if (!isLoggedIn()) {
        header('Location: ' . $redirectTo . '?aviso=login_necessario');
        exit;
    }
}
