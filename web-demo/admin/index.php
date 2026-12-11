<?php
$uploadDir = __DIR__ . '/../uploads/';
$message = '';

if (!is_dir($uploadDir)) {
    @mkdir($uploadDir, 0755, true);
}

if ($_SERVER['REQUEST_METHOD'] === 'POST' && isset($_FILES['asset'])) {
    $fileName = basename($_FILES['asset']['name']);
    $targetPath = $uploadDir . $fileName;

    if (move_uploaded_file($_FILES['asset']['tmp_name'], $targetPath)) {
        $safeName = htmlspecialchars($fileName, ENT_QUOTES, 'UTF-8');
        $message = "Fichier déposé avec succès : <a href=\"/uploads/{$safeName}\" style=\"color:#38bdf8;\">/uploads/{$safeName}</a>";
    } else {
        $message = "Erreur lors de l'envoi du fichier.";
    }
}
?>
<!DOCTYPE html>
<html lang="fr">
<head>
  <meta charset="UTF-8" />
  <title>NovaCorp Lab — Administration</title>
  <style>
    body {
      font-family: system-ui, sans-serif;
      background: #0f172a;
      color: #e2e8f0;
      display: grid;
      place-items: center;
      min-height: 100vh;
      margin: 0;
    }
    .box {
      background: #1e293b;
      border: 1px solid #334155;
      border-radius: 10px;
      padding: 2rem;
      max-width: 480px;
      width: 90%;
    }
    h1 { font-size: 1.25rem; margin-bottom: 0.75rem; color: #38bdf8; }
    p { color: #94a3b8; font-size: 0.92rem; margin-bottom: 1rem; }
    form { display: flex; flex-direction: column; gap: 0.75rem; margin-top: 1rem; }
    input[type="file"] { color: #e2e8f0; }
    button {
      background: #38bdf8;
      color: #0f172a;
      border: none;
      border-radius: 6px;
      padding: 0.6rem 1rem;
      font-weight: 600;
      cursor: pointer;
    }
    .msg {
      margin-top: 1rem;
      padding: 0.75rem;
      border-radius: 6px;
      background: rgba(56, 189, 248, 0.12);
      border: 1px solid rgba(56, 189, 248, 0.35);
      font-size: 0.9rem;
    }
  </style>
</head>
<body>
  <div class="box">
    <h1>Console d'administration interne</h1>
    <p>Gestion des médias du portail NovaCorp Lab (répertoire cible : <code>/uploads/</code>).</p>

    <form method="POST" enctype="multipart/form-data">
      <label for="asset">Envoyer un fichier statique :</label>
      <input type="file" id="asset" name="asset" required />
      <button type="submit">Déposer sur le serveur</button>
    </form>

    <?php if ($message !== ''): ?>
      <div class="msg"><?= $message ?></div>
    <?php endif; ?>

    <p style="margin-top:1.25rem; margin-bottom:0;">
      <a href="/" style="color:#38bdf8;">&larr; Retour à l'accueil</a>
    </p>
  </div>
</body>
</html>

