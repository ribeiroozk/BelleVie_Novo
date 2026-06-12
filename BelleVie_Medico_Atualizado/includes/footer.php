</main>
<footer class="site-footer">
    <div class="footer-grid">
        <div>
            <a class="brand brand-footer" href="index.php">
                <img src="assets/img/logobellevie.png" alt="Logo BelleVie" style="height: 80px; width: auto; filter: brightness(0) invert(1);">
                <p style="margin-top: 10px;">BelleVie - Ginecologia e obstetrícia</p>
            </a>
            <p>Protótipo acadêmico desenvolvido em PHP, CSS e JavaScript puro.</p>
        </div>
        <div>
            <h3>Atendimento</h3>
            <p><?= e($clinic['hours']) ?></p>
            <p><?= e($clinic['phone']) ?></p>
        </div>
        <div>
            <h3>Links úteis</h3>
            <a href="agendamento.php">Agendar consulta</a>
            <a href="dashboard.php">Ver meus agendamentos</a>
            <a href="politica-privacidade.php">Política de privacidade</a>
        </div>
    </div>
    <div class="footer-bottom">
        <span>&copy; <?= date('Y') ?> BelleVie. Todos os direitos reservados.</span>
        <a href="#topo">Voltar ao topo ↑</a>
    </div>
</footer>
<script src="assets/js/app.js"></script>
</body>
</html>
