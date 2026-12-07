<?php
header("Cache-Control: no-store, no-cache, must-revalidate, max-age=0");
header("Cache-Control: post-check=0, pre-check=0", false);
header("Pragma: no-cache");

require_once('connect.php');
$pid = (int)($_GET['pid'] ?? 0); // force the id to be a number

// use ? instead of putting the user input directly in the SQL
$sql = "select products.pid, products.name, products.quantity, products.price, categories.name category
from products
INNER JOIN categories on products.cid = categories.cid
where products.pid = ?";

$stmt = mysqli_prepare($con, $sql);
mysqli_stmt_bind_param($stmt, "i", $pid); // "i" = integer
mysqli_stmt_execute($stmt);
$result = mysqli_stmt_get_result($stmt);

$emparray = array();
while($row = mysqli_fetch_assoc($result))
    $emparray[] = $row;

echo(json_encode($emparray));
// Free result set
mysqli_free_result($result);
mysqli_stmt_close($stmt);
mysqli_close($con);
?>
