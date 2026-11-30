// 仅连接专用临时浏览器，所有外部 HTTPS 请求均被拦截。
const tabs = await (await fetch('http://127.0.0.1:9338/json/list')).json();
const socket = new WebSocket(tabs.find(tab => tab.type === 'page').webSocketDebuggerUrl);
await new Promise(resolve => socket.addEventListener('open', resolve, {once:true}));
let sequence = 0;
const pending = new Map();
export const events = [];
socket.addEventListener('message', event => {
  const message = JSON.parse(event.data);
  if(message.id) {
    const request=pending.get(message.id);
    pending.delete(message.id);
    if(message.error) request.reject(new Error(JSON.stringify(message.error)));
    else request.resolve(message.result);
  } else {
    events.push(message);
    if(message.method==='Fetch.requestPaused') {
      send('Fetch.failRequest',{requestId:message.params.requestId,errorReason:'BlockedByClient'});
    }
  }
});
export function send(method,params={}) {
  return new Promise((resolve,reject)=> {
    const id=++sequence;pending.set(id,{resolve,reject});
    socket.send(JSON.stringify({id,method,params}));
  });
}
export async function evaluate(expression) {
  const result=await send('Runtime.evaluate',{expression,returnByValue:true,awaitPromise:true});
  if(result.exceptionDetails) throw new Error(JSON.stringify(result.exceptionDetails));
  return result.result.value;
}
export async function load(route='/',width=390,height=844,insets=[47,0,34,0]) {
  await send('Emulation.setDeviceMetricsOverride',{width,height,deviceScaleFactor:2,mobile:true});
  await send('Page.navigate',{url:'about:blank'});
  await send('Page.navigate',{url:'http://127.0.0.1:18766/index.html#'+route});
  await new Promise(resolve=>setTimeout(resolve,450));
  for(let attempt=0;attempt<60;attempt++) {
    if(await evaluate('!!document.querySelector(".app-page")')) break;
    await new Promise(resolve=>setTimeout(resolve,50));
  }
  await evaluate(`(() => {
    ['top','right','bottom','left'].forEach((side,index)=>document.documentElement.style.setProperty('--native-safe-'+side,${JSON.stringify(insets)}[index]+'px'));
    return new Promise(resolve=>requestAnimationFrame(()=>requestAnimationFrame(resolve)));
  })()`);
}
export async function close() {socket.close();}
await send('Page.enable');await send('Runtime.enable');await send('Network.enable');await send('Log.enable');await send('Network.setCacheDisabled',{cacheDisabled:true});
await send('Fetch.enable',{patterns:[{urlPattern:'https://*',requestStage:'Request'}]});
await send('Emulation.setTouchEmulationEnabled',{enabled:true,maxTouchPoints:5});

import assert from 'node:assert/strict';
import { mkdir, writeFile } from 'node:fs/promises';
import { fileURLToPath } from 'node:url';

