<!DOCTYPE html> 
<html lang="en"> 
<head> 
<meta charset="UTF-8"> 
<meta name="viewport" content="width=device-width, initial-scale=1.0"> 
<title>Simple E-Commerce Portal</title> 
<style> 
body { font-family: Arial, sans-serif; background: #f5f5f5; margin: 0; } 
header { background: #333; color: white; padding: 10px; text-align: center; } 
nav a { color: white; margin: 0 10px; text-decoration: none; } 
section { padding: 20px; display: none; } 
.active { display: block; } 
.product { background: white; border: 1px solid #ccc; padding: 10px; margin: 10px; border
radius: 5px; display: inline-block; width: 200px; vertical-align: top; } 
button { background: #333; color: white; border: none; padding: 5px 10px; cursor: pointer; 
border-radius: 3px; } 
input, textarea { width: 100%; padding: 8px; margin: 5px 0; } 
.error { color: red; font-size: 0.9em; } 
</style> 
</head> 
<body> 
<header> 
<h1>FutureHope E-Commerce</h1> 
<nav> 
<a href="#" onclick="showPage('home')">Home</a> 
<a href="#" onclick="showPage('products')">Products</a> 
<a href="#" onclick="showPage('about')">About Us</a> 
<a href="#" onclick="showPage('contact')">Contact Us</a> 
<a href="#" onclick="showPage('register')">Register</a> 
<a href="#" onclick="showPage('login')">Login</a> 
</nav> 
</header> 
<section id="home" class="active"> 
<h2>Welcome to FutureHope!</h2> 
<p>Shop your favorite items easily and securely.</p> 
</section> 
section id="products"> 
<h2>Product Items</h2> 
<div id="productList"></div> 
</section> 
<section id="about"> 
<h2>About Us</h2> 
<p>We are a trusted e-commerce platform providing quality products and great 
service.</p> 
</section> 
<section id="contact"> 
<h2>Contact Us</h2> 
<p>Email: support@futurehope.com</p> 
<p>Phone: +91 9876543210</p> 
</section> 
<section id="register"> 
<h2>User Registration</h2> 
<form id="registerForm"> 
<label>Name:</label> 
<input type="text" id="regName" required> 
<label>Email:</label> 
<input type="email" id="regEmail" required> 
<label>Password:</label> 
<input type="password" id="regPass" required minlength="6"> 
<button type="submit">Register</button> 
</form> 
<p id="regError" class="error"></p> 
</section> 
<section id="login"> 
<h2>Login</h2> 
<form id="loginForm"> 
<label>Email:</label> 
<input type="email" id="loginEmail" required> 
<label>Password:</label> 
<input type="password" id="loginPass" required> 
<button type="submit">Login</button> 
</form> 
<p id="loginError" class="error"></p> 
</section> 
<section id="orders"> 
<h2>Orders List</h2> 
<ul id="orderList"></ul> 
<h3>Wishlist</h3> 
<ul id="wishlist"></ul> 
<h3>Comments & Reviews</h3> 
<textarea id="reviewText" placeholder="Write a review..."></textarea> 
<button onclick="addReview()">Submit Review</button> 
<ul id="reviewList"></ul> 
</section> 
<section id="care"> 
<h2>Customer Care</h2> 
<textarea id="careMsg" placeholder="Enter your message..."></textarea> 
<button onclick="sendMessage()">Send Message</button> 
<p id="careStatus"></p> 
</section> 
<script> 
const products = [ 
{name: "Smartphone", price: 15000}, 
{name: "Headphones", price: 2000}, 
{name: "Laptop", price: 55000}, 
{name: "Shoes", price: 2500} 
]; 
let orders = []; 
let wishlist = []; 
let reviews = []; 
function showPage(id) { 
document.querySelectorAll("section").forEach(sec => sec.classList.remove("active")); 
document.getElementById(id).classList.add("active"); 
} 
function loadProducts() { 
const list = document.getElementById("productList"); 
products.forEach((p, i) => { 
const div = document.createElement("div"); 
div.className = "product"; 
div.innerHTML = `<h4>${p.name}</h4><p>Price: ₹${p.price}</p> 
<button onclick="addToOrder(${i})">Order</button> 
<button onclick="addToWishlist(${i})">Wishlist</button>`; 
list.appendChild(div); 
}); 
} 
loadProducts(); 
document.getElementById("registerForm").onsubmit = (e) => { 
e.preventDefault(); 
const name = regName.value.trim(); 
const email = regEmail.value.trim(); 
const pass = regPass.value.trim(); 
if (!name || !email || !pass) { 
regError.textContent = "All fields are required."; 
} else if (pass.length < 6) { 
regError.textContent = "Password must be at least 6 characters."; 
} else { 
localStorage.setItem("user", JSON.stringify({name, email, pass})); 
regError.textContent = "Registration successful! You can login now."; 
e.target.reset(); 
} 
}; 
document.getElementById("loginForm").onsubmit = (e) => { 
e.preventDefault(); 
const email = loginEmail.value.trim(); 
const pass = loginPass.value.trim(); 
const user = JSON.parse(localStorage.getItem("user")); 
if (user && user.email === email && user.pass === pass) { 
loginError.textContent = "Login successful!"; 
showPage("products"); 
} else { 
loginError.textContent = "Invalid credentials!"; 
} 
}; 
function addToOrder(i) { 
orders.push(products[i]); 
document.getElementById("orderList").innerHTML = orders.map(o => `<li>${o.name} - 
₹${o.price}</li>`).join(''); 
alert("Added to orders!"); 
showPage("orders"); 
} 
function addToWishlist(i) { 
wishlist.push(products[i]); 
document.getElementById("wishlist").innerHTML = wishlist.map(w => `<li>${w.name} - 
₹${w.price}</li>`).join(''); 
alert("Added to wishlist!"); 
showPage("orders"); 
} 
function addReview() { 
const text = document.getElementById("reviewText").value.trim(); 
if (text) { 
reviews.push(text); 
document.getElementById("reviewList").innerHTML = reviews.map(r => 
`<li>${r}</li>`).join(''); 
document.getElementById("reviewText").value = ""; 
} else { 
alert("Please write something before submitting."); 
} 
} 
function sendMessage() { 
const msg = document.getElementById("careMsg").value.trim(); 
if (msg) { 
document.getElementById("careStatus").textContent = "Your message has been sent!"; 
document.getElementById("careMsg").value = ""; 
} else { 
document.getElementById("careStatus").textContent = "Enter a message first!"; 
} 
} 
</script> 
</body> 
</html>
