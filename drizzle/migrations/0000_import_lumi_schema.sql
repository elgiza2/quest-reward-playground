create type public.app_role as enum ('admin', 'moderator', 'user');
create table public.user_roles (
  id uuid primary key default gen_random_uuid(),
  user_id uuid references auth.users(id) on delete cascade not null,
  role public.app_role not null,
  unique (user_id, role)
);
grant select on public.user_roles to authenticated;
grant all on public.user_roles to service_role;
alter table public.user_roles enable row level security;
create policy "Users can read their own roles" on public.user_roles for select to authenticated using (user_id = (select auth.uid()));

create or replace function public.has_role(_user_id uuid, _role public.app_role)
returns boolean language sql stable security definer set search_path = public as $$
  select exists (select 1 from public.user_roles where user_id = _user_id and role = _role)
$$;
revoke execute on function public.has_role(uuid, public.app_role) from public, anon, authenticated;
grant execute on function public.has_role(uuid, public.app_role) to service_role;

create or replace function public.lumi_is_admin() returns boolean language sql stable security definer set search_path=public as $$ select exists(select 1 from public.user_roles where user_id=(select auth.uid()) and role::text='admin') $$;
revoke all on function public.lumi_is_admin() from public, anon, authenticated;
grant execute on function public.lumi_is_admin() to service_role;

create table public.lumi_tasks(id text primary key,title text not null,handle text not null default '',url text not null,kind text not null check(kind in ('channel','group','app')),created_at timestamptz not null default now());
grant select on public.lumi_tasks to anon, authenticated;
grant all on public.lumi_tasks to service_role;
alter table public.lumi_tasks enable row level security;
create policy public_tasks on public.lumi_tasks for select to anon, authenticated using (true);
insert into public.lumi_tasks(id,title,handle,url,kind) values ('join-community','Join LUMI community','@lumaeio','https://t.me/lumaeio','channel'),('mikasa-community','Join Mikasa community','@oraien','https://t.me/oraien','channel'),('mikasa-app','Open Mikasa app','@micaxabot','https://t.me/micaxabot?startapp','app'),('mikasa-group','Join Mikasa group','Telegram Group','https://t.me/+k5_D5woQkGdkYzI0','group'),('nors-app','Open Nors app','@sramaibot','https://t.me/sramaibot?startapp','app'),('nors-community','Join Nors community','@norsiio','https://t.me/norsiio','channel');

create table public.lumi_players(id bigint primary key,first_name text not null default '',referrer_id bigint references public.lumi_players(id),state jsonb not null default '{}',version integer not null default 0,subscribed boolean not null default true,created_at timestamptz not null default now(),verified_at timestamptz);
grant all on public.lumi_players to service_role;
alter table public.lumi_players enable row level security;
create index lumi_players_referrer on public.lumi_players(referrer_id);

create table public.lumi_telegram_roles(user_id bigint primary key references public.lumi_players(id),role text not null check(role='admin'));
grant all on public.lumi_telegram_roles to service_role;
alter table public.lumi_telegram_roles enable row level security;

create table public.lumi_game_runs(id uuid primary key default gen_random_uuid(),player_id bigint not null references public.lumi_players(id),game text not null,score integer,started_at timestamptz not null default now(),finished_at timestamptz,seed bigint not null default 1,
  constraint lumi_game_runs_game_check check (game = any (array['flight','g2048','drop','memory','signal','sudoku','runner','flappy','snake','breakout','stack','shooter','rain','catch','whack','tiles','jumper','pong','asteroid','timing','lanes'])));
grant all on public.lumi_game_runs to service_role;
alter table public.lumi_game_runs enable row level security;
create index lumi_game_player on public.lumi_game_runs(player_id,started_at desc);

