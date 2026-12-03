-- جدول التسعيرات المحفوظة في تطبيق «سعّرها»
-- شغّل هذا الملف مرة واحدة داخل Supabase ← SQL Editor ← New query

create table public.quotes (
  id           uuid        primary key default gen_random_uuid(),
  user_id      uuid        not null default auth.uid()
                           references auth.users (id) on delete cascade,
  service      text        not null check (char_length(trim(service)) between 1 and 80),
  hours        numeric     not null check (hours > 0),
  hourly_rate  numeric     not null check (hourly_rate > 0),
  extra_costs  numeric     not null default 0 check (extra_costs >= 0),
  margin       numeric     not null check (margin >= 0 and margin <= 95),
  created_at   timestamptz not null default now()
);

create index quotes_user_created_idx on public.quotes (user_id, created_at desc);

-- بدون هذا السطر يستطيع أي زائر قراءة كل الصفوف وتعديلها.
alter table public.quotes enable row level security;

-- صلاحية الوصول للجدول بوابة منفصلة عن RLS، ولا تُمنح تلقائيًا في المشاريع الحديثة.
-- تُمنح لـ authenticated وحدها؛ ودور anon يبقى محرومًا فلا يصل إليه زائر غير مسجّل.
grant select, insert, update, delete on public.quotes to authenticated;

create policy "قراءة تسعيرات المستخدم نفسه"
  on public.quotes for select
  to authenticated
  using (auth.uid() = user_id);

create policy "إضافة تسعيرة باسم المستخدم نفسه"
  on public.quotes for insert
  to authenticated
  with check (auth.uid() = user_id);

create policy "تعديل تسعيرات المستخدم نفسه"
  on public.quotes for update
  to authenticated
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);

create policy "حذف تسعيرات المستخدم نفسه"
  on public.quotes for delete
  to authenticated
  using (auth.uid() = user_id);
