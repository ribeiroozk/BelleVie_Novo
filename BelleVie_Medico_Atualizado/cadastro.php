<?php
require_once __DIR__ . '/includes/config.php';
require_once __DIR__ . '/includes/auth.php';

$pageTitle = 'Criar conta';
$activePage = 'cadastro';

$error = '';

if (isLoggedIn()) {
    header('Location: dashboard.php');
    exit;
}

if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    $name = trim((string) ($_POST['name'] ?? ''));
    $email = trim((string) ($_POST['email'] ?? ''));
    $password = (string) ($_POST['password'] ?? '');
    $confirm = (string) ($_POST['confirm'] ?? '');

    if ($name === '' || $email === '' || $password === '' || $confirm === '') {
        $error = 'Preencha todos os campos.';
    } elseif (!filter_var($email, FILTER_VALIDATE_EMAIL)) {
        $error = 'Informe um e-mail válido.';
    } elseif (strlen($password) < 6) {
        $error = 'A senha deve ter pelo menos 6 caracteres.';
    } elseif ($password !== $confirm) {
        $error = 'As senhas não coincidem.';
    } else {
        $result = createUser($name, $email, $password);
        if ($result['success']) {
            header('Location: login.php?cadastro=sucesso');
            exit;
        }
        $error = $result['message'];
    }
}

include __DIR__ . '/includes/header.php';
?>

<section class="page-hero compact">
    <span class="eyebrow">Área do paciente</span>
    <h1>Criar minha conta</h1>
    <p>Cadastre-se para agendar consultas e acompanhar seu histórico.</p>
</section>

<section class="auth-shell">
    <div class="auth-card">
        <?php if ($error !== ''): ?>
            <div class="form-feedback show error"><?= e($error) ?></div>
        <?php endif; ?>

        <form method="post" class="auth-form" novalidate>
            <label>
                Nome completo
                <input type="text" name="name" required autocomplete="name" value="<?= e($_POST['name'] ?? '') ?>">
            </label>
            <label>
                E-mail
                <input type="email" name="email" required autocomplete="email" value="<?= e($_POST['email'] ?? '') ?>">
            </label>
            <label>
                Senha
                <input type="password" name="password" required autocomplete="new-password" minlength="6">
            </label>
            <label>
                Confirmar senha
                <input type="password" name="confirm" required autocomplete="new-password" minlength="6">
            </label>
            <button type="submit" class="btn btn-primary btn-wide">Criar conta</button>
        </form>

        <p class="auth-switch">Já tem conta? <a href="login.php">Entrar</a></p>
    </div>
</section>

<?php include __DIR__ . '/includes/footer.php'; ?>
