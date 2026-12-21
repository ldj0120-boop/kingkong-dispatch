-- b148: 본사배차내역 시트에서 'coupang'으로 들어온 우리 창고 → 매장 운행을 'center'(센터→매장)로 보정
-- Supabase › SQL Editor 에 붙여넣고 Run (한 번만). 같은 날 · 같은 구간에 앱에서 낸 센터 출고 요청이 이미 있으면(같은 운행이 두 줄) 건드리지 않음
update dispatches d set type = 'center', updated_by = 'b148:type-fix'
 where d.origin = 'sheet' and d.type = 'coupang' and d.deleted_at is null
   and d.from_place ~ '^(진천|이천|방도리|도척)\s*센[터타]'
   and d.to_place !~ '(센터|센타|공산|저온|콜드)'
   and not exists (select 1 from dispatches t where t.id <> d.id and t.type = 'center' and t.deleted_at is null and t.status <> 'canceled'
                    and t.run_date = d.run_date and t.from_place = d.from_place and t.to_place = d.to_place);
select count(*) as 남은_쿠팡출고_표기 from dispatches
 where origin = 'sheet' and type = 'coupang' and deleted_at is null
   and from_place ~ '^(진천|이천|방도리|도척)\s*센[터타]' and to_place !~ '(센터|센타|공산|저온|콜드)';
