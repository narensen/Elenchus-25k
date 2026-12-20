const katex=require('katex'),fs=require('fs')
const load=f=>fs.readFileSync((process.argv[3] || 'dataset/release4')+'/'+f+'.jsonl','utf8').trim().split('\n').filter(Boolean).map(JSON.parse)
const split=process.argv[2] || 'train'
if (!['train','pending'].includes(split)) throw Error('Unknown split')
const meta=load(split+'.manifest')
let count=0,errors=0
load(split).forEach(({messages},i)=>{
 if(meta[i].angle<6)return
 for(const m of messages.slice(1)) for(const math of m.content.split('$').filter((_,j)=>j%2)){
 count++
 try{katex.renderToString(math,{throwOnError:true,strict:'ignore',trust:false})}
 catch(e){errors++;console.log(meta[i].id,meta[i].angle,e.message.slice(0,110))}
 }
})
console.log({count,errors})
process.exitCode=errors?1:0
