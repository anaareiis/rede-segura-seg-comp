# Aplicação servida igual em HTTP e HTTPS.
root /usr/share/nginx/html;

location / {
    index index.html;
}

# Endpoint de login "falso": só responde e define um cookie de sessão.
location = /login {
    default_type text/html;
    add_header Set-Cookie "sessao=a1b2c3d4e5f6; Path=/" always;
    return 200 "<h1>Login recebido</h1><p>Bem-vindo a intranet.</p>\n";
}
