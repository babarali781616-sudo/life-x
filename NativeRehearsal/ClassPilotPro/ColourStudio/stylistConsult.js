'use strict';
function activeChat(){return book6().chats.find(c=>c.id===S.chat);}
const promptExamples=['What should I wear to university today?','Meri white shirt ke sath kya pehnun?','گرمیوں کے لیے میری الماری سے لباس بتائیں'];
screen.chat6=()=>{
 const chat=activeChat(),chats=book6().chats.filter(c=>(c.name+' '+c.turns.map(t=>t.question+' '+t.answer).join(' ')).toLowerCase().includes(S.search.toLowerCase()));
 return heading6('Stylist conversation','Ask in English, Urdu or Roman Urdu. Follow up about a garment, the occasion or a different season.')+
 detailBlock('Conversations · '+book6().chats.length,fields(input('Search conversation history','searchChat6',S.search,'search'),select('Open conversation','openChat6',[['','New conversation'],...chats.map(c=>[c.id,c.name])],S.chat,true))+actionsRow(btn('Search','searchChats'),btn('Start new conversation','chatNew'))+(chat?fields(input('Conversation name','chatName6',chat.name,'text','maxlength="150"'))+actionsRow(btn('Rename','renameChat'),btn('Delete conversation…','deleteChat')):''),!chat)+
 panel(chat?.name||'New consultation',chat?.turns.length?chat.turns.slice(-(S.turnCount||12)).map(t=>'<div class="bubble mine" dir="auto">'+esc(t.question)+'</div><div class="bubble answer" dir="auto">'+esc(t.answer)+'</div>'+t.cards.map(id=>{const c=cardBy(id);return c?detailBlock(c.summary,recCard(c)):'';}).join('')).join('')+(chat.turns.length>(S.turnCount||12)?btn('Show earlier messages','older6'):''):actionsRow(...promptExamples.map((q,i)=>btn(q,'example6',String(i)))))+
 panel('Message',field('Your styling question','<textarea id="question6" dir="auto" maxlength="1500">'+esc(S.question)+'</textarea>')+actionsRow(select('Reply language','lang6',['Auto','English','Urdu','Roman Urdu'],S.lang,true),btn('Send locally','sendChat','','primary'),btn('Send with provider review…','sendReviewedChat')));
};
changes.lang6=v=>{S.lang=v;};changes.openChat6=v=>{S.chat=v;S.question='';S.turnCount=12;render();};
actions.older6=()=>{S.turnCount=(S.turnCount||12)+12;render();};actions.searchChats=()=>{S.search=val('searchChat6');render();};
actions.chatNew=()=>{S.chat='';S.question='';S.search='';S.turnCount=12;go('chat6');};
actions.example6=i=>{S.question=promptExamples[+i];$('question6').value=S.question;$('question6').focus();};
actions.renameChat=async()=>{const name=val('chatName6');if(!name)throw Error('Enter a conversation name.');await save6(b=>b.chats.find(c=>c.id===S.chat).name=name);};
actions.deleteChat=async()=>{if(await confirmAction('Delete this conversation?','Its messages and unreferenced recommendations will be removed from this notebook.')){await save6(b=>{b.chats=b.chats.filter(c=>c.id!==S.chat);});S.chat='';render();}};
async function sendMessage6(online){const question=val('question6');if(!question)throw Error('Enter a styling question.');await pending6('Building a local reply…',async()=>{
 const rev=model.bookRev,chat=activeChat();let prior=null;for(const turn of chat?.turns||[])prior=T.interpret(turn.question,prior,model,ix()).b;
 const q=T.interpret(question,prior,model,ix());
 const last=chat?.turns.at(-1),lastLook=last?.cards.length?cardBy(last.cards[0]):null;
 if(lastLook&&/this outfit|this look|same outfit|isi outfit|is outfit|اسی لباس|اس لباس|اسی جوڑے/i.test(question)){q.b.locks=[...new Set([...q.b.locks,...lastLook.pieces.map(p=>p.item)])];q.known=true;}
 if(S.lang!=='Auto')q.language=S.lang;q.b.day=today();
 const notebookReply=shoppingAnswer(question,model,ix(),q.language)||RadarEngine.answer(question,model,ix());
 let cards=q.known&&!notebookReply?rank6(q.b):[],review='';
 if(online&&cards.length){try{await status6();if(!S.provider?.enabled)throw Error('Provider is offline.');const ranked=await reviewWithProvider(cards,rev);cards=ranked.cards;review=ranked.note;}catch(e){review='Offline selection · '+String(e.message||e);}}
 const answer=notebookReply||T.answer(q,cards[0]||{},ix(),model)+(review?' '+review:''),id=chat?.id||rid(),name=question.slice(0,68),turn={id:rid(),language:q.language,question,answer,cards:cards.map(c=>c.id)};
 await save6(b=>{remember(b,cards);let c=b.chats.find(c=>c.id===id);if(!c){c={id,name,turns:[]};b.chats.unshift(c);}c.turns.push(turn);},{},rev);
 S.chat=id;S.question='';S.brief=q.b;if(cards.length)useResults(cards);render();$('question6').focus({preventScroll:true});
 });}
