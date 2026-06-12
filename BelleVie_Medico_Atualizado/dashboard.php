<?php
require_once __DIR__ . '/includes/config.php';
require_once __DIR__ . '/includes/auth.php';
requireLogin();
$user = currentUser();
$pageTitle = 'Minha Conta';
$activePage = 'dashboard';
include __DIR__ . '/includes/header.php';
?>

<section class="page-hero compact dashboard-hero">
    <div>
        <span class="eyebrow">Área do paciente</span>
        <h1>Meus agendamentos</h1>
        <p>Consulte os horários salvos no navegador, cancele registros de teste e acompanhe o status.</p>
    </div>
    <a class="btn btn-primary" href="agendamento.php">Adicionar consulta</a>
</section>

<?php if (isset($_GET['novo']) && $_GET['novo'] === '1'): ?>
    <div class="form-feedback show success" style="margin-top: 16px; margin-bottom: 0;">
        ✓ Agendamento realizado com sucesso! Ele foi salvo no seu navegador.
    </div>
<?php endif; ?>

<section class="dashboard-layout-v2">
    <aside class="patient-panel">
        <div class="avatar large" aria-hidden="true"><?= e(mb_substr($user['name'], 0, 1)) ?></div>
        <h2><?= e($user['name']) ?></h2>
        <p><?= e($user['email']) ?></p>
        <div class="mini-stats">
            <span><strong id="total-appointments">0</strong> agendamentos</span>
            <span><strong id="active-appointments">0</strong> ativos</span>
        </div>
    </aside>

    <div class="appointments-panel">
        <div class="panel-header">
            <div>
                <h2>Consultas e exames</h2>
                <p>Dados armazenados localmente para simulação.</p>
            </div>
            <select id="status-filter" aria-label="Filtrar status">
                <option value="all">Todos</option>
                <option value="Confirmado">Confirmados</option>
                <option value="Cancelado">Cancelados</option>
            </select>
        </div>
        <div class="appointments-list" id="appointments-list"></div>
        <div class="empty-state" id="empty-state">
            <h3>Nenhum agendamento encontrado</h3>
            <p>Comece criando um novo agendamento pelo formulário.</p>
            <a class="btn btn-primary" href="agendamento.php">Agendar agora</a>
        </div>
    </div>
</section>

<script src="assets/js/dashboard.js"></script>
<?php include __DIR__ . '/includes/footer.php'; ?>
