import run_vs_bank_test as base
from pathlib import Path
import argparse,os, tempfile,json,subprocess
p=argparse.ArgumentParser();p.add_argument('--mame',required=True);p.add_argument('--output',type=Path,required=True);p.add_argument('--root',type=Path,required=True);p.add_argument('--images',type=Path,required=True)
a=p.parse_args();out=a.output;out.mkdir()
base.verify_images(a.images)
with tempfile.TemporaryDirectory(prefix='uni_gameplay_') as temp:
 t=Path(temp);roms=base.stage_roms(a.mame,a.root,t,out)
 cases=[(g['set'],[g['bank']]) for g in base.GAMES]+[('suprmrio',[0,1,2,3,0,3,2,1,0])]
 for idx,(driver,seq) in enumerate(cases):
  dest=out/('shared' if len(seq)>1 else f'matched_{driver}');dest.mkdir()
  work=t/f'case{idx}';work.mkdir()
  for d in ['cfg','nvram','state','snap','ini','diff']:(work/d).mkdir()
  env=dict(os.environ,VS_BANK_IMAGES=str(a.images),VS_BANK_OUTPUT=str(dest),VS_BANK_SEQUENCE=','.join(map(str,seq)),VS_BANK_FRAMES='2000',VS_GAMEPLAY_DRIVER=driver)
  cmd=[a.mame,driver,'-rompath',roms,'-autoboot_script',base.HERE/'vs_gameplay.lua','-autoboot_delay','0','-skip_gameinfo','-noreadconfig','-nothrottle','-sound','none','-frameskip','0','-noautosave','-video','none']
  for opt,sub in [('cfg_directory','cfg'),('nvram_directory','nvram'),('state_directory','state'),('snapshot_directory','snap'),('inipath','ini'),('diff_directory','diff')]:cmd+=['-'+opt,work/sub]
  rc=base.run_command(cmd,dest/'mame.log',300,env)
  print(dest.name,'exit',rc,flush=True)
