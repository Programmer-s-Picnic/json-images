cart={'M01':2,'B01':1}
code=input()
q=int(input())
if code in ('M01','B01') and q>=0:
    if q==0: cart.pop(code,None)
    else: cart[code]=q
print(cart)