create table public.lumi_payments(id uuid primary key default gen_random_uuid(),player_id bigint not null references public.lumi_players(id),kind text not null check(kind in ('fee','nft','withdrawal')),reference text not null unique,status text not null default 'pending',created_at timestamptz not null default now());
grant all on public.lumi_payments to service_role;
alter table public.lumi_payments enable row level security;
create index lumi_payment_player on public.lumi_payments(player_id,created_at desc);

create table public.lumi_post_deliveries(day date not null,chat_id bigint not null,status text not null default 'sending',created_at timestamptz not null default now(),primary key(day,chat_id));
grant all on public.lumi_post_deliveries to service_role;
alter table public.lumi_post_deliveries enable row level security;

create table public.lumi_ad_views(id uuid primary key default gen_random_uuid(),player_id bigint not null references public.lumi_players(id),placement text not null,zone_id text not null default '12414832',completed_at timestamptz,created_at timestamptz not null default now(),used_game_run uuid);
grant all on public.lumi_ad_views to service_role;
alter table public.lumi_ad_views enable row level security;
create index lumi_ad_player on public.lumi_ad_views(player_id,created_at desc);

create table public.lumi_referral_rewards(referred_id bigint primary key references public.lumi_players(id),referrer_id bigint not null references public.lumi_players(id),coins numeric not null,created_at timestamptz not null default now());
grant all on public.lumi_referral_rewards to service_role;
alter table public.lumi_referral_rewards enable row level security;
create index lumi_reward_referrer on public.lumi_referral_rewards(referrer_id);

create table public.lumi_shop_orders (id uuid primary key default gen_random_uuid(), player_id bigint not null references public.lumi_players(id), product text not null check(product in ('box','attempts','boost')), ton_nano bigint not null check(ton_nano>0), reward jsonb not null, status text not null default 'pending' check(status in ('pending','paid','refunded')), charge_id text unique, created_at timestamptz not null default now(), updated_at timestamptz not null default now());
grant all on public.lumi_shop_orders to service_role;
alter table public.lumi_shop_orders enable row level security;
create policy shop_service_only on public.lumi_shop_orders for all to service_role using (true) with check (true);
create index lumi_shop_orders_player on public.lumi_shop_orders(player_id,created_at desc);
create function public.lumi_shop_touch() returns trigger language plpgsql set search_path=public as $$ begin new.updated_at=now(); return new; end $$;
create trigger lumi_shop_touch before update on public.lumi_shop_orders for each row execute function public.lumi_shop_touch();

create function public.lumi_save_state(p_id bigint,p_version integer,p_state jsonb) returns boolean language plpgsql set search_path=public as $$ begin update public.lumi_players set state=p_state,version=version+1 where id=p_id and version=p_version; return found; end $$;
revoke all on function public.lumi_save_state(bigint,integer,jsonb) from public,anon,authenticated;
grant execute on function public.lumi_save_state(bigint,integer,jsonb) to service_role;

create function public.lumi_finish_game(p_id bigint,p_run uuid,p_version integer,p_state jsonb,p_score integer) returns boolean language plpgsql set search_path=public as $$ begin perform 1 from public.lumi_players where id=p_id and version=p_version for update; if not found then return false; end if; update public.lumi_game_runs set score=p_score,finished_at=now() where id=p_run and player_id=p_id and finished_at is null; if not found then return false; end if; update public.lumi_players set state=p_state,version=version+1 where id=p_id; return true; end $$;
revoke all on function public.lumi_finish_game(bigint,uuid,integer,jsonb,integer) from public,anon,authenticated;
grant execute on function public.lumi_finish_game(bigint,uuid,integer,jsonb,integer) to service_role;

create function public.lumi_confirm_ad(p_view uuid) returns boolean language plpgsql set search_path = public as $$
declare player bigint; location text;
begin
 select player_id,placement into player,location from public.lumi_ad_views where id=p_view for update;
 if player is null then return false; end if;
 perform 1 from public.lumi_players where id=player for update;
 update public.lumi_ad_views set completed_at=now() where id=p_view and completed_at is null;
 if not found then return false; end if;
 update public.lumi_players set state=state || jsonb_build_object('adsWatched',coalesce((state->>'adsWatched')::integer,0)+1) || case when location='games' then jsonb_build_object('extraAttempts',coalesce((state->>'extraAttempts')::integer,0)+1) else '{}'::jsonb end,version=version+1 where id=player;
 return true;
