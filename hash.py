import bcrypt
h = bcrypt.hashpw(b'password123', bcrypt.gensalt()).decode()
print(h)