actions.sendChat=()=>sendMessage6(false);actions.sendReviewedChat=()=>sendMessage6(true);
function resultOptions(){return [...new Map([...S.results,...book6().cards].map(c=>[c.id,c])).values()].map(c=>[c.id,c.summary]);}
screen.learn6=()=>{
 const b=book6(),options=resultOptions(),chosen=cardBy(S.pick)||cardBy(options[0]?.[0]);
 return heading6('Personal style learning','Review the feedback that influences your clothing suggestions.')+panel('Learning controls',fact('Learning',b.preferences.learning?'Enabled':'Paused')+actionsRow(btn(b.preferences.learning?'Pause learning':'Enable learning','learnToggle'),btn('Reset learned preferences…','resetLearn')))+
 panel('Give feedback',chosen?fields(select('Recommendation','learnCard',options,chosen.id,true),select('Feedback','learnKind',T.feedback,'Like'),input('Preferred fabric or detail','learnDetail','','text','maxlength="120"'))+btn('Record feedback','addFeedback','','primary'):note('Generate a recommendation to record feedback.'))+
 panel('Saved feedback',b.feedback.length?b.feedback.slice().reverse().map(f=>'<div class="savedRow">'+fact(cardBy(f.card)?.summary||'Saved outfit',f.kind+(f.detail?' · '+f.detail:''))+fields(select('Feedback type','kind_'+f.id,T.feedback,f.kind),input('Detail','detail_'+f.id,f.detail,'text','maxlength="120"'))+actionsRow(btn('Update','editFeedback',f.id),btn('Remove','removeFeedback',f.id))+'</div>').join(''):note('No feedback recorded.'))+
 panel('Learned adjustments',Array.from(T.learned(model),([k,v])=>fact(k.startsWith('item:')?(ix().by.get(k.slice(5))?.name||'Historical garment'):k,String(v))).join('')||note('No active adjustments.'));
};
changes.learnCard=v=>{S.pick=v;};
actions.addFeedback=async()=>{const c=cardBy(val('learnCard')),kind=val('learnKind'),detail=val('learnDetail');await save6(b=>{remember(b,family(c));const same=b.feedback.find(f=>f.card===c.id&&f.kind===kind);if(same)same.detail=detail;else b.feedback.push({id:rid(),card:c.id,kind,detail});if(kind==='Save as favourite'&&!b.saved.includes(c.id))b.saved.push(c.id);});};
actions.editFeedback=async id=>{const kind=val('kind_'+id),detail=val('detail_'+id);await save6(b=>Object.assign(b.feedback.find(f=>f.id===id),{kind,detail}));};
actions.removeFeedback=id=>save6(b=>{b.feedback=b.feedback.filter(f=>f.id!==id);});
actions.learnToggle=()=>save6(b=>{b.preferences.learning=!b.preferences.learning;});
actions.resetLearn=async()=>{if(await confirmAction('Reset learned preferences?','This removes the feedback entries that influence future recommendations.'))await save6(b=>{b.feedback=[];});};
screen.prefs6=()=>{
 const p=book6().preferences;
 return heading6('Recommendation preferences','Weights determine the influence of each factor on the clothing compatibility score.')+
 panel('Factor weights',fields(...T.keys.map(k=>input(k+' · importance from 0 to 5','weight'+k,p.weights[k],'number','min="0" max="5" step="1"')))+note('The score is the sum of each factor multiplied by its weight, divided by total weight. Unrecorded details reduce the available evidence.'))+
 panel('Default brief',fields(select('Preferred direction','defaultStyle',[['','Use shared profile'],...T.styles],p.style),select('Comfort preference','defaultComfort',['Balanced','Runs hot','Runs cold','Room to move'],p.comfort),select('Purchase suggestions','defaultBuy',[['no','Owned only'],['yes','Offer suggestions']],p.additions?'yes':'no'),select('LOOKS X grooming','defaultGroom',['On','Off'],p.grooming?'On':'Off'))+actionsRow(btn('Save preferences','savePrefs','','primary'),btn('Reset recommendation defaults…','weightReset')))+
 panel('Glass appearance',fields(input('Transparency','rackGlass',model.glass,'range','min="0" max="1" step=".01" data-change="rackGlass"'),input('Blur','rackBlur',s5().blur,'range','min="0" max="16" step="1" data-change="rackBlur"')));
};
actions.savePrefs=async()=>{const weights=Object.fromEntries(T.keys.map(k=>[k,Number(val('weight'+k))]));if(Object.values(weights).some(x=>!Number.isInteger(x)||x<0||x>5)||!Object.values(weights).some(x=>x>0))throw Error('Use weights 0–5 with at least one positive weight.');
 const p={weights,style:val('defaultStyle'),comfort:val('defaultComfort'),additions:val('defaultBuy')==='yes',grooming:val('defaultGroom')==='On'};await save6(b=>Object.assign(b.preferences,p));S.brief=null;S.results=[];inform('Recommendation preferences saved.');};
