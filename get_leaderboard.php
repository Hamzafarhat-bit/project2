<?php
header('Content-Type: application/json');
include 'db.php'; // Make sure this connects to your AwardSpace database

// Fetch top scores
$sql = "SELECT u.id, u.name, r.score 
        FROM users u 
        LEFT JOIN results r ON u.id = r.user_id
        ORDER BY r.score DESC NULLS LAST";

$result = $conn->query($sql);

$leaderboard = [];

if ($result) {
    while ($row = $result->fetch_assoc()) {
        $leaderboard[] = [
            'userId' => $row['id'],
            'name' => $row['name'],
            'score' => (int)$row['score'],
        ];
    }
}

echo json_encode(['status' => 'success', 'leaderboard' => $leaderboard]);
?>
