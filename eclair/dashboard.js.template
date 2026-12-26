'use strict'
const $ = id => document.getElementById(id)
const show = (id,visible) => { $(id).hidden = !visible }
const text = (id,value) => { $(id).textContent = value }
const fmt = n => Number(n).toLocaleString('en-US',{maximumFractionDigits:3})
const sats = n => fmt(n)+' sat'
const when = t => new Date(t*1000).toLocaleString(undefined,{dateStyle:'medium',timeStyle:'short'})
const smallKey = k => k.substring(0,8)+'…'+k.slice(-6)
const add = (parent,tag,cls='',label='') => {
  const x = document.createElement(tag)
  x.className = cls
  x.textContent = label
  parent.append(x)
  return x
}
const pages = {overview:'Overview', payments:'Payments', connections:'Channels & peers', system:'Setup & backups'}
const messages = {
  checked:['Bitcoin Node is ready','In Umbrel, open Eclair settings and set ECLAIR_NETWORK to match the connected node. Read the backup guide before funding your node.'],
  starting:['Starting Eclair','Waiting for the local node process. The dashboard will update automatically.'],
  download:['Verifying the Eclair distribution','Downloading the official archive from ACINQ. It will be checked against its signed SHA-256 digest before running.'],
  distribution_error:['Eclair could not be loaded','Check the internet connection, available storage and the node container log. A file that fails verification will not run.'],
  provision:['Preparing your wallet','Eclair is verifying the local signer and its watch-only descriptors in Bitcoin Core.'],
  initializing:['Opening your node','Waiting for the channel database, Bitcoin event streams and local API.'],
  waiting:['Waiting for Bitcoin Node','Check that Bitcoin Node is running, then verify the app connection in Umbrel.'],
  warming_up:['Bitcoin Core is starting','The node is loading its chain state. Eclair will retry automatically.'],
  interrupted:['Connection interrupted','The node or its Bitcoin backend is unavailable. Check the node log if this persists.'],
  stale:['No recent update','Status data has expired. Check the node container in Umbrel. Balances stay hidden until fresh data arrives.'],
  unavailable:['Dashboard unavailable','Check your Umbrel session or reconnect to your local network.'],
  network:['Network mismatch','Choose the original Bitcoin node and network used with these keys. Do not delete the data directory or switch an active wallet to another network.'],
  unsupported:['Unsupported network','Choose a compatible Bitcoin Core backend. This build recognizes mainnet, signet, testnet4 and regtest.'],
  core:['Bitcoin Core 32 required','Check the provider and version in Bitcoin Node settings. Use a current Bitcoin Core 32.x release, such as 32.1.'],
  pruned:['Pruning is enabled','Eclair requires the complete blockchain. Disabling pruning may require a full download. No Bitcoin settings were changed.'],
  zmq:['Bitcoin events unavailable','Check the hashblock and rawtx ZeroMQ publishers on the connected Bitcoin Node.'],
  txindex:['Transaction index missing','Enable transaction indexing on a full Bitcoin node and wait for the index to finish.'],
  indexing:['Building the transaction index','Eclair will retry as Bitcoin Core indexes older blocks.'],
  sync:['Waiting for Bitcoin to sync','Let Bitcoin Node finish downloading and validating the chain.'],
  lag:['Eclair is behind Bitcoin Core','Check the block event stream and the Eclair log before using the node.'],
  tor:['Missing Tor proxy','Check the connection to Bitcoin Node. Outbound Lightning peers require its Tor proxy outside regtest.'],
  authentication:['Access denied','Verify the selected Bitcoin Node connection in Umbrel. Keep RPC credentials out of support messages.'],
  wallet_disabled:['Wallet support unavailable','The Bitcoin Core wallet RPC must be enabled for Eclair to track its own outputs.'],
  identity:['Incomplete node identity','A required file is missing or has changed. Check the original data volume and backups. New keys will not be generated.'],
  restore:['Recovery check required','The local installation marker or channel state is missing. Keep this node stopped. Verify the latest channel state and ensure no other copy is running.'],
  collision:['A wallet already uses this name','The existing Bitcoin wallet was left untouched. Reconnect the matching Eclair data or use a clean test system.'],
  wrong_wallet:['Wallet does not match','Bitcoin Core did not return the exact watch-only descriptors belonging to this signer. Check the original backend and backups.'],
  missing_wallet:['Watch-only wallet missing','Restore the matching wallet or reconnect the original backend. Eclair will not create a replacement.'],
  descriptor_error:['Descriptor import incomplete','Inspect the Bitcoin Core wallet before continuing. Do not reset the local signer.'],
  rescan:['Scanning the wallet','Bitcoin Core is looking for transactions. This may take a while.'],
  storage:['Storage unavailable','Check permissions and space on the Eclair data volume. Keep the existing keys intact.'],
  configuration:['Review your configuration','Check the Eclair data directory and Bitcoin Node settings before retrying.']
}
let panel='overview', data={phase:'starting'}, busy=false, noticeTimer
function keyButton(button,key) {
  button.textContent=smallKey(key)
  button.title='Copy '+key
  button.setAttribute('aria-label','Copy public key '+key)
  button.onclick=async ()=>{
    try {
      await navigator.clipboard.writeText(key)
      text('toast','Public key copied')
      show('toast',true)
      clearTimeout(noticeTimer)
      noticeTimer=setTimeout(()=>show('toast',false),2000)
    } catch { window.prompt('Copy this public key',key) }
  }
}
function drawChecks(d) {
  const list=$('tests')
  list.replaceChildren()
  const v=d.version
  text('core-version',v?'Core '+Math.floor(v/10000)+'.'+Math.floor(v/100)%100:'Checking')
  const rows=[['core','Bitcoin Core 32 or later'],['full','Full blockchain without pruning'],['synced','Chain synchronization'],['index','Transaction index'],['blocks','Block notifications'],['tx','Transaction notifications'],['walletSupport','Wallet support']]
  for(const [name,label] of rows){
    const row=add(list,'li')
    add(row,'span','',label)
    const value=(name==='walletSupport' && d.phase==='wallet_disabled')?false:d[name]
    add(row,'span',value===true?'good':value===false?'warn':'neutral',value===true?'Ready':value===false?'Check':'Waiting')
  }
}
function drawConnections(node,connected) {
  const channels=node?.channels || [], peers=node?.peers || []
  text('routes-count',String(channels.length))
  text('peers-count',String(peers.length))
  $('peers').replaceChildren()
  $('routes').replaceChildren()
  if(!channels.length) add($('routes'),'div','empty',node?'No channel balances yet. A channel will appear here once Eclair reports its liquidity.':'Start the node to see channel liquidity.')
  if(!peers.length) add($('peers'),'div','empty',node?'Connect to a Lightning peer before opening a channel.':'Waiting for the node to report peers.')
  for(const c of channels) {
    const row=add($('routes'),'div','item route')
    const line=add(row,'div','labels')
    keyButton(add(line,'button','copy'),c.peer)
    const active=c.active && connected.has(c.peer)
    const state=c.state==='NORMAL'?(active?'Active':'Inactive'):c.state.replaceAll('_',' ').toLowerCase()
    add(line,'span',active?'good':'neutral',(c.state==='NORMAL'?(c.public?'Public':'Private')+' · ':'')+state)
    const bar=add(row,'progress','meter')
    bar.setAttribute('aria-label','Share available to send')
    bar.max=Math.max(1,c.sendMsat+c.receiveMsat)
    bar.value=c.sendMsat
    bar.hidden=bar.max===1 && c.sendMsat+c.receiveMsat===0
    const details=add(row,'div','values')
    add(details,'span','','Send '+sats(c.sendMsat/1000))
    add(details,'span','','Receive '+sats(c.receiveMsat/1000))
    const actions=add(row,'div','bar')
    copyButton(actions,c.id,'Channel ID')
    if(c.capacity) add(actions,'span','neutral',sats(c.capacity))
    if(c.state==='NORMAL' && connected.has(c.peer) && data.phase==='online') {
      const fees=add(actions,'button','mini',c.base+' msat + '+c.ppm+' ppm · Edit fees')
      fees.onclick=()=>edit('fees',{peer:c.peer,base:c.base,ppm:c.ppm})
      const close=add(actions,'button','mini warn','Close channel')
      close.onclick=()=>edit('close',{channel:c.id})
    }
  }
  for(const p of peers) {
    const row=add($('peers'),'div','item')
    keyButton(add(row,'button','copy'),p.id)
    add(row,'span','neutral',p.channels+(p.channels===1?' channel':' channels'))
    add(row,'span',p.state==='CONNECTED'?'good':'neutral',p.state.charAt(0)+p.state.slice(1).toLowerCase())
  }
}
function render(){
  const d=data, node=d.node
  const ok=d.phase==='online', checked=d.phase==='checked'
  const inProgress=['download','starting','initializing','provision','indexing','sync','warming_up','rescan','waiting'].includes(d.phase)
  text('signal',ok?'Online':checked?'Check only':inProgress?'Preparing':'Check node')
  $('signal').className='signal'+(ok||checked?' good':'')
  text('chain',d.network || 'Eclair')
  text('page-title',pages[panel])
  text('subtitle',panel==='system'?'Check your Bitcoin backend and recovery files.':panel==='connections'?'Manage channel liquidity, routing fees and peer connections.':panel==='payments'?'Send and receive Lightning payments with BOLT11 invoices.':node?'Monitor your Lightning node and on-chain funds.':checked?'Review the connection before starting your node.':'Eclair will retry the connection automatically.')
  for(const key of Object.keys(pages))show(key,panel===key)
  show('message',!ok)
  if(!ok) {
    const [title,body]=messages[d.phase] || ['Bitcoin RPC check failed','Check Bitcoin Node, its wallet support and the Eclair container log.']
    text('message-title',title)
    text('message-body',body)
    $('message').classList.toggle('issue',!checked && !inProgress)
  }
  show('checks',panel==='system' || (!node && panel==='overview'))
  if(panel==='system') $('system-checks').append($('checks'))
  else $('overview').append($('checks'))
  if(!$('checks').hidden) drawChecks(d)
  show('metrics',Boolean(node))
  text('wallet',d.watchOnly?'Watch-only · Verified':'Not verified')
  text('backup',node?.snapshot?when(node.snapshot):'No snapshot reported')
  text('stamp',d.time?'Updated '+new Date(d.time*1000).toLocaleTimeString():'Waiting for node')
  const connected=new Set((node?.peers||[]).filter(p=>p.state==='CONNECTED').map(p=>p.id))
  if(node) {
    const active=node.channels.filter(c=>c.active && connected.has(c.peer))
    text('send',fmt(active.reduce((sum,c)=>sum+c.sendMsat,0)/1000))
    text('receive',sats(active.reduce((sum,c)=>sum+c.receiveMsat,0)/1000))
    text('balance',sats(node.confirmed))
    text('pending',sats(node.pending))
    text('active',active.length+' / '+node.channels.length)
    text('connected',connected.size+' / '+node.peers.length)
    text('alias',node.alias)
    keyButton($('pubkey'),node.id)
    text('port',d.port+' TCP')
    text('coreHeight',fmt(d.height))
    text('height',fmt(node.height))
  }
  if(panel==='connections') drawConnections(node,connected)
  if(panel==='payments') drawHistory(node?.activity)
  $('newchannel').disabled=!ok || !connected.size
  for(const el of document.querySelectorAll('#pay button,#invoice button,#newpeer,#deposit'))el.disabled=!ok || working
}
async function refresh(){
  if(busy)return
  busy=true
  $('refresh').disabled=true
  try {
    const res=await fetch('/status.json',{cache:'no-store',signal:AbortSignal.timeout(6000)})
    if(!res.ok)throw Error()
    data=await res.json()
  } catch { data={phase:'unavailable'} }
  finally { busy=false; $('refresh').disabled=false }
  render()
}
for(const button of document.querySelectorAll('nav button')){
  button.addEventListener('click',()=>{
    document.querySelector('nav [aria-current]')?.removeAttribute('aria-current')
    button.setAttribute('aria-current','page')
    panel=button.dataset.panel
    render()
  })
}
$('refresh').onclick=refresh
document.addEventListener('visibilitychange',()=>{if(!document.hidden)refresh()})
setInterval(()=>{if(!document.hidden)refresh()},10000)

