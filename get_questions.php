<?php
header('Content-Type: application/json');
include 'db.php';

// Optional: receive userId
$data = json_decode(file_get_contents("php://input"), true);
$userId = $data['userId'] ?? 0;

// Fetch top scores
$query = "
    SELECT u.name, r.score 
    FROM results r 
    JOIN users u ON r.user_id = u.id 
    ORDER BY r.score DESC, r.id ASC
    LIMIT 10
";
$result = $conn->query($query);

$scores = [];
while ($row = $result->fetch_assoc()) {
    $scores[] = $row;
}

echo json_encode([
    "status" => "success",
    "scores" => $scores
]);
?>
