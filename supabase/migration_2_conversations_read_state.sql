-- Adds read-state tracking for conversations, needed for the Messages
-- unread badge. Run once in the SQL Editor after schema.sql.

alter table public.conversations add column last_read_at timestamptz;

-- schema.sql only granted select/insert on conversations — opening a
-- conversation now needs to update last_read_at too.
create policy "Parents can update own conversations" on public.conversations
  for update using (auth.uid() = parent_id);
