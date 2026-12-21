<?php
header("Cache-Control: no-store, no-cache, must-revalidate, max-age=0");
header("Cache-Control: post-check=0, pre-check=0", false);
header("Pragma: no-cache");

// Retrieve the raw POST data
$jsonData = file_get_contents('php://input');
// Decode the JSON data into a PHP associative array
$data = json_decode($jsonData, true);
// Check if decoding was successful
if ($data !== null) {
	// no addslashes needed: prepared statements handle quotes safely
	$name = strip_tags($data['name'] ?? '');
	$key = $data['key'] ?? '';

	require_once(__DIR__ . '/config.php');
	if ($key !== API_KEY or trim($name) == "")
		die("access denied");

	require_once('connect.php');

	// Check if the category name already exists
	$stmt = $con->prepare("SELECT * FROM categories WHERE name = ?");
	$stmt->bind_param("s", $name); // "s" = string
	$stmt->execute();
	$checkResult = $stmt->get_result();
	$stmt->close();

	if ($checkResult->num_rows > 0) {
		// Category name already exists
		http_response_code(400); // Bad Request
		echo "Category name already exists";
	}
	else {
		$stmt = $con->prepare("insert into categories (name) values (?)");
		$stmt->bind_param("s", $name);
		try {
			$stmt->execute();
			echo "Record Added";
		}
		catch (mysqli_sql_exception $e) {
			// can't add record
			http_response_code(400); // Bad Request
			echo "Can't add this record";
		}
		$stmt->close();
	}
	$con->close();
}
else {
	// JSON decoding failed
	http_response_code(400); // Bad Request
	echo "Invalid JSON data";
}
?>