end $$;
revoke all on function public.lumi_confirm_ad(uuid) from public,anon,authenticated;
grant execute on function public.lumi_confirm_ad(uuid) to service_role;

create function public.lumi_credit_referrals(p_referrer bigint,p_coin_price numeric) returns numeric language plpgsql set search_path=public as $$ declare added numeric; begin if p_coin_price is null or p_coin_price<=0 then return 0; end if; perform 1 from public.lumi_players where id=p_referrer for update; with fresh as (insert into public.lumi_referral_rewards(referred_id,referrer_id,coins) select id,p_referrer,floor(7/p_coin_price*10000)/10000 from public.lumi_players where referrer_id=p_referrer and verified_at is not null on conflict(referred_id) do nothing returning coins) select coalesce(sum(coins),0) into added from fresh; if added>0 then update public.lumi_players set state=jsonb_set(state,'{coins}',to_jsonb(coalesce((state->>'coins')::numeric,0)+added)),version=version+1 where id=p_referrer; end if; return added; end $$;
revoke all on function public.lumi_credit_referrals(bigint,numeric) from public,anon,authenticated;
grant execute on function public.lumi_credit_referrals(bigint,numeric) to service_role;

create function public.lumi_deliver_ton_shop(p_order uuid,p_player bigint,p_nano bigint,p_charge text) returns boolean language plpgsql set search_path=public as $$ declare o public.lumi_shop_orders; s jsonb; begin select * into o from public.lumi_shop_orders where id=p_order for update; if not found or o.player_id<>p_player or o.ton_nano<>p_nano then raise exception 'Invalid order'; end if; if o.status='paid' then return o.charge_id=p_charge; end if; if o.status<>'pending' then return false; end if; select state into s from public.lumi_players where id=p_player for update; if o.product='boost' then s=jsonb_set(s,'{boostUntil}',to_jsonb((extract(epoch from now())*1000)::bigint+86400000)); else s=jsonb_set(s,'{extraAttempts}',to_jsonb(coalesce((s->>'extraAttempts')::integer,0)+(o.reward->>'attempts')::integer)); end if; update public.lumi_players set state=s,version=version+1 where id=p_player; update public.lumi_shop_orders set status='paid',charge_id=p_charge where id=p_order; return true; end $$;
revoke all on function public.lumi_deliver_ton_shop(uuid,bigint,bigint,text) from public,anon,authenticated;
grant execute on function public.lumi_deliver_ton_shop(uuid,bigint,bigint,text) to service_role;

create function public.lumi_begin_arcade(p_player bigint, p_game text, p_seed bigint) returns uuid language plpgsql set search_path = public as $$
declare s jsonb; d text=to_char(now() at time zone 'UTC','YYYY-MM-DD'); used integer; extras integer; run uuid;
begin
 if p_game not in ('drop','memory','signal','sudoku','runner','flappy','snake','breakout','stack','shooter','rain','catch','whack','tiles','jumper','pong','asteroid','timing','lanes','plane','apple','plinko') then raise exception 'Unknown game'; end if;
 select state into s from public.lumi_players where id=p_player for update;
 if not found then raise exception 'Unknown player'; end if;
 used=case when s->>'attemptsDay'=d then coalesce((s->>'attemptsUsed')::integer,0) else 0 end;
 extras=coalesce((s->>'extraAttempts')::integer,0);
 if used>=3 then if extras<=0 then raise exception 'Daily attempts used'; end if; extras=extras-1; end if;
 s=s || jsonb_build_object('attemptsDay',d,'attemptsUsed',used+1,'extraAttempts',extras);
 update public.lumi_players set state=s,version=version+1 where id=p_player;
 insert into public.lumi_game_runs(player_id,game,seed) values(p_player,p_game,p_seed) returning id into run;
 return run;
