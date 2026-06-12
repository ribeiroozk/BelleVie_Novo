<?php
require_once __DIR__ . '/includes/config.php';
require_once __DIR__ . '/includes/auth.php';

$pageTitle = 'Entrar';
$activePage = 'login';

$error = '';

if (isLoggedIn()) {
    header('Location: dashboard.php');
    exit;
}

if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    $email = trim((string) ($_POST['email'] ?? ''));
    $password = (string) ($_POST['password'] ?? '');

    if ($email === '' || $password === '') {
        $error = 'Preencha e-mail e senha.';
    } else {
        $result = attemptLogin($email, $password);
        if ($result['success']) {
            header('Location: dashboard.php');
            exit;
        }
        $error = $result['message'];
    }
}

include __DIR__ . '/includes/header.php';
?>

<section class="page-hero compact">
    <span class="eyebrow">Área do paciente</span>
    <h1>Entrar na sua conta</h1>
    <p>Acesse para visualizar e gerenciar seus agendamentos.</p>
</section>

<section class="auth-shell">
    <div class="auth-card">
        <?php if (isset($_GET['aviso']) && $_GET['aviso'] === 'login_necessario'): ?>
            <div class="form-feedback show error">Você precisa entrar para acessar essa página.</div>
        <?php endif; ?>

        <?php if (isset($_GET['cadastro']) && $_GET['cadastro'] === 'sucesso'): ?>
            <div class="form-feedback show success">✓ Cadastro realizado com sucesso! Faça login para continuar.</div>
        <?php endif; ?>

        <?php if ($error !== ''): ?>
            <div class="form-feedback show error"><?= e($error) ?></div>
        <?php endif; ?>

        <form method="post" class="auth-form" novalidate>
            <label>
                E-mail
                <input type="email" name="email" required autocomplete="email" value="<?= e($_POST['email'] ?? '') ?>">
            </label>
            <label>
                Senha
                <input type="password" name="password" required autocomplete="current-password">
            </label>
            <button type="submit" class="btn btn-primary btn-wide">Entrar</button>
        </form>

        <p class="auth-switch">Ainda não tem conta? <a href="cadastro.php">Cadastre-se</a></p>

        <div class="notice-card">
            <strong>Conta de demonstração</strong>
            <p>E-mail: <code>ana@example.com</code><br>Senha: <code>123456</code></p>
        </div>
    </div>
</section>

<?php include __DIR__ . '/includes/footer.php'; ?>