const output = fileURLToPath(new URL('./auth-preview/', import.meta.url));
await mkdir(output, {recursive:true});
const layouts=[];
const sizes=[
 ['small',320,568,[0,0,0,0]],
 ['SE',375,667,[0,0,0,0]],
 ['notch',390,844,[47,0,34,0]],
 ['Max',430,932,[59,0,34,0]],
 ['landscape',812,375,[0,44,21,44]],
 ['keyboard',390,480,[47,0,0,0]],
];
for(const [name,route] of [['home','/'],['login','/login'],['nickname','/register/nickname'],['privacy','/privacy'],['terms','/terms']]) {
 for(const [size,width,height,insets] of sizes) {
  await load(route,width,height,insets);
  const layout=await evaluate(`(() => {
   const page=document.querySelector('.app-page');
   const scroller=document.querySelector('.app-page__scroller');
   const button=document.querySelector('.app-page__footer .app-button');
   const rect=button?.getBoundingClientRect();
   const collage=document.querySelector('.welcome__collage');
   const portraits=Array.from(collage?.querySelectorAll('img') ?? []);
   const portraitRects=portraits.map(portrait=>portrait.getBoundingClientRect());
   const front=portraitRects[2];
   const content=scroller.getBoundingClientRect();
   const collageRect=collage?.getBoundingClientRect();
   const background=getComputedStyle(page).backgroundImage;
   return {
    hash:location.hash,
    width:document.documentElement.scrollWidth,height:document.documentElement.scrollHeight,
    page:page.getBoundingClientRect().toJSON(),
    color:getComputedStyle(document.body).color,
    background,
    canRead:scroller.clientHeight>0,
    horizontalOverflow:scroller.scrollWidth>scroller.clientWidth+1,
    button:rect?.toJSON(),
    buttonVisible:button ? document.elementFromPoint(rect.x+rect.width/2,rect.y+rect.height/2)?.closest('button')===button : true,
    buttonBackground:button?getComputedStyle(button).backgroundImage:null,
    collage:collage?{
      portraits:portraits.length,
      loaded:portraits.every(portrait=>portrait.complete&&portrait.naturalWidth>0),
      fitted:front&&collageRect.left>=content.left&&collageRect.right<=content.right&&
        collageRect.top>=content.top&&collageRect.bottom<=content.bottom&&
        front.left>=collageRect.left&&front.right<=collageRect.right&&
        front.top>=collageRect.top&&front.bottom<=collageRect.bottom,
      frontWidth:front?.width,
      frontVisible:front&&document.elementFromPoint(front.x+front.width/2,front.y+front.height/2)===portraits[2],
      stacked:front&&portraitRects.slice(0,2).every(card=>front.top>card.top&&
        front.left<card.right&&front.right>card.left&&front.top<card.bottom),
    }:null,
    heading:document.querySelector('h1')?.textContent,
   };
  })()`);
  assert.equal(layout.width,width,`${name}/${size}：外层横向溢出`);
  assert.equal(layout.height,height,`${name}/${size}：外层高度不匹配`);
  assert.equal(layout.horizontalOverflow,false,`${name}/${size}：正文横向溢出`);
  assert.ok(layout.canRead,`${name}/${size}：正文没有阅读空间`);
  assert.ok(layout.buttonVisible,`${name}/${size}：底部按钮被遮挡`);
  assert.equal(layout.color,'rgb(25, 23, 14)');
  assert.ok(layout.background.includes('sulijoy-coastal-background.png'));
  if(layout.button) {
   assert.ok(layout.button.height>=44);
   assert.ok(layout.button.bottom<=height-insets[2]+1);
   assert.ok(layout.buttonBackground.includes('linear-gradient'));
  }
  if(name==='home') {
   assert.equal(layout.collage?.portraits,3);
   assert.ok(layout.collage.loaded&&layout.collage.fitted&&layout.collage.stacked&&layout.collage.frontVisible,
     `${name}/${size}：三张人物卡片需完整显示并保持叠放`);
   assert.ok(layout.collage.frontWidth>=100, `${name}/${size}：主图过小`);
  }
  if(name==='privacy'||name==='terms') {
   assert.equal(layout.hash,'#'+route);
   const policy=await evaluate(`(() => {
    const text=document.querySelector('.legal-document').innerText;
    const scroller=document.querySelector('.app-page__scroller');
    scroller.scrollTop=scroller.scrollHeight;
    const contact=document.querySelector('.legal-contact').getBoundingClientRect();
    return {text,sections:document.querySelectorAll('.legal-document section').length,contactVisible:contact.bottom<=scroller.getBoundingClientRect().bottom+1,outer:scrollY};
   })()`);
   assert.ok(policy.text.includes('SuliJoy'));
   assert.ok(policy.text.includes('November 26, 2026'));
   assert.equal(policy.sections,name==='privacy'?6:9);
   assert.ok(policy.contactVisible);
   assert.equal(policy.outer,0);
   assert.ok(!policy.text.includes('simulated'));
   assert.ok(!policy.text.includes('No  Backend'));
   if(name==='privacy') assert.ok(policy.text.includes('Amazon Web Services (AWS)'));
   else assert.ok(policy.text.includes('Reports, Blocking & Moderation')&&policy.text.includes('AI Style Assistant'));
  }
  layouts.push({name,size,...layout});
  if(size==='notch'||(size==='landscape'&&['home','login'].includes(name))) {
   if(name==='privacy'||name==='terms') await evaluate(`document.querySelector('.app-page__scroller').scrollTop=0`);
   const screenshot=await send('Page.captureScreenshot',{format:'png'});
   await writeFile(output+`sulijoy-auth-${name}${size==='notch'?'':'-landscape'}.png`,Buffer.from(screenshot.data,'base64'));
  }
 }
}

