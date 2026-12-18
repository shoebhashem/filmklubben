-- The film club lives in the `film` schema of the shared Supabase project
-- (the project also hosts Sofiacirkel in `public`). Applied 2026-12-18 as
-- migration `create_film_schema`. After creating it, add `film` to
-- Project Settings -> Data API -> Exposed schemas.

create schema film;

create table film.movies (
  id           uuid primary key default gen_random_uuid(),
  title        text not null,
  slug         text unique not null,
  cover_image  text,
  synopsis     text,
  genres       text[] default '{}',
  director     text,
  cast_members text[] default '{}',
  release_year integer,
  runtime      integer,
  source_url   text not null,
  tmdb_id      text,
  added_at     timestamptz default now()
);

create table film.ratings (
  id         uuid primary key default gen_random_uuid(),
  movie_id   uuid references film.movies(id) on delete cascade,
  session_id text not null,
  rating     integer not null check (rating between 1 and 10),
  ip_hash    text,
  created_at timestamptz default now(),
  updated_at timestamptz default now(),
  unique (movie_id, session_id)
);

create view film.movies_with_ratings as
select
  m.*,
  round(avg(r.rating)::numeric, 1) as avg_rating,
  count(r.id)::integer              as rating_count
from film.movies m
left join film.ratings r on r.movie_id = m.id
group by m.id;

-- Row Level Security
alter table film.movies enable row level security;
alter table film.ratings enable row level security;

create policy "public read movies"  on film.movies  for select using (true);
create policy "service write movies" on film.movies for all using (auth.role() = 'service_role');
create policy "public read ratings"   on film.ratings for select using (true);
create policy "public insert ratings" on film.ratings for insert with check (true);
create policy "public update ratings" on film.ratings for update using (true);

-- A new schema gets no API grants by default
grant usage on schema film to anon, authenticated, service_role;
grant select on film.movies, film.movies_with_ratings to anon, authenticated;
grant select, insert, update on film.ratings to anon, authenticated;
grant all on all tables in schema film to service_role;
grant usage, select on all sequences in schema film to anon, authenticated, service_role;