const modal=$('modal')
const titles={pay:'Send payment',connect:'Connect peer',open:'Open channel',close:'Close channel',fees:'Update relay fees'}
const cautions={
  pay:'Lightning payments cannot be reversed. Verify the destination and fee limit.',
  connect:'Only connect to a peer you intended to reach.',
  open:'This commits funds to a channel and incurs an on-chain fee.',
  close:'This will stop routing through this channel and request on-chain settlement.',
  fees:'This fee policy applies to every channel with the same peer.'
}
let working=false, review=null, pollTimer
function copyButton(parent,value,label){
  const button=add(parent,'button','copy',label)
  button.title=value
  button.onclick=async()=>{
    try {
      await navigator.clipboard.writeText(value)
      button.textContent='Copied'
      setTimeout(()=>button.textContent=label,1500)
    } catch {window.prompt('Copy',value)}
  }
}
function drawHistory(activity){
  const history=$('history')
  history.replaceChildren()
  if(!activity?.length)return add(history,'div','empty',activity?'Your settled payments will appear here.':'Payment history unavailable.')
  for(const p of [...activity].sort((a,b)=>b.time-a.time).slice(0,20)){
    const row=add(history,'div','item')
    const sent=p.direction==='Sent'
    add(row,'span',sent?'out':'good',sent?'Sent':'Received')
    add(row,'span','neutral',when(p.time))
    copyButton(row,p.hash,smallKey(p.hash))
    add(row,'span','neutral',sent?sats(p.fee/1000)+' fee':'')
    add(row,'strong','',sats(p.msat/1000))
  }
}
function clearDialog(){
  clearInterval(pollTimer)
  review=null
  $('auth').reset()
  for(const form of modal.querySelectorAll('form')) form.hidden=true
  $('content').replaceChildren()
  text('feedback','')
}
function dialog(title){
  clearDialog()
  text('modal-heading',title)
  if(!modal.open)modal.showModal()
  modal.scrollTop=0
}
function edit(id,values={}){
  dialog(titles[id])
  const form=$(id)
  form.reset()
  if(id==='open') {
    const select=form.elements.peer
    select.replaceChildren()
    for(const peer of data.node.peers.filter(p=>p.state==='CONNECTED')) select.add(new Option(smallKey(peer.id),peer.id))
  }
  for(const [key,value] of Object.entries(values))form.elements[key].value=value
  form.hidden=false
  form.querySelector('input:not([type=hidden]),select').focus()
}
async function request(payload){
  const response=await fetch('/control',{method:'POST',headers:{'Content-Type':'application/json','X-Eclair':'1'},
    body:JSON.stringify(payload),cache:'no-store',redirect:'error',signal:AbortSignal.timeout(90000)})
  if(!response.headers.get('Content-Type')?.startsWith('application/json'))throw Error()
  return response.json()
}
function displayCode(result,invoice){
  dialog(invoice?'Lightning invoice':'Fund your on-chain wallet')
  const box=$('content')
  if(invoice)add(box,'p','center good',sats(result.amount)+' · '+result.description)
  const status=add(box,'p','center',invoice?'Awaiting payment · expires '+when(result.until):'Only send bitcoin on '+data.network+' after backing up your keys.')
  try {
    const qr=qrcode(0,'M')
    qr.addData(result.value.toUpperCase(),'Alphanumeric')
    qr.make()
    const canvas=add(box,'canvas','qr')
    const n=qr.getModuleCount()
    canvas.width=canvas.height=(n+8)*5
    const ctx=canvas.getContext('2d')
    ctx.fillStyle='#fff'
    ctx.fillRect(0,0,canvas.width,canvas.height)
    ctx.fillStyle='#06101b'
    for(let i=0;i<n;++i)for(let j=0;j<n;++j)if(qr.isDark(i,j))ctx.fillRect(5*(j+4),5*(i+4),5,5)
  } catch {add(box,'p','warn','Use the text below. This code could not be displayed.')}
  const area=add(box,'textarea','code')
  area.readOnly=true
  area.rows=invoice?3:2
  area.value=result.value
  area.setAttribute('aria-label',invoice?'Lightning invoice':'On-chain address')
  copyButton(box,result.value,invoice?'Copy invoice':'Copy address')
  if(invoice) {
    let polling=false
    pollTimer=setInterval(async()=>{
      if(polling || document.hidden)return
      polling=true
      try {
        const info=await request({op:'received',hash:result.hash})
        if(!status.isConnected)return
        if(info.state==='received'){
          status.textContent='Payment received · '+sats(info.msat/1000)
          status.className='center good'
          clearInterval(pollTimer)
          refresh()
        } else if(info.state==='expired' || Date.now()>result.until*1000){
          status.textContent='Invoice expired'
          clearInterval(pollTimer)
        } else if(info.error)status.textContent=info.error
        else status.textContent='Awaiting payment · expires '+when(result.until)
      } catch {status.textContent='Waiting for connection…'}
      finally {polling=false}
    },3500)
  }
}
async function perform(id,payload){
  if(working)return
  working=true
  const approval=id==='auth'?review:null
  if(approval)payload={op:'confirm',token:approval.token,password:payload.password}
  else if(id==='invoice'||id==='address')payload.op=id
  else payload={...payload,op:'preview',action:id}
  dialog(approval?'Submitting request':'Preparing request')
  $('cancel').disabled=true
  text('feedback',approval?'Waiting for Eclair. Keep this window open.':'Checking with the node…')
  try {
    const result=await request(payload)
    if(result.error) {
      dialog(approval?'Check your request':'Review required')
      add($('content'),'p','warn',result.error)
    } else if(approval) {
      dialog('Request accepted')
      add($('content'),'p','good',result.message)
      if(approval.id==='pay')$('pay').reset()
    } else if(result.value) displayCode({...result,amount:payload.amount,description:payload.description},id==='invoice')
    else {
      dialog('Review · '+titles[id])
      review={id,token:result.token}
      const list=add($('content'),'dl')
      for(const [label,value] of Object.entries(result.details)){
        const row=add(list,'div')
        add(row,'dt','',label)
        add(row,'dd','',value)
      }
      add($('content'),'p','warn',cautions[id])
      text('approve',titles[id])
      show('auth',true)
      $('auth').elements.password.focus({preventScroll:true})
    }
  } catch {
    dialog('Connection interrupted')
    add($('content'),'p','warn','Check your node and payment history before retrying. The request may have been accepted.')
  } finally {
    working=false
    $('cancel').disabled=false
    refresh()
  }
}
for(const id of ['pay','invoice','auth','open','close','fees','connect']){
  $(id).onsubmit=event=>{
    event.preventDefault()
    const values=Object.fromEntries(new FormData($(id)))
    for(const el of $(id).querySelectorAll('[type=checkbox]'))values[el.name]=el.checked
    perform(id,values)
  }
}
$('newchannel').onclick=()=>edit('open')
$('newpeer').onclick=()=>edit('connect')
$('deposit').onclick=()=>perform('address',{})
$('cancel').onclick=()=>modal.close()
modal.addEventListener('cancel',e=>{if(working)e.preventDefault()})
modal.addEventListener('close',clearDialog)
refresh()
