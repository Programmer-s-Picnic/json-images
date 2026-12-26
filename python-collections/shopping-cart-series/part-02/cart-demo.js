'use strict';
(() => {
 const products={M01:['Milk',30],B01:['Bread',40],T01:['Butter',55],E01:['Eggs',60]};
 const past=[['M01','B01','T01'],['M01','B01','T01'],['M01','B01','E01'],['B01','T01']];
 const carts={Anita:{},Basanti:{}};
 const byId=x=>document.getElementById(x), make=(tag,txt)=>{const el=document.createElement(tag);el.textContent=txt;return el};
 function render(){
   const customer=byId('customer-demo').value, cart=carts[customer], cat=byId('catalogue-demo'), list=byId('cart-demo');
   cat.replaceChildren();list.replaceChildren();let total=0;
   for(const [code,[name,price]] of Object.entries(products)){
     const a=make('article','');a.append(make('h3',name+' · ₹'+price),make('p',code));
     const b=make('button','Add 1');b.onclick=()=>{cart[code]=(cart[code]||0)+1;render()};a.append(b);cat.append(a);
   }
   for(const [code,qty] of Object.entries(cart)){
     const [name,price]=products[code];total+=price*qty;
     const row=make('p',name+' × '+qty+' = ₹'+price*qty+' ');const minus=make('button','Remove 1');
     minus.onclick=()=>{if(--cart[code]===0)delete cart[code];render()};row.append(minus);list.append(row);
   }
   const keys=Object.keys(cart), found=keys.length?past.filter(b=>keys.every(x=>b.includes(x))):[];
   const counts={};for(const b of found)for(const c of new Set(b))if(!cart[c])counts[c]=(counts[c]||0)+1;
   const rec=byId('recommend-demo');rec.replaceChildren();
   for(const [c,v] of Object.entries(counts).sort((a,b)=>b[1]-a[1]||a[0].localeCompare(b[0])))rec.append(make('p',products[c][0]+': '+v+' of '+found.length+' matching baskets'));
   if(!Object.keys(counts).length)rec.append(make('p','No recommendation from the sample baskets.'));
   if(!keys.length)list.append(make('p','Cart is empty.'));
   byId('total-demo').textContent=customer+' — Total: ₹'+total;
   byId('cart-model-demo').textContent=JSON.stringify({customer,items:cart,otherCustomer:carts[customer==='Anita'?'Basanti':'Anita']},null,2)
 }
 byId('customer-demo').addEventListener('change',render);render();
})();
