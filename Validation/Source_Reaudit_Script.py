import zipfile,re,json,datetime,collections,hashlib,pathlib,numpy as np
import sys
p=pathlib.Path(sys.argv[1]) if len(sys.argv)>1 else pathlib.Path(__file__).resolve().parents[1]/'US Flights Jan 2026 - Model Tables.xlsx'
ns='{http://schemas.openxmlformats.org/spreadsheetml/2006/main}'
# Fast streaming parser for the workbook's inline-string and numeric cells.
rowrx=re.compile(rb'<row\b[^>]*>(.*?)</row>',re.S); cellrx=re.compile(rb'<c r="([A-Z]+)\d+"[^>]*>(?:<v>([^<]*)</v>|<is><t[^>]*>(.*?)</t></is>)</c>',re.S)
def rows(z,i):
 from xml.sax.saxutils import unescape
 with z.open(f'xl/worksheets/sheet{i}.xml') as f:
  buf=b''
  while True:
   chunk=f.read(2**20)
   if not chunk:break
   buf+=chunk; end=buf.rfind(b'</row>')+6
   if end<6:continue
   for r in rowrx.finditer(buf[:end]):
    a={}
    for c,v,s in cellrx.findall(r[1]):a[c.decode()]=float(v) if v else unescape(s.decode())
    yield a
   buf=buf[end:]
with zipfile.ZipFile(p) as z:
 dims={};sizes={}
 for i in range(2,13):
  it=rows(z,i);head=next(it);dims[i]=list(it);sizes[i]=len(dims[i])
 keys={i:{r['A'] for r in dims[i]} for i in [2,3,4,5,7,8]};dup_dim={i:len(dims[i])-len(keys[i]) for i in keys};keys[8]|={'N/A','UNKNOWN'}
 status=collections.Counter();canc=collections.Counter();daily=collections.Counter();daily_on=collections.Counter();daily_completed=collections.Counter();airline=collections.Counter();origins=collections.Counter();destinations=collections.Counter();routes=collections.Counter();missing=collections.Counter();errors=collections.Counter();causes=collections.Counter();keys_seen=set();delays=[];num_sums=collections.Counter();num_counts=collections.Counter();threshold=collections.Counter();tails=set();n=0
 it=rows(z,1);head=next(it)
 for a in it:
  n+=1;get=a.get;date=get('A');arr=get('M');cancelled=get('O');diverted=get('N');state='Cancelled' if cancelled==1 else 'Diverted' if diverted==1 else 'Unknown' if arr is None else 'Delayed' if arr>=15 else 'On-time';status[state]+=1;daily[date]+=1;airline[get('B')]+=1;origins[get('E')]+=1;destinations[get('F')]+=1;routes[get('W')]+=1
  key=tuple(get(c) for c in 'ABCEFG');errors['duplicate_composite_key']+=key in keys_seen;keys_seen.add(key)
  if get('D'):tails.add(get('D'))
  for c in head:
   if get(c) is None:missing[head[c]]+=1
  for i,c in [(2,'B'),(3,'E'),(4,'F'),(5,'A'),(7,'V')]:errors[f'fk_sheet_{i}']+=get(c) not in keys[i]
  reason=get('P') if get('P') is not None else 'N/A' if cancelled==0 else 'UNKNOWN';errors['fk_sheet_8']+=reason not in keys[8];errors['overlap_status']+=cancelled==1 and diverted==1
  errors['route_mismatch']+=get('W')!=f"{get('E')} - {get('F')}"
  if cancelled==1:canc[reason]+=1;errors['missing_cancellation_reason']+=get('P') is None
  if cancelled==0 and diverted==0 and arr is None:errors['missing_completed_arrival_delay']+=1
  if state in ('Delayed','On-time'):
   delays.append(arr);daily_completed[date]+=1;daily_on[date]+=state=='On-time'
  if state=='Delayed':
   vals=[get(c) for c in 'QRSTU'];errors['missing_delay_causes']+=any(v is None for v in vals);errors['delay_cause_mismatch']+=arr!=sum(v or 0 for v in vals)
   for c,v in zip('QRSTU',vals):causes[head[c]]+=v or 0
  if get('H') is not None: errors['departure_delayed_flights']+=get('H')>=15
  if state in ('Delayed','On-time'):
   errors['early_arrivals']+=arr<0;errors['exactly_on_time_arrivals']+=arr==0;errors['positive_arrival_delay_minutes']+=max(arr,0)
  for c in 'HIJKLM':
   v=get(c)
   if v is not None:num_sums[head[c]]+=v;num_counts[head[c]]+=1
 def iso(d):return (datetime.datetime(1899,12,30)+datetime.timedelta(days=d)).date().isoformat()
 ar=np.array(delays);threshold={t:int((ar>=t).sum()) for t in [0,5,10,15,20,30,45,60]}
 result={'workbook_sha256':hashlib.file_digest(p.open('rb'),'sha256').hexdigest(),'flight_rows':n,'source_dimension_rows':sizes,'dimension_key_duplicates':dup_dim,'status':status,'cancellation_codes':canc,'daily':{iso(d):{'flights':daily[d],'completed':daily_completed[d],'on_time':daily_on[d]} for d in sorted(daily)},'airlines':airline,'origin_counts':origins,'destination_counts':destinations,'unique_routes':len(routes),'active_aircraft':len(tails),'missing':missing,'checks':errors,'delay_causes':causes,'numeric_sums':num_sums,'numeric_counts':num_counts,'threshold_counts':threshold,'arrival_delay_percentiles':{str(q):float(np.percentile(delays,q)) for q in [50,90,95]}}
 pathlib.Path(__file__).with_name('Source_Reaudit.json').write_text(json.dumps(result,indent=2));print(n,status,errors,flush=True)
