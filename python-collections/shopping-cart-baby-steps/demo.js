"use strict";
const catalogue = {
    M01:["Milk, 500 ml",30,"Dairy"], B01:["Bread, 400 g",40,"Bakery"],
    T01:["Butter, 100 g",55,"Dairy"], E01:["Eggs, 6 pcs",60,"Grocery"],
    R01:["Rice, 1 kg",70,"Grocery"], J01:["Jam, 200 g",85,"Grocery"],
    A01:["Apples, 1 kg",120,"Fruit"]
};
const stock = {M01:12,B01:8,T01:5,E01:6,R01:10,J01:4,A01:0};
const cart = {};
const baskets = [["M01","B01","T01"],["M01","B01","T01"],["M01","B01","E01"],["M01","E01","R01"],["B01","J01"],["R01","E01"]];
const receipts = [];
const $ = id => document.getElementById(id);
const el = (tag,text,cls) => {const x=document.createElement(tag); if(text!==undefined)x.textContent=text;if(cls)x.className=cls;return x;};
const append = (parent,tag,text,cls) => {const x=el(tag,text,cls);parent.append(x);return x;};
const button = (parent,label,handler,disabled=false) => {const b=append(parent,"button",label);b.onclick=handler;b.disabled=disabled;return b;};
const money = n => "₹"+n;
function total(){return Object.entries(cart).reduce((s,[c,q])=>s+catalogue[c][1]*q,0)}
function change(code,delta){
    const q=(cart[code]||0)+delta;
    if(q<0||q>stock[code])return;
    if(q===0)delete cart[code];else cart[code]=q;
    $("status").textContent="";
    render();
}
function suggest(){
    const selected=Object.keys(cart),counts={};
    if(!selected.length)return [];
    let matched=0;
    for(const purchase of baskets){
        const unique=new Set(purchase);
        if(selected.every(c=>unique.has(c))){
            matched++;
            for(const c of unique)
                if(!Object.hasOwn(cart,c)&&catalogue[c]&&stock[c]>0)
                    counts[c]=(counts[c]||0)+1;
        }
    }
    return Object.entries(counts).sort((a,b)=>b[1]-a[1]||a[0].localeCompare(b[0])).slice(0,3).map(([c,n])=>[c,n,matched]);
}
function complete(){
    const codes=Object.keys(cart);
    if(!codes.length||codes.some(c=>cart[c]>stock[c]||cart[c]<=0))return;
    const receipt={id:receipts.length+1,lines:codes.map(c=>[c,catalogue[c][0],catalogue[c][1],cart[c]]),total:total()};
    for(const c of codes)stock[c]-=cart[c];
    baskets.push(codes);
    receipts.push(receipt);
    for(const c of codes)delete cart[c];
    $("status").textContent="Demo order completed. No payment taken.";
    render();
}
function render(){
    $("catalogue").replaceChildren();
    for(const [code,[name,price,category]] of Object.entries(catalogue)){
        const row=append($("catalogue"),"div",undefined,"product");
        const info=append(row,"div");
        append(info,"strong",name);append(info,"small",code+" · "+category+" · "+money(price)+" · Stock "+stock[code]);
        button(row,stock[code]===0?"Unavailable":"Add",()=>change(code,1),(cart[code]||0)>=stock[code]);
    }
    $("cart").replaceChildren();
    if(!Object.keys(cart).length)append($("cart"),"p","Your basket is empty.");
    for(const [code,q] of Object.entries(cart)){
        const row=append($("cart"),"div",undefined,"cart-line");
        const info=append(row,"div");append(info,"strong",catalogue[code][0]);append(info,"small",money(catalogue[code][1]*q));
        const controls=append(row,"div",undefined,"control");
        const minus=button(controls,"−",()=>change(code,-1));minus.setAttribute("aria-label","Remove one "+catalogue[code][0]);
        append(controls,"strong",q);
        const plus=button(controls,"+",()=>change(code,1),q>=stock[code]);plus.setAttribute("aria-label","Add one "+catalogue[code][0]);
    }
    $("total").textContent=money(total());
    $("recommendations").replaceChildren();
    const list=suggest();
    if(!list.length)append($("recommendations"),"p",Object.keys(cart).length?"No matching evidence for an additional product.":"Add milk and bread to see historical patterns.","muted");
    for(const [code,n,m] of list){
        const row=append($("recommendations"),"div",undefined,"suggestion");
        const info=append(row,"div");append(info,"strong",catalogue[code][0]);append(info,"small",n+"/"+m+" matching baskets · "+money(catalogue[code][1]));
        button(row,"Add",()=>change(code,1));
    }
    $("checkout").disabled=!Object.keys(cart).length;
    $("receipt").replaceChildren();
    for(const receipt of receipts.slice().reverse()){
        const detail=append($("receipt"),"details");
        append(detail,"summary","Order #"+receipt.id+" — "+money(receipt.total));
        for(const [c,n,p,q] of receipt.lines)append(detail,"p",q+" × "+n+" = "+money(p*q));
    }
    $("cart-data").textContent=JSON.stringify(cart,null,2);
    $("stock-data").textContent=JSON.stringify(stock,null,2);
    $("set-data").textContent=Object.keys(cart).length?"{"+Object.keys(cart).map(c=>JSON.stringify(c)).join(", ")+"}":"set()";
    $("history-data").textContent="Historical examples and completed orders:\n["+baskets.map(x=>"("+x.map(c=>JSON.stringify(c)).join(", ")+(x.length===1?",":"")+")").join(",\n ")+"]";
}
$("checkout").onclick=()=>{if(confirm("Complete a simulated order? No real payment will be taken."))complete();};
render();
const steps=[
 ["01_first_shopping_list.py","Start with three names","Why make three separate variables when one list will do?"],
 ["02_growing_shopping_list.py","Accept any number of items","Add names one at a time and stop with done."],
 ["03_counting_quantities.py","Count units and unique products","Three milk packets are three units but just one unique product."],
 ["04_product_tuples.py","Give every product a fixed record","Store its code, name, price and category in a tuple."],
 ["05_dictionary_catalogue.py","Look up a product by code","A dictionary links each SKU to a product tuple and price."],
 ["06_quantity_dictionary.py","Manage quantities","Repeated additions update one dictionary entry. Remove zero quantities."],
 ["07_inventory_and_sets.py","Check stock","Separate presence from sufficient quantity; use sets for uniqueness."],
 ["08_checkout_and_history.py","Checkout and preserve history","Validate the entire order before deducting stock. Save a receipt snapshot."],
 ["09_learn_from_baskets.py","Discover product recommendations","Find historical baskets containing the current selection and rank additions."]
];
for(const [i,[file,title,description]] of steps.entries()){
    const row=append($("step-list"),"article",undefined,"step");append(row,"b","Step "+(i+1));append(row,"h3",title);append(row,"p",description);
    const a=append(row,"a","Download Python program");a.href="steps/"+file;a.download="";
    const detail=append(row,"details");append(detail,"summary","Reveal the code after predicting its result");const pre=append(detail,"pre","Open to load.");
    detail.ontoggle=async()=>{if(!detail.open||detail.dataset.loaded)return;try{const r=await fetch("steps/"+file);if(!r.ok)throw Error();pre.textContent=await r.text();detail.dataset.loaded="true"}catch{pre.textContent="Could not load the code. Use the download link."}};
}
const finalStep=append($("step-list"),"article",undefined,"step");append(finalStep,"b","Step 10");append(finalStep,"h3","Put everything together");append(finalStep,"p","Run the complete menu-driven Python application, simulate an order, and inspect the recommendation before and after checkout.");const finalDownload=append(finalStep,"a","Download final Python program");finalDownload.href="shopping_cart.py";finalDownload.download="";
