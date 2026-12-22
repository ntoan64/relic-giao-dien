(() => {
  function khoiTao() {
    if (window.relicTraiNghiem) return; window.relicTraiNghiem=1;
    const ds=document.getElementById('cv-ds');if(!ds)return;
    const capNhatTen=()=>{
      const ten=document.querySelector('header .ten-app');if(!ten)return;
      const logo=document.createElement('span');logo.className='relic-chu-logo';
      logo.textContent=document.querySelector('#tab-noi.hien')?(document.documentElement.lang==='en'?'Ask Relic':'Hỏi Relic'):'relic.';
      ten.replaceChildren(logo);
    };
    new MutationObserver(capNhatTen).observe(document.querySelector('main'),{attributes:true,subtree:true,attributeFilter:['class']});capNhatTen();
    const chu=(vi,en)=>document.documentElement.lang==='en'?en:vi;
    const ghi=document.getElementById('ds-ghi');
    if(ghi){
      const hanhDong=document.createElement('div');hanhDong.className='relic-ban-ghi-rong';hanhDong.hidden=true;
      
      const huongDan=document.createElement('button');huongDan.type='button';huongDan.className='nut phu';huongDan.textContent=chu('Xem cách ghi âm','Learn to record');huongDan.addEventListener('click',()=>document.querySelector('.relic-menu-huong-dan')?.click());hanhDong.append(huongDan);ghi.append(hanhDong);
      function capNhat(){
        const coTrong=!!ghi.querySelector('.trong')&&!ghi.querySelector('.file')&&document.getElementById('loc-loai')?.value!=='rac';
        if(hanhDong.parentElement!==ghi)ghi.append(hanhDong);hanhDong.hidden=!coTrong;
        for(const hang of ghi.querySelectorAll('.file[data-goi]')){hang.tabIndex=0;hang.setAttribute('role','button');hang.setAttribute('aria-label',chu('Mở bản ghi: ','Open recording: ')+(hang.querySelector('b')?.textContent||''));}
      }
      new MutationObserver(capNhat).observe(ghi,{childList:true,subtree:true});capNhat();
      ghi.addEventListener('keydown',e=>{if((e.key==='Enter'||e.key===' ')&&e.target.matches('.file[data-goi]')){e.preventDefault();e.target.click();}});
    }
  }
  if(document.readyState==='loading')document.addEventListener('DOMContentLoaded',khoiTao,{once:true});else khoiTao();
})();
