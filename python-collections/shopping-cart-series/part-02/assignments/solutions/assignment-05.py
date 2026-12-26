class Product:
    def __init__(self,price):
        self.price=price
    def discounted(self,percent):
        return self.price*(100-percent)/100
p=Product(int(input()))
print(f"{p.discounted(int(input())):.2f}")
