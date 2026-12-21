<?php
header("Cache-Control: no-store, no-cache, must-revalidate, max-age=0");
header("Cache-Control: post-check=0, pre-check=0", false);
header("Pragma: no-cache");

// Retrieve the raw POST data
$jsonData = file_get_contents('php://input');
// Decode the JSON data into a PHP associative array
$data = json_decode($jsonData, true);
if ($data !== null) {

	// get data from POST request
	// no addslashes needed: prepared statements handle quotes safely
	$name = strip_tags($data['name'] ?? '');
	$quantity = (int)($data['quantity'] ?? 0);   // force a number
	$price = (float)($data['price'] ?? 0);        // force a number
	$category_name = strip_tags($data['category_name'] ?? '');
	$key = $data['key'] ?? '';

	require_once(__DIR__ . '/config.php');
	if ($key !== API_KEY or trim($name) == "")
		die("access denied");

	require_once('connect.php');

	// Find the category id from the db
	$stmt = $con->prepare("SELECT cid FROM categories WHERE name = ?");
	$stmt->bind_param("s", $category_name); // "s" = string
	$stmt->execute();
	$result = $stmt->get_result();

	if ($result->num_rows > 0) {
		$row = $result->fetch_assoc();
		$cid = $row['cid'];
	} else {
		echo "Error: Category not found";
		exit();
	}
	$stmt->close();

	// insert data into database
	$stmt = $con->prepare("INSERT INTO products (name, quantity, price, cid) VALUES (?, ?, ?, ?)");
	$stmt->bind_param("sidi", $name, $quantity, $price, $cid); // s=string, i=int, d=decimal, i=int

	try {
		$stmt->execute();
		echo "New product added successfully";
	}
	catch (mysqli_sql_exception $e) {
		// don't send the SQL or the db error to the user
		http_response_code(400); // Bad Request
		echo "Error: can't add product";
	}

	$stmt->close();
	$con->close();
}
else {
   // JSON decoding failed
   http_response_code(400); // Bad Request
   echo "Invalid JSON data";
}

?>