// 沿用现有按钮和路由，检查外观修改没有阻断注册、登录或协议入口。
await load('/');
await evaluate(`Array.from(document.querySelectorAll('.legal-links button')).find(button=>button.textContent==='Terms of Service').click()`);
await new Promise(resolve=>setTimeout(resolve,400));
assert.equal(await evaluate('location.hash'),'#/terms');
await evaluate(`document.querySelector('.back-button').click()`);
await new Promise(resolve=>setTimeout(resolve,400));
assert.equal(await evaluate('location.hash'),'#/');
await evaluate(`Array.from(document.querySelectorAll('.legal-links button')).find(button=>button.textContent==='Privacy Policy').click()`);
await new Promise(resolve=>setTimeout(resolve,400));
assert.equal(await evaluate('location.hash'),'#/privacy');
await load('/');
await evaluate(`document.querySelector('.app-button').click()`);
await new Promise(resolve=>setTimeout(resolve,400));
assert.equal(await evaluate('location.hash'),'#/register/nickname');
await load('/');
await evaluate(`document.querySelector('.app-button--secondary').click()`);
await new Promise(resolve=>setTimeout(resolve,400));
assert.equal(await evaluate('location.hash'),'#/login');

// 只在本地编辑测试值，不点击提交，不向真实服务发送任何账号信息。
const form=await evaluate(`(() => {
 const inputs=Array.from(document.querySelectorAll('input'));
 const set=Object.getOwnPropertyDescriptor(HTMLInputElement.prototype,'value').set;
 for(const [index,input] of inputs.entries()) {
  set.call(input,index===0?'coastal.qa@example.test':'Coastal123!');
  input.dispatchEvent(new Event('input',{bubbles:true}));
 }
 inputs[1].focus();inputs[1].setSelectionRange(0,4);
 return new Promise(resolve=>requestAnimationFrame(()=>resolve({
  inputs:inputs.map(input=>({value:input.value,selectable:getComputedStyle(input).userSelect})),
  enabled:!document.querySelector('.app-page__footer .app-button').disabled,
  passwordType:inputs[1].type,
 })));
})()`);
assert.ok(form.enabled);
assert.equal(form.passwordType,'password');
assert.ok(form.inputs.every(input=>input.selectable==='text'));
const toggle=await evaluate(`(() => {
 const button=document.querySelector('[aria-pressed]');
 button.click();
 return new Promise(resolve=>requestAnimationFrame(()=>resolve(document.querySelector('input[name="Password"]').type)));
})()`);
assert.equal(toggle,'text');
await send('Emulation.setDeviceMetricsOverride',{width:390,height:480,deviceScaleFactor:2,mobile:true});
await new Promise(resolve=>setTimeout(resolve,150));
const keyboard=await evaluate(`(() => {
 const button=document.querySelector('.app-page__footer .app-button');
 const scroller=document.querySelector('.app-page__scroller');
 const rect=button.getBoundingClientRect();
 return {buttonBottom:rect.bottom,viewport:innerHeight,scrollerHeight:scroller.clientHeight};
})()`);
assert.ok(keyboard.buttonBottom<=keyboard.viewport);
assert.ok(keyboard.scrollerHeight>0);

const exceptions=events.filter(event=>event.method==='Runtime.exceptionThrown');
const failedRequests=events.filter(event=>event.method==='Network.loadingFailed');
const blockedExternal=events.filter(event=>event.method==='Fetch.requestPaused');
assert.deepEqual(exceptions,[]);
assert.deepEqual(failedRequests,[]);
assert.deepEqual(blockedExternal,[]);
await writeFile(output+'sulijoy-auth-verification.json',JSON.stringify({
 passed:true,engine:'Chromium',layouts,legalLinks:'passed',signupRoute:'passed',loginRoute:'passed',
 formEditing:'passed',passwordToggle:'passed',keyboardSimulation:keyboard,
 externalRequests:blockedExternal.length,scriptErrors:exceptions.length,
 limits:'使用模拟安全区和视口高度检查；未提交真实认证、未调用相机或 AWS 采集，实际 WKWebView 与 iPhone 键盘需接入后验证。'
},null,2));
console.log(`通过 ${layouts.length} 组页面尺寸、双协议路由与全文滚动、注册登录入口、输入编辑及密码显隐、键盘视口模拟；无外部请求或脚本错误。`);
await close();
