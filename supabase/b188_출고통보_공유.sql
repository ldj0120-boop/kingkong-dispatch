-- b188: 출고통보 화면 내용을 본사 기기끼리 공유. 새 표 1개만 추가(기존 표는 안 바뀜). 여러 번 실행해도 됨
-- 되돌리기: drop table if exists kk_notice;
create table if not exists kk_notice (
  key        text primary key,          -- 'YYYY-MM-DD'(그날 내용) · 'book'(센터 연락처)
  data       jsonb not null default '{}'::jsonb,
  updated_at timestamptz not null default now(),
  updated_by text
);
alter table kk_notice enable row level security;
revoke all on kk_notice from anon, public;
grant select, insert, update, delete on kk_notice to authenticated;
drop policy if exists kk_notice_staff on kk_notice;
create policy kk_notice_staff on kk_notice for all to authenticated using (is_staff()) with check (is_staff());
-- 기사 번호가 들어 있어 14일 지난 날짜는 저장할 때 지움
create or replace function kk_notice_trim() returns trigger language plpgsql security definer set search_path = public as $$
begin
  delete from kk_notice where key ~ '^\d{4}-\d{2}-\d{2}$' and key < to_char((now() at time zone 'Asia/Seoul')::date - 14, 'YYYY-MM-DD');
  return null;
end $$;
revoke all on function kk_notice_trim() from public, anon, authenticated;
drop trigger if exists trg_kk_notice_trim on kk_notice;
create trigger trg_kk_notice_trim after insert on kk_notice for each statement execute function kk_notice_trim();
