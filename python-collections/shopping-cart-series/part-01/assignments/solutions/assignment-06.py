past=[]
for i in range(int(input())): past.append(tuple(input().split()))
a,b,c=input().split()
count=0
for basket in past:
    if a in basket and b in basket and c in basket: count+=1
print(count)
