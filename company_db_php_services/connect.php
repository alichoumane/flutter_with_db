<?php
// CORS: allow the app to call these services from a browser (Chrome)
// "*" allows any website: restrict it in production
header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Headers: Content-Type");
header("Access-Control-Allow-Methods: GET, POST, OPTIONS");
// the browser sends an OPTIONS request before a JSON POST: only the headers are needed
if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') { exit; }

require_once(__DIR__ . '/config.php');

$con=mysqli_connect(DB_HOST, DB_USER, DB_PASS, DB_NAME);
// Check connection
if (mysqli_connect_errno())
{
  echo "Failed to connect to MySQL: " . mysqli_connect_error();
}

?>
