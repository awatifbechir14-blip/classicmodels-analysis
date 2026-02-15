from python_module.db import fetch_all

# Requête simple
result = fetch_all("SELECT COUNT(*) AS total FROM customers")
print("Nb customers =", result[0][0])

# Requête paramétrée
result = fetch_all(
    "SELECT customerName FROM customers WHERE customerNumber = :id",
    {"id": 103}
)

print("Client 103 =", result[0][0])
