'use strict';
(() => {
 const products={M01:['Milk',30],B01:['Bread',40],T01:['Butter',55],E01:['Eggs',60]},cart={};
 const byId=x=>document.getElementById(x), make=(tag,txt)=>{const el=document.createElement(tag);el.textContent=txt;return el};
 function render(){
  const cat=byId('catalogue-demo'), list=byId('cart-demo');cat.replaceChildren();list.replaceChildren();let total=0;
  for(const [code,[name,price]] of Object.entries(products)){
   let a=make('article','');a.append(make('h3',name+' · ₹'+price),make('p',code));let b=make('button','Add 1');b.onclick=()=>{cart[code]=(cart[code]||0)+1;render()};a.append(b);cat.append(a);
  }
  for(const [code,qty] of Object.entries(cart)){
   let [name,p]=products[code];total+=p*qty;let row=make('p',name+' × '+qty+' = ₹'+p*qty+' ');
   let minus=make('button','Remove 1');minus.onclick=()=>{if(--cart[code]===0)delete cart[code];render()};row.append(minus);list.append(row);
  }
  if(!Object.keys(cart).length) list.append(make('p','Cart is empty.'));
  byId('total-demo').textContent='Total: ₹'+total;byId('cart-model-demo').textContent=JSON.stringify(cart,null,2)
 } render();
})();
