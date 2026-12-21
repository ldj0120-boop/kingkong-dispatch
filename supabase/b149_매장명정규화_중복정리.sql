-- b149 (2026-12-21 실행 완료): 매장명 표기 차이로 시트 운행과 앱 요청이 두 줄로 남던 문제
create or replace function kk_store_norm(p text) returns text language sql immutable as $f$
  select regexp_replace(regexp_replace(regexp_replace(replace(replace(replace(coalesce(p,''),' ',''),'서귀포점','제주서귀포점'),'제주제주','제주'),'^(가구)?시그니처',''),'_.*$',''),'([^점])$','\1점')
$f$;
-- sheet_upsert: 앱 요청과 짝 맞출 때 하차지를 정규화해서 비교 (배포된 본문에서 그 조건만 교체)
do $d$ declare f text; o text := 'and (d.to_place = x->>''to_place'' or d.type = ''delivery'')'; begin
  f := pg_get_functiondef('public.sheet_upsert(text,jsonb)'::regprocedure);
  if position(o in f) = 0 then raise exception 'sheet_upsert 조건을 못 찾음 — 바꾸지 않음'; end if;
  execute replace(f, o, 'and (kk_store_norm(d.to_place) = kk_store_norm(x->>''to_place'') or d.type = ''delivery'')');
end $d$;
-- 이미 두 줄로 남은 4건(11/25 용인점, 12/03 충주, 12/09 남양주점, 12/14 용인점): 기사 · 운임 없는 앱 요청만 휴지통
-- 되돌리기: update dispatches set deleted_at = null, deleted_by = null, delete_reason = null where deleted_by = 'b149';
update dispatches set deleted_at = now(), deleted_by = 'b149', delete_reason = '본사배차내역 시트 운행과 같은 운행 — 매장명 표기만 달라 두 줄로 남았던 요청'
 where id in (11766, 11888, 12021, 12050) and status = 'requested' and driver_name is null and deleted_at is null;