end $$;
revoke all on function public.lumi_begin_arcade(bigint,text,bigint) from public, anon, authenticated;
grant execute on function public.lumi_begin_arcade(bigint,text,bigint) to service_role;

create function public.lumi_begin_video(p_player bigint, p_game text, p_seed bigint, p_ad uuid) returns uuid language plpgsql set search_path = public as $$
declare run uuid;
begin
 if p_game not in ('runner','flappy','snake','breakout','stack','shooter','rain','catch','whack','tiles','jumper','pong','asteroid','timing','lanes','plane','apple','plinko') then raise exception 'Unknown game'; end if;
 perform 1 from public.lumi_players where id=p_player for update;
 if not found then raise exception 'Unknown player'; end if;
 perform 1 from public.lumi_ad_views where id=p_ad and player_id=p_player and placement='games' and completed_at is not null and completed_at>now()-interval '15 minutes' and used_game_run is null for update;
 if not found then raise exception 'A fresh confirmed games ad is required'; end if;
 run=public.lumi_begin_arcade(p_player,p_game,p_seed);
 update public.lumi_ad_views set used_game_run=run where id=p_ad;
 return run;
end $$;
revoke all on function public.lumi_begin_video(bigint,text,bigint,uuid) from public, anon, authenticated;
grant execute on function public.lumi_begin_video(bigint,text,bigint,uuid) to service_role;

