<?php
header("Cache-Control: no-store, no-cache, must-revalidate, max-age=0");
header("Cache-Control: post-check=0, pre-check=0", false);
header("Pragma: no-cache");

require_once('connect.php');
$name = $_GET['name'] ?? '';

// use ? instead of putting the user input directly in the SQL
$sql = "select products.pid, products.name, products.quantity, products.price, categories.name category
from products
INNER JOIN categories on products.cid = categories.cid
where products.name LIKE ?";

$stmt = mysqli_prepare($con, $sql);
$search = "%" . $name . "%"; // the % signs go in the value, not in the SQL
mysqli_stmt_bind_param($stmt, "s", $search); // "s" = string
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
