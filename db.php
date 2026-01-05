<?php
$host = "fdb1028.awardspace.net"; 
$user = "4558929_quizapp";       
$pass = "hamzahamza123";        
$db   = "4558929_quizapp";      

$conn = mysqli_connect($host, $user, $pass, $db);

if (!$conn) {
    die("Database connection failed: " . mysqli_connect_error());
}

?>
