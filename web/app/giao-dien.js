(() => {
  if (window.RelicGiaoDien) return;
  const KHOA='relic_giao_dien', CAC_CHE_DO=['he-thong','sang','toi'];
  const heThong=matchMedia('(prefers-color-scheme: dark)');
  let luaChon='he-thong';
  try { const v=localStorage.getItem(KHOA); if(CAC_CHE_DO.includes(v))luaChon=v; } catch {}
  const thucTe=()=>luaChon==='he-thong'?(heThong.matches?'toi':'sang'):luaChon;
  function apDung() {
    const html=document.documentElement;
    if(html){html.dataset.giaoDien=thucTe();html.style.colorScheme=thucTe()==='toi'?'dark':'light';}
    document.querySelector('meta[name=theme-color]')?.setAttribute('content',thucTe()==='toi'?'#0A0A0A':'#FFFFFF');
    document.dispatchEvent(new CustomEvent('relic:giao-dien',{detail:{luaChon,thucTe:thucTe()}}));
  }
  window.RelicGiaoDien=Object.freeze({
    lay:()=>({luaChon,thucTe:thucTe()}),
    dat:v=>{if(!CAC_CHE_DO.includes(v))return false;luaChon=v;try{localStorage.setItem(KHOA,v);}catch{}apDung();return true;}
  });
  heThong.addEventListener('change',()=>{if(luaChon==='he-thong')apDung();});
  apDung();
  if(!document.documentElement)document.addEventListener('readystatechange',apDung,{once:true});
  document.addEventListener('DOMContentLoaded',apDung,{once:true});
})();
