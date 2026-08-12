<?php
$conn=mysqli_connect("localhost","root","", "maison");
if(!$conn){
echo '<script>alert("No se puede conectar a la base de datos"); window.location="index.html";</script>';
    exit();
}
?>