create table public.lumi_manual_requests (
  id uuid primary key default gen_random_uuid(),
  player_id bigint not null references public.lumi_players(id),
  kind text not null check (kind in ('fee','horse','withdrawal')),
  server_id text,
  wallet_address text,
  asset text check (asset is null or asset in ('X','GRAM')),
  amount numeric check (amount is null or amount > 0),
  ton_nano bigint check (ton_nano is null or ton_nano > 0),
  status text not null default 'pending' check (status in ('pending','paid','requested','completed','rejected')),
  charge_id text unique,
  admin_note text,
  fulfilled_at timestamptz,
  submitted_at timestamptz,
  wallet_reference text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
grant all on public.lumi_manual_requests to service_role;
alter table public.lumi_manual_requests enable row level security;
create policy manual_requests_service_only on public.lumi_manual_requests for all to service_role using (true) with check (true);
create index lumi_manual_requests_player on public.lumi_manual_requests(player_id,created_at desc);
create index lumi_manual_requests_review on public.lumi_manual_requests(status,created_at);
create function public.lumi_manual_requests_touch() returns trigger language plpgsql set search_path=public as $$ begin new.updated_at=now(); return new; end $$;
create trigger lumi_manual_requests_touch before update on public.lumi_manual_requests for each row execute function public.lumi_manual_requests_touch();

create function public.lumi_confirm_manual_payment(p_request uuid,p_player bigint,p_charge text) returns boolean language plpgsql set search_path=public as $$
declare r public.lumi_manual_requests;
begin
  if nullif(trim(p_charge),'') is null then return false; end if;
  select * into r from public.lumi_manual_requests where id=p_request for update;
  if not found or r.player_id<>p_player or r.kind not in ('fee','horse') then return false; end if;
  if r.status in ('paid','completed') then return r.charge_id=p_charge; end if;
  if r.status<>'pending' then return false; end if;
  if exists (select 1 from public.lumi_manual_requests where charge_id=p_charge and id<>p_request) then raise exception 'Payment already used'; end if;
  update public.lumi_manual_requests set status='paid',charge_id=p_charge where id=p_request;
  if r.kind='fee' then
    update public.lumi_players set state=jsonb_set(state,'{feePaid}','true'::jsonb),version=version+1 where id=p_player;
  end if;
  return true;
end $$;
revoke all on function public.lumi_confirm_manual_payment(uuid,bigint,text) from public,anon,authenticated;
grant execute on function public.lumi_confirm_manual_payment(uuid,bigint,text) to service_role;

create function public.lumi_request_withdrawal(p_player bigint,p_asset text,p_wallet text) returns uuid language plpgsql set search_path=public as $$
declare s jsonb; available numeric; request_id uuid;
begin
  if p_asset not in ('X','GRAM') or length(p_wallet)<20 or length(p_wallet)>120 then raise exception 'Invalid withdrawal details'; end if;
  select state into s from public.lumi_players where id=p_player for update;
  if not found then raise exception 'Unknown player'; end if;
  if coalesce((s->>'feePaid')::boolean,false) is not true then raise exception 'Wallet verification required'; end if;
  if coalesce(jsonb_array_length(coalesce(s->'serverPurchases','[]'::jsonb)),0)<1 then raise exception 'Horse ownership required'; end if;
  if coalesce((s->>'adsWatched')::integer,0)<2 then raise exception 'Two confirmed ads required'; end if;
  if exists (select 1 from public.lumi_manual_requests where player_id=p_player and kind='withdrawal' and status='requested') then raise exception 'A withdrawal is already pending'; end if;
  available=coalesce((s->>p_asset)::numeric,0);
  if (p_asset='X' and available<150) or (p_asset='GRAM' and available<=0) then raise exception 'Insufficient withdrawal balance'; end if;
  insert into public.lumi_manual_requests(player_id,kind,status,asset,amount,wallet_address) values(p_player,'withdrawal','requested',p_asset,available,p_wallet) returning id into request_id;
  s=jsonb_set(s,array[p_asset],to_jsonb(0::numeric));
  update public.lumi_players set state=s,version=version+1 where id=p_player;
  return request_id;
end $$;
revoke all on function public.lumi_request_withdrawal(bigint,text,text) from public,anon,authenticated;
grant execute on function public.lumi_request_withdrawal(bigint,text,text) to service_role;

create function public.lumi_finish_manual_request(p_request uuid,p_resolution text) returns boolean language plpgsql set search_path=public as $$
declare r public.lumi_manual_requests; s jsonb; purchases jsonb; purchase jsonb;
begin
  if p_resolution not in ('complete','reject') then return false; end if;
  select * into r from public.lumi_manual_requests where id=p_request for update;
  if not found then return false; end if;
  if p_resolution='complete' then
    if r.kind='horse' and r.status='paid' and r.server_id is not null then
      select state into s from public.lumi_players where id=r.player_id for update;
      purchases=coalesce(s->'serverPurchases','[]'::jsonb);
      if not exists (select 1 from jsonb_array_elements(purchases) item where item->>'serverId'=r.server_id) then
        purchase=jsonb_build_object('serverId',r.server_id,'boc',coalesce(r.charge_id,r.id::text),'submittedAt',(extract(epoch from r.created_at)*1000)::bigint);
        s=jsonb_set(s,'{serverPurchases}',purchases||jsonb_build_array(purchase));
        update public.lumi_players set state=s,version=version+1 where id=r.player_id;
      end if;
    elsif not (r.kind='withdrawal' and r.status='requested') then return false;
    end if;
    update public.lumi_manual_requests set status='completed',fulfilled_at=now() where id=p_request;
    return true;
  end if;
  if r.kind<>'withdrawal' or r.status<>'requested' then return false; end if;
  select state into s from public.lumi_players where id=r.player_id for update;
  s=jsonb_set(s,array[r.asset],to_jsonb(coalesce((s->>r.asset)::numeric,0)+r.amount));
  update public.lumi_players set state=s,version=version+1 where id=r.player_id;
  update public.lumi_manual_requests set status='rejected',fulfilled_at=now() where id=p_request;
  return true;
end $$;
revoke all on function public.lumi_finish_manual_request(uuid,text) from public,anon,authenticated;
grant execute on function public.lumi_finish_manual_request(uuid,text) to service_role;