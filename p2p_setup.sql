-- ========================================================
-- PRIDE P2P ESCROW SYSTEM - DATABASE SCHEMA
-- ========================================================

-- 1. Tabela de Profiles (Segurança KYC In-Game)
create table profiles (
  id uuid references auth.users on delete cascade primary key,
  ingame_name text unique not null,
  pix_key text not null, -- Chave PIX obrigatória para receber
  pix_type text not null, -- 'CPF', 'EMAIL', 'TELEFONE', 'ALEATORIA'
  reputation_score integer default 100, -- Sistema de Estrelas/Confiança
  total_trades integer default 0,
  created_at timestamp with time zone default timezone('utc'::text, now()) not null
);

-- Ativar RLS (Segurança de Proteção)
alter table profiles enable row level security;
create policy "Usuarios podem ver qualquer perfil" on profiles for select using (true);
create policy "Usuario pode editar seu proprio perfil" on profiles for update using (auth.uid() = id);
create policy "Usuario pode criar seu proprio perfil" on profiles for insert with check (auth.uid() = id);

-- 2. Tabela de Anúncios no Balcão (Listings)
create table p2p_listings (
  id uuid default uuid_generate_v4() primary key,
  seller_id uuid references profiles(id) on delete cascade not null,
  amount_pc integer not null check (amount_pc > 0), -- Quantidade de Pride Coins
  price_brl numeric(10, 2) not null check (price_brl > 0), -- Preço Total do Anúncio em BRL/PIX
  is_active boolean default true, -- Se falso, anúncio foi pausado pelo criador
  is_locked boolean default false, -- Fica TRUE no segundo em que alguem clica "Comprar" 
  created_at timestamp with time zone default timezone('utc'::text, now()) not null
);

alter table p2p_listings enable row level security;
create policy "Todos veem anuncios ativos" on p2p_listings for select using (is_active = true and is_locked = false);
create policy "Vendedor ve seus anuncios" on p2p_listings for select using (auth.uid() = seller_id);
create policy "Vendedor cria anuncio" on p2p_listings for insert with check (auth.uid() = seller_id);
create policy "Vendedor pausa anuncio" on p2p_listings for update using (auth.uid() = seller_id);

-- 3. A Sala de Escrow (Máquina de Ouro)
create table p2p_contracts (
  id uuid default uuid_generate_v4() primary key,
  listing_id uuid references p2p_listings(id) not null,
  seller_id uuid references profiles(id) not null,
  buyer_id uuid references profiles(id) not null,
  
  -- STATUS FINANCEIROS CRÍTICOS:
  -- 'AWAITING_PAYMENT' : Comprador precisa mandar o print do PIX no chat/upload
  -- 'PAYMENT_DEPOSITED': O Admin do Site e o Comprador deram Ok. Dinheiro seguro. 
  -- 'AWAITING_GAME_TRADE': Vendedor precisa entrar no Lineage e dropar as moedas pro comprador.
  -- 'TRADE_CONFIRMED'  : Os dois validaram que a PrideCoin foi pra bolsa do Comprador.
  -- 'COMPLETED'        : O Site pega o dinheiro em deposito e envia (PIX) pro Vendedor. The end.
  -- 'DISPUTED'         : Modo Tribunal Ativado (Alguém tentou aplicar o golpe).
  status text not null default 'AWAITING_PAYMENT', 
  
  -- Campos de auditoria em milissegundos
  payment_proof_url text, -- Foto do Comprovante de Pagamento PIX
  delivery_proof_url text, -- Foto/Video (Upload Nvidia) do Trade Habilitado In-game
  
  created_at timestamp with time zone default timezone('utc'::text, now()) not null,
  completed_at timestamp with time zone
);

alter table p2p_contracts enable row level security;
create policy "Comprador ou Vendedor enxergam apenas o PROPRIO contrato" 
  on p2p_contracts for select 
  using (auth.uid() = buyer_id or auth.uid() = seller_id);

-- O Insert é do Comprador que está locando (Comprando a listing)
create policy "Comprador cria o contrato" 
  on p2p_contracts for insert 
  with check (auth.uid() = buyer_id);

create policy "As partes atualizam dados" 
  on p2p_contracts for update 
  using (auth.uid() = buyer_id or auth.uid() = seller_id);
  
-- ========================================================
-- ATIVANDO O MODO MULTIPLAYER (REALTIME DO WEBSOCKET)
-- Isso faz a tela do Escrow brilhar vermelha pra quem não pagou 
-- e brilhar verde pros 2 lados no EXATO milisegundo que as ações acontecem
-- ========================================================
alter publication supabase_realtime add table p2p_contracts;
alter publication supabase_realtime add table p2p_listings;
