#!/bin/bash
set -e

dnf update -y
dnf install httpd -y

cat > /var/www/html/index.html <<'EOF'
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8">
  <title>Dhiv Technologies | AWS Three-Tier App</title>
  <link rel="stylesheet" href="styles.css">
</head>
<body>
<header class="navbar">
  <div class="brand">
    <div class="logo-box">DT</div>
    <span>Dhiv Technologies</span>
  </div>
  <span class="badge">AWS Three-Tier App</span>
</header>

<main class="hero">
  <section class="card">
    <h1>Production Cloud Application</h1>
    <p>Frontend hosted on Apache, backend powered by Flask, and data served from Amazon RDS MySQL.</p>

    <div class="architecture">
      <span>Web Tier</span>
      <span>→</span>
      <span>App Tier</span>
      <span>→</span>
      <span>RDS MySQL</span>
    </div>

    <button id="loginButton">Fetch User Data</button>
    <div id="loader" class="loader hidden"></div>
    <div id="response" class="response-box">Click the button to test backend connectivity.</div>
  </section>
</main>

<footer>
  <p>Deployed on AWS | VPC • ALB • EC2 • RDS • Auto Scaling</p>
</footer>

<script src="script.js"></script>
</body>
</html>
EOF

cat > /var/www/html/styles.css <<'EOF'
* {
  margin: 0;
  padding: 0;
  box-sizing: border-box;
}

body {
  font-family: Arial, Helvetica, sans-serif;
  background: linear-gradient(135deg, #0f172a, #1e3a8a);
  color: #ffffff;
  min-height: 100vh;
}

.navbar {
  height: 75px;
  padding: 0 40px;
  display: flex;
  justify-content: space-between;
  align-items: center;
  background: rgba(15, 23, 42, 0.9);
  border-bottom: 1px solid rgba(255,255,255,0.1);
}

.brand {
  display: flex;
  align-items: center;
  gap: 12px;
  font-size: 22px;
  font-weight: bold;
}

.logo-box {
  width: 45px;
  height: 45px;
  background: #38bdf8;
  color: #082f49;
  border-radius: 10px;
  display: flex;
  align-items: center;
  justify-content: center;
  font-weight: bold;
}

.badge {
  background: #22c55e;
  color: #052e16;
  padding: 8px 14px;
  border-radius: 20px;
  font-size: 14px;
  font-weight: bold;
}

.hero {
  min-height: calc(100vh - 130px);
  display: flex;
  justify-content: center;
  align-items: center;
  padding: 30px;
}

.card {
  width: 100%;
  max-width: 720px;
  background: rgba(255,255,255,0.12);
  border: 1px solid rgba(255,255,255,0.18);
  border-radius: 22px;
  padding: 45px;
  text-align: center;
  box-shadow: 0 25px 60px rgba(0,0,0,0.35);
}

.card h1 {
  font-size: 42px;
  margin-bottom: 18px;
}

.card p {
  color: #dbeafe;
  line-height: 1.7;
  margin-bottom: 28px;
}

.architecture {
  display: flex;
  justify-content: center;
  gap: 12px;
  flex-wrap: wrap;
  margin-bottom: 30px;
}

.architecture span {
  background: rgba(255,255,255,0.15);
  padding: 10px 14px;
  border-radius: 10px;
  font-weight: bold;
}

button {
  background: #38bdf8;
  color: #082f49;
  border: none;
  padding: 15px 28px;
  border-radius: 12px;
  font-size: 17px;
  font-weight: bold;
  cursor: pointer;
}

.response-box {
  margin-top: 25px;
  background: rgba(15, 23, 42, 0.75);
  border-radius: 12px;
  padding: 18px;
  color: #e0f2fe;
  min-height: 60px;
}

.loader {
  margin: 25px auto 0;
  width: 35px;
  height: 35px;
  border: 4px solid rgba(255,255,255,0.3);
  border-top: 4px solid #38bdf8;
  border-radius: 50%;
  animation: spin 1s linear infinite;
}

.hidden {
  display: none;
}

.success {
  color: #86efac;
}

.error {
  color: #fca5a5;
}

footer {
  text-align: center;
  color: #bfdbfe;
  font-size: 14px;
}

@keyframes spin {
  to {
    transform: rotate(360deg);
  }
}
EOF

cat > /var/www/html/script.js <<'EOF'
document.getElementById("loginButton").addEventListener("click", function () {
  const backendURL = "/api/login";

  const responseBox = document.getElementById("response");
  const loader = document.getElementById("loader");
  const button = document.getElementById("loginButton");

  responseBox.className = "response-box";
  responseBox.innerText = "Connecting to backend API...";
  loader.classList.remove("hidden");
  button.disabled = true;

  fetch(backendURL)
    .then(response => {
      if (!response.ok) {
        throw new Error("HTTP Status: " + response.status);
      }
      return response.json();
    })
    .then(data => {
      loader.classList.add("hidden");
      button.disabled = false;

      if (data.status === "success" && data.data) {
        responseBox.classList.add("success");
        responseBox.innerHTML = `
          <strong>Backend Connected Successfully</strong><br><br>\
          <strong>User ID:</strong> $${data.data.id}<br>
          <strong>Username:</strong> $${data.data.username}<br>
          <strong>Email:</strong> $${data.data.email}
        `;
      } else {
        responseBox.classList.add("error");
        responseBox.innerText = "Backend connected, but no user data found.";
      }
    })
    .catch(error => {
      loader.classList.add("hidden");
      button.disabled = false;
      responseBox.classList.add("error");
      responseBox.innerHTML = `<strong>Failed to connect to backend API.</strong><br><br>$${error.message}`;
    });
});
EOF

cat > /etc/httpd/conf.d/app-proxy.conf <<EOF
ProxyPass "/api/" "http://${internal_alb_dns}/"
ProxyPassReverse "/api/" "http://${internal_alb_dns}/"
EOF

systemctl enable httpd
systemctl restart httpd