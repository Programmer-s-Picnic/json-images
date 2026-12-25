products={'M01':('Milk',30),'B01':('Bread',40),'T01':('Butter',55)}
p=products.get(input())
if p is None: print('Not found')
else: print(*p)
