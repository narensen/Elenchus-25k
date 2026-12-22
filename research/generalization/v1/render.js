const katex=require('katex'), fs=require('fs')
for (const line of fs.readFileSync(0,'utf8').trim().split('\n')) {
  const r=JSON.parse(line)
  const spans=[...(r.question+' '+r.solution).matchAll(/\\\((.*?)\\\)/gs)]
  const errors=[]
  for(const [,tex] of spans){
    try{katex.renderToString(tex,{throwOnError:true,strict:'error',trust:false})}
    catch(e){errors.push(e.message)}
  }
  console.log(JSON.stringify({id:r.id,count:spans.length,errors}))
}