actions.weightReset=async()=>{if(await confirmAction('Reset recommendation defaults?','Restore equal weights, the shared style direction, balanced comfort, owned-only suggestions and grooming guidance.'))await save6(b=>{Object.assign(b.preferences,{weights:Object.fromEntries(T.keys.map(k=>[k,3])),style:'',comfort:'Balanced',additions:false,grooming:true});S.brief=null;S.results=[];});};
screen.provider6=()=>{
 const c=S.provider||{};
 return heading6('AI provider settings','The offline stylist works immediately. A compatible endpoint can review a shortlist after you approve the exact data.')+
 panel('Recommendation mode',fact('Active mode',c.enabled?'Optional online ranking':'Offline only')+fact('Adapter','OpenAI-compatible chat completions · HTTPS or local loopback')+fact('Endpoint',c.base||'Unconfigured')+fact('Model',c.model||'Unconfigured')+fact('Connection test',c.tested?'Passed for this configuration':'Awaiting a successful test')+fact('Streaming',c.stream?'Server-sent events':'Single response')+
 actionsRow(btn('Configure endpoint and Keychain…','configureAI'),btn('Test connection…','testAI'),btn(c.enabled?'Use offline only':'Enable tested provider','toggleAI'),btn('Remove configuration…','forgetAI')))+
 panel('Request details',note('The device sends candidate IDs, garment positions, palette, style, occasion and numeric clothing factors. The provider can select one candidate and a factor. All garment names, explanations and ownership checks come from the local notebook.')+
 fact('Usage',S.usage||'No usage returned this session')+fact('Estimated cost',S.cost||((c.inputRate&&c.outputRate)?'Using your entered USD prices per million input and output tokens.':'Set optional token prices in configuration to estimate request cost.'))+fact('Last request',S.diagnostic||'No request this session'));
};
async function status6(){S.provider=await native('providerStatus');}
async function provider6(action){try{await pending6('Contacting provider settings…',()=>native(action));S.diagnostic=action==='providerTest'?'Synthetic connection test passed.':'Settings updated.';}catch(e){S.diagnostic=String(e.message||e)+' Offline styling is available.';}await status6();render();}
actions.configureAI=()=>provider6('providerConfigure');actions.testAI=()=>provider6('providerTest');actions.forgetAI=()=>provider6('providerForget');actions.toggleAI=()=>provider6(S.provider?.enabled?'providerOff':'providerOn');
async function reviewWithProvider(candidates,rev){
 const cards=candidates.slice(0,4),choices=cards.map(c=>({id:c.id,slots:c.pieces.map(p=>p.slot),palette:c.palette,factors:Object.fromEntries(c.factors.map(f=>[f.key,f.value])),style:c.style,occasion:c.occasion}));
 const result=await native('providerRank',{choices}),chosen=cards.find(c=>c.id===result.choice);
 if(!chosen||!T.keys.includes(result.factor)||model.bookRev!==rev)throw Error('Outdated or invalid provider selection.');
 S.usage=result.input==null&&result.output==null?'No token usage supplied':(result.input??'Unknown')+' input and '+(result.output??'unknown')+' output tokens';
 const rates=[S.provider.inputRate,S.provider.outputRate];
 S.cost=result.input!=null&&result.output!=null&&rates.every(r=>r!=null&&r!==''&&Number.isFinite(+r))?'USD '+((result.input*Number(rates[0])+result.output*Number(rates[1]))/1e6).toFixed(6)+' · provider usage and user-entered rates':'Cost unavailable for this response.';
 return {cards:[chosen,...cards.filter(c=>c!==chosen)],note:'Provider shortlist review · '+result.factor+'.'};
}
actions.rankOnline=async()=>{if(!S.results.length)useResults(rank6());await status6();if(!S.provider.enabled){S.diagnostic='Choose and test an endpoint before requesting an online ranking.';go('provider6');return;}
 try{const r=await pending6('Waiting for validated shortlist selection…',()=>reviewWithProvider(S.results,model.bookRev));S.results=r.cards;S.diagnostic=r.note;}
 catch(e){S.diagnostic='Using the offline ranking. '+String(e.message||e);}render();inform(S.diagnostic);
};
