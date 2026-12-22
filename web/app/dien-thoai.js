(() => {
  function khoiTao() {
    if(document.getElementById('relic-bong-bong')||typeof window.moTab!=='function')return;
    const hd=document.getElementById('hd');if(!hd)return;
    const chu=(vi,en)=>document.documentElement.lang==='en'?en:vi;
    const nut=(ten,lop)=>{const n=document.createElement('button');n.type='button';n.className=lop;n.textContent=ten;return n;};
    const sach='<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.7" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M12 6v15M3 4c4-1 7 0 9 2 2-2 5-3 9-2v15c-4-1-7 0-9 2-2-2-5-3-9-2z"/></svg>';
    const menu=document.querySelector('.ben > nav.ben-ds'),hoiTrongMenu=menu?.querySelector('button[data-tab=noi]');
    const themViec=document.getElementById('o-viec');if(themViec)themViec.placeholder=chu('Thêm việc cần làm…','Add a task…');
    const muiHoSo=document.querySelector('.ben-tk em');if(muiHoSo)muiHoSo.innerHTML='<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" aria-hidden="true"><path d="m9 5 7 7-7 7"/></svg>';
    document.querySelectorAll('.ben .ben-hd').forEach(e=>e.remove());
    const loiChao=document.querySelector('#chao-dau h2'),moTa=document.querySelector('#chao-dau p');
    if(loiChao)loiChao.textContent=chu('Bạn đang nghĩ gì?','What is on your mind?');
    if(moTa)moTa.textContent=chu('Hỏi Relic về bản ghi, công việc và lịch hẹn, hoặc nhờ Relic đặt lời nhắc bằng một câu. Muốn ghi âm thì bấm nút trên thẻ Relic.','Ask Relic about your recordings, tasks and schedule, or have it set a reminder in one sentence. To record, press the button on your Relic card.');
    const huongDanViet=typeof HD_SAN!=='undefined'?HD_SAN:[];
    const huongDanAnh=typeof HD_SAN_EN!=='undefined'?HD_SAN_EN:[];
    if(window.Capacitor?.isNativePlatform?.()&&huongDanViet[6]){
      huongDanViet[6][1]='Bạn xem các lời nhắc tới hạn trong Công việc. Thông báo trên màn hình khóa hiện chưa được bật trong bản iPhone này.';
      if(huongDanAnh[6])huongDanAnh[6][1]='You can view due reminders in Tasks. Lock-screen notifications are not enabled in this iPhone version yet.';
    }
    function taoChonMau(id) {
      const hang=document.createElement('div');hang.className='relic-kieu-giao-dien';
      const nhan=document.createElement('label');nhan.htmlFor=id;nhan.textContent=chu('Giao diện','Appearance');
      const chon=document.createElement('div');chon.className='relic-chon-sang-toi';
      const nut=document.createElement('button');nut.type='button';nut.id=id;nut.className='relic-nut-sang-toi';nut.setAttribute('role','switch');nut.setAttribute('aria-label',chu('Chế độ tối','Dark mode'));
      nut.innerHTML='<span class="num"><svg viewBox="0 0 100 48" fill="none" aria-hidden="true"><circle class="l" cx="30" cy="24" r="10" stroke-width="6"/><path class="g" d="M45 24h10" stroke-width="5" stroke-linecap="round"/><circle class="a" cx="70" cy="24" r="10" stroke-width="6"/></svg></span>';
      const theoMay=document.createElement('button');theoMay.type='button';theoMay.className='relic-theo-may';theoMay.textContent=chu('Theo thiết bị','System');
      const ve=()=>{const g=window.RelicGiaoDien?.lay()||{luaChon:'he-thong',thucTe:'sang'};nut.setAttribute('aria-checked',String(g.thucTe==='toi'));theoMay.setAttribute('aria-pressed',String(g.luaChon==='he-thong'));};
      let keo=null;
      nut.addEventListener('pointerdown',e=>{keo={x:e.clientX,p:nut.getAttribute('aria-checked')==='true'?1:0,dich:false};nut.setPointerCapture(e.pointerId);});
      nut.addEventListener('pointermove',e=>{if(!keo)return;if(Math.abs(e.clientX-keo.x)>3)keo.dich=true;if(!keo.dich)return;const p=Math.min(1,Math.max(0,keo.p+(e.clientX-keo.x)/30));nut.style.setProperty('--p',p);nut.classList.add('dang-keo');});
      const tha=()=>{if(!keo)return;const k=keo;keo=null;if(!k.dich)return;const p=parseFloat(nut.style.getPropertyValue('--p')||k.p);nut.classList.remove('dang-keo');nut.style.removeProperty('--p');nut.dataset.boQua='1';window.RelicGiaoDien?.dat(p>.5?'toi':'sang');};
      nut.addEventListener('pointerup',tha);nut.addEventListener('pointercancel',tha);
      nut.addEventListener('click',()=>{if(nut.dataset.boQua){delete nut.dataset.boQua;return;}const g=window.RelicGiaoDien?.lay();window.RelicGiaoDien?.dat(g?.thucTe==='toi'?'sang':'toi');});
      theoMay.addEventListener('click',()=>window.RelicGiaoDien?.dat('he-thong'));
      document.addEventListener('relic:giao-dien',ve);ve();
      chon.append(nut,theoMay);nhan.htmlFor=id;
      hang.append(nhan,chon);return hang;
    }

    const theMau=document.createElement('div');theMau.className='the relic-the-giao-dien';theMau.dataset.muc='thong-tin';
    if(!document.querySelector('#the-thong-tin:not([data-an])'))theMau.setAttribute('data-an','');
    const tieuMau=document.createElement('h3');tieuMau.textContent=chu('Giao diện','Appearance');
    const chuMau=document.createElement('p');chuMau.textContent=chu('Chọn giao diện sáng, tối hoặc theo thiết bị.','Choose light, dark or match your device.');
    theMau.append(tieuMau,chuMau,taoChonMau('relic-giao-dien-ho-so'));document.getElementById('bat-nang-cao')?.closest('.the')?.before(theMau);

    const trang=document.createElement('section');trang.id='tab-huong-dan';trang.className='tab relic-huong-dan';
    const tieu=document.createElement('h2');tieu.className='tieu';tieu.textContent=chu('Hướng dẫn sử dụng','User guide');
    const mo=document.createElement('p');mo.className='phu-de';mo.textContent=chu('Chọn một mục để đọc cách làm.','Choose a topic to read the steps.');
    const tim=document.createElement('input');tim.type='search';tim.className='relic-tim-huong-dan';tim.placeholder=chu('Tìm trong hướng dẫn','Search the guide');tim.setAttribute('aria-label',tim.placeholder);
    const ds=document.createElement('div');ds.className='relic-muc-luc';
    const chuan=s=>s.toLocaleLowerCase('vi').normalize('NFD').replace(/[\u0300-\u036f]/g,'').replace(/đ/g,'d');
    const cacMuc=(document.documentElement.lang==='en'?huongDanAnh:huongDanViet).map(([cach,traLoi])=>{
      const muc=document.createElement('details'),dau=document.createElement('summary'),noiDung=document.createElement('div');
      dau.textContent=cach;noiDung.className='relic-noi-dung-hd';noiDung.textContent=traLoi;muc.append(dau,noiDung);ds.append(muc);
      return {muc,tim:chuan(cach+' '+traLoi)};
    });
    const trong=document.createElement('p');trong.className='mo relic-hd-trong';trong.hidden=true;trong.textContent=chu('Chưa tìm thấy mục phù hợp.','No matching topics found.');
    tim.addEventListener('input',()=>{const q=chuan(tim.value.trim());let n=0;for(const v of cacMuc){v.muc.hidden=!!q&&!v.tim.includes(q);if(!v.muc.hidden)n++;}trong.hidden=n>0;});
    trang.append(tieu,mo,tim,ds,trong);document.querySelector('main').append(trang);
    function docHuongDan(){thuGon();window.moBen(false);window.moTab('huong-dan');}
    document.querySelectorAll('[data-goi=moHuongDan]').forEach(el=>{el.removeAttribute('data-goi');el.addEventListener('click',docHuongDan);});

    const bong=nut('','relic-bong-bong');bong.id='relic-bong-bong';
    bong.setAttribute('aria-label',chu('Hỏi cách dùng Relic; kéo để di chuyển','Ask for Relic help; drag to move'));
    bong.setAttribute('aria-haspopup','dialog');bong.setAttribute('aria-expanded','false');bong.setAttribute('aria-controls','relic-hoi-hop');
    bong.innerHTML='<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" aria-hidden="true"><circle cx="12" cy="12" r="9"/><path d="M9.5 9a2.5 2.5 0 1 1 4.4 1.6c-.8.6-1.9 1.1-1.9 2.4M12 16h.01" stroke-linecap="round"/></svg><span>'+chu('Hỏi cách dùng','Ask for help')+'</span>';
    document.body.append(bong);
    const hop=document.createElement('dialog');hop.id='relic-hoi-hop';hop.dataset.cheDo='huong-dan';hop.setAttribute('aria-labelledby','relic-hoi-ten');
    const dau=document.createElement('div');dau.className='relic-hoi-dau';
    const ten=document.createElement('h2');ten.id='relic-hoi-ten';ten.textContent=chu('Hỏi cách dùng','Relic help');
    const nutMucLuc=nut('','relic-hoi-hd');nutMucLuc.innerHTML=sach;nutMucLuc.setAttribute('aria-label',chu('Đọc hướng dẫn sử dụng','Read the user guide'));nutMucLuc.title=nutMucLuc.getAttribute('aria-label');
    const dong=nut('','relic-hoi-dong');dong.setAttribute('aria-label',chu('Thu gọn trợ giúp','Minimize help'));
    dong.innerHTML='<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" aria-hidden="true"><path d="m6 6 12 12M18 6 6 18"/></svg>';
    dau.append(ten,nutMucLuc,dong);const noi=document.createElement('div');noi.className='relic-hoi-noi';hop.append(dau,noi);document.body.append(hop);
    let anHD;
    function thuGon(){if(!hop.open)return;window.dongHuongDan();anHD.replaceWith(hd);hop.close();document.body.classList.remove('relic-dang-hoi-hd');bong.hidden=false;bong.setAttribute('aria-expanded','false');canLai();bong.focus({preventScroll:true});}
    function moHoi(){if(hop.open)return;anHD=document.createComment('vi-tri-huong-dan');hd.before(anHD);noi.append(hd);document.body.classList.add('relic-dang-hoi-hd');datHop();bong.setAttribute('aria-expanded','true');bong.hidden=true;hop.showModal();window.moHuongDan();dong.focus({preventScroll:true});}
    dong.addEventListener('click',thuGon);nutMucLuc.addEventListener('click',docHuongDan);
    hop.addEventListener('cancel',e=>{e.preventDefault();thuGon();});
    hop.addEventListener('click',e=>{const r=hop.getBoundingClientRect();if(e.target===hop&&(e.clientX<r.left||e.clientX>r.right||e.clientY<r.top||e.clientY>r.bottom))thuGon();});
    new MutationObserver(()=>{if(hop.open&&hd.hidden)thuGon();}).observe(hd,{attributes:true,attributeFilter:['hidden']});
    const KHOA='relic_bong_bong_v1';let viTri={x:1,y:1},daDat=false;
    try{const v=JSON.parse(localStorage.getItem(KHOA));if(v&&Number.isFinite(v.x)&&Number.isFinite(v.y)){viTri=v;daDat=true;}}catch{}
    function gioiHan(){
      const v=window.visualViewport,cs=getComputedStyle(document.documentElement),so=k=>parseFloat(cs.getPropertyValue(k))||0;
      const trai=(v?.offsetLeft||0)+12+so('--vung-trai'),tren=(v?.offsetTop||0)+12+so('--vung-tren');
      let duoi=(v?.offsetTop||0)+(v?.height||innerHeight)-20-(bong.offsetHeight||48)-so('--vung-duoi');
      const cum=document.querySelector('#tab-noi.hien .day-noi');
      if(cum){const r=cum.getBoundingClientRect();if(r.height>0)duoi=Math.min(duoi,r.top-12-(bong.offsetHeight||48));}
      return {trai,tren,phai:Math.max(trai,(v?.offsetLeft||0)+(v?.width||innerWidth)-12-(bong.offsetWidth||148)-so('--vung-phai')),duoi:Math.max(tren,duoi)};
    }
    function dat(x,y,luu=false){const g=gioiHan();x=Math.max(g.trai,Math.min(g.phai,x));y=Math.max(g.tren,Math.min(g.duoi,y));bong.style.left=x+'px';bong.style.top=y+'px';if(luu){viTri={x:(x-g.trai)/(g.phai-g.trai||1),y:(y-g.tren)/(g.duoi-g.tren||1)};daDat=true;try{localStorage.setItem(KHOA,JSON.stringify(viTri));}catch{}}}
    function datHop(){const v=window.visualViewport,cs=getComputedStyle(document.documentElement),so=k=>parseFloat(cs.getPropertyValue(k))||0;const leTrai=(v?.offsetLeft||0)+16+so('--vung-trai'),leTren=(v?.offsetTop||0)+16+so('--vung-tren');const w=Math.min(360,(v?.width||innerWidth)-32-so('--vung-trai')-so('--vung-phai'));const h=Math.min(w,(v?.height||innerHeight)-32-so('--vung-tren')-so('--vung-duoi'));const phai=(v?.offsetLeft||0)+(v?.width||innerWidth)-16-so('--vung-phai')-w,duoi=(v?.offsetTop||0)+(v?.height||innerHeight)-16-so('--vung-duoi')-h;const x=parseFloat(bong.style.left)||0,y=parseFloat(bong.style.top)||0;hop.style.left=Math.max(leTrai,Math.min(phai,x+(bong.offsetWidth||148)-w))+'px';hop.style.top=Math.max(leTren,Math.min(duoi,y-h-12<leTren?y+(bong.offsetHeight||48)+12:y-h-12))+'px';hop.style.width=w+'px';hop.style.height=h+'px';}
    function canLai(){
      const g=gioiHan();let y=g.tren+Math.max(0,Math.min(1,viTri.y))*(g.duoi-g.tren);
      const hangModel=document.querySelector('#tab-noi.hien .chon-model');
      if(!daDat&&hangModel)y=hangModel.getBoundingClientRect().top;
      dat(g.trai+Math.max(0,Math.min(1,viTri.x))*(g.phai-g.trai),y);if(hop.open)datHop();
    }
    let keo=null,boBamDen=0;
    bong.addEventListener('pointerdown',e=>{if(!e.isPrimary||e.button!==0)return;const r=bong.getBoundingClientRect();keo={id:e.pointerId,x:e.clientX,y:e.clientY,trai:r.left,tren:r.top,daKeo:false};bong.setPointerCapture(e.pointerId);});
    bong.addEventListener('pointermove',e=>{if(!keo||e.pointerId!==keo.id)return;const dx=e.clientX-keo.x,dy=e.clientY-keo.y;if(Math.hypot(dx,dy)>6)keo.daKeo=true;if(keo.daKeo){bong.classList.add('dang-keo');dat(keo.trai+dx,keo.tren+dy);if(e.cancelable)e.preventDefault();}});
    function xongKeo(e){if(!keo||e.pointerId!==keo.id)return;if(keo.daKeo||e.type==='pointercancel'){boBamDen=Date.now()+450;dat(parseFloat(bong.style.left),parseFloat(bong.style.top),true);}if(bong.hasPointerCapture(e.pointerId))bong.releasePointerCapture(e.pointerId);keo=null;bong.classList.remove('dang-keo');}
    bong.addEventListener('pointerup',xongKeo);bong.addEventListener('pointercancel',xongKeo);bong.addEventListener('click',()=>{if(Date.now()>=boBamDen)moHoi();});
    new MutationObserver(canLai).observe(document.querySelector('main'),{attributes:true,subtree:true,attributeFilter:['class']});
    const moTabGoc=window.moTab;window.moTab=function(...a){const k=moTabGoc.apply(this,a);setTimeout(canLai,60);return k;};window.addEventListener('resize',canLai);window.visualViewport?.addEventListener('resize',canLai);window.visualViewport?.addEventListener('scroll',canLai);canLai();
  }
  if(document.readyState==='loading')document.addEventListener('DOMContentLoaded',khoiTao,{once:true});else khoiTao();
})();