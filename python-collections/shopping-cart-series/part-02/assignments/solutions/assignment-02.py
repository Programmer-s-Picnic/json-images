class Product:
    def __init__(self, code, name, price):
        self.code, self.name, self.price = code, name, price
    def details(self):
        return self.name + " Rs " + str(self.price)
class Catalogue:
    def __init__(self):
        self.products = {}
    def add(self, p):
        if p.code in self.products:
            return False
        self.products[p.code] = p
        return True
    def find(self, code):
        return self.products.get(code)
cat = Catalogue()
cat.add(Product("M01","Milk",30))
cat.add(Product("B01","Bread",40))
p = cat.find(input())
print(p.name, p.price) if p else print("Not found")
