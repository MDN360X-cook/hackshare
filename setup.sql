-- Run this in Supabase SQL Editor (https://supabase.com/dashboard/project/rcxmtjswdlsrlfakzvmu/sql)
-- Click "New query", paste this entire file, click "Run"

-- 1. Rooms table
create table if not exists rooms (
  id uuid default gen_random_uuid() primary key,
  code text unique not null,
  name text not null,
  created_at timestamptz default now()
);

-- 2. Files table
create table if not exists files (
  id uuid default gen_random_uuid() primary key,
  room_id uuid references rooms(id) on delete cascade not null,
  name text not null,
  size bigint not null default 0,
  type text not null default '',
  storage_path text not null,
  uploaded_by text not null default 'Anonymous',
  created_at timestamptz default now()
);

-- 3. Allow public access (hackathon simplicity — no login needed)
alter table rooms enable row level security;
alter table files enable row level security;

create policy "Anyone can create rooms" on rooms for insert with check (true);
create policy "Anyone can read rooms" on rooms for select using (true);

create policy "Anyone can insert files" on files for insert with check (true);
create policy "Anyone can read files" on files for select using (true);
create policy "Anyone can delete own files" on files for delete using (true);

-- 4. Enable realtime on files table
alter publication supabase_realtime add table files;

-- 5. Create storage bucket
insert into storage.buckets (id, name, public) values ('hackshare', 'hackshare', true)
on conflict (id) do nothing;

-- 6. Storage policies — anyone can upload/read/delete
create policy "Public upload" on storage.objects for insert with check (bucket_id = 'hackshare');
create policy "Public read" on storage.objects for select using (bucket_id = 'hackshare');
create policy "Public delete" on storage.objects for delete using (bucket_id = 'hackshare');
