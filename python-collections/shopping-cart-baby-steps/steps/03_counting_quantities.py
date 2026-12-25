# Step 3: repeated items are meaningful. Count them before billing.
cart = ["Milk", "Bread", "Milk", "Butter", "Milk"]

print("Units:", len(cart))
print("Different products:", len(set(cart)))

# A set is for distinct names, not for replacing the cart.
for item in sorted(set(cart)):
    print(item, "x", cart.count(item))
