create extension if not exists btree_gist;

drop table if exists order_item cascade;
drop table if exists guest_order cascade;
drop table if exists table_booking cascade;
drop table if exists dish cascade;
drop table if exists guest cascade;
drop table if exists dining_table cascade;
drop table if exists hall_zone cascade;

create table hall_zone (
    zone_id            bigint generated always as identity,
    name               text     not null,
    floor_number       smallint not null default 1,
    is_smoking_allowed boolean  not null default false,

    constraint pk_hall_zone primary key (zone_id),
    constraint uq_hall_zone_name unique (name),
    constraint ck_hall_zone_name_len check (length(trim(name)) between 2 and 60),
    constraint ck_hall_zone_floor check (floor_number between -1 and 5)
);

create table dining_table (
    table_id     bigint generated always as identity,
    zone_id      bigint         not null,
    table_number smallint       not null,
    seats_count  smallint       not null,
    min_deposit  numeric(12, 2) not null default 0.00,

    constraint pk_dining_table primary key (table_id),
    constraint uq_dining_table_number unique (table_number),
    constraint ck_dining_table_number check (table_number > 0),
    constraint ck_dining_table_seats check (seats_count between 1 and 20),
    constraint ck_dining_table_deposit check (min_deposit >= 0),
    constraint fk_dining_table_zone
        foreign key (zone_id) references hall_zone (zone_id)
        on delete restrict on update cascade
);

create table guest (
    guest_id      bigint generated always as identity,
    first_name    text        not null,
    last_name     text        not null,
    phone         text        not null,
    email         text        null,
    discount_pct  smallint    not null default 0,
    registered_at timestamptz not null default now(),

    constraint pk_guest primary key (guest_id),
    constraint uq_guest_phone unique (phone),
    constraint uq_guest_email unique (email),
    constraint ck_guest_first_name check (length(trim(first_name)) between 1 and 50),
    constraint ck_guest_last_name check (length(trim(last_name)) between 1 and 50),
    constraint ck_guest_phone_fmt check (phone ~ '^\+[1-9][0-9]{7,14}$'),
    constraint ck_guest_email_fmt check (email is null or email ~ '^[^@\s]+@[^@\s]+\.[^@\s]+$'),
    constraint ck_guest_discount check (discount_pct between 0 and 30)
);

create table dish (
    dish_id      bigint generated always as identity,
    title        text           not null,
    category     text           not null,
    price        numeric(12, 2) not null,
    weight_grams integer        not null,
    prep_minutes smallint       not null,
    is_available boolean        not null default true,

    constraint pk_dish primary key (dish_id),
    constraint uq_dish_title unique (title),
    constraint ck_dish_title_len check (length(trim(title)) between 2 and 100),
    constraint ck_dish_category check (category in ('starter', 'main', 'dessert', 'drink')),
    constraint ck_dish_price check (price > 0),
    constraint ck_dish_weight check (weight_grams between 10 and 5000),
    constraint ck_dish_prep check (prep_minutes between 0 and 180)
);

create table table_booking (
    booking_id   bigint generated always as identity,
    guest_id     bigint      not null,
    table_id     bigint      not null,
    period       tstzrange   not null,
    guests_count smallint    not null,
    status       text        not null default 'confirmed',
    comment      text        null,

    constraint pk_table_booking primary key (booking_id),
    constraint ck_table_booking_guests check (guests_count between 1 and 20),
    constraint ck_table_booking_status check (status in ('confirmed', 'completed', 'cancelled')),
    constraint ck_table_booking_period check (
        not isempty(period)
        and lower_inc(period)
        and not upper_inc(period)
    ),
    constraint fk_table_booking_guest
        foreign key (guest_id) references guest (guest_id)
        on delete restrict on update cascade,
    constraint fk_table_booking_table
        foreign key (table_id) references dining_table (table_id)
        on delete restrict on update cascade,
    constraint ex_table_booking_no_overlap
        exclude using gist (table_id with =, period with &&)
        where (status <> 'cancelled')
);

create table guest_order (
    order_id  bigint generated always as identity,
    table_id  bigint      not null,
    guest_id  bigint      null,
    opened_at timestamptz not null default now(),
    closed_at timestamptz null,
    status    text        not null default 'open',

    constraint pk_guest_order primary key (order_id),
    constraint ck_guest_order_status check (status in ('open', 'paid', 'cancelled')),
    constraint ck_guest_order_dates check (closed_at is null or closed_at >= opened_at),
    constraint fk_guest_order_table
        foreign key (table_id) references dining_table (table_id)
        on delete restrict on update cascade,
    constraint fk_guest_order_guest
        foreign key (guest_id) references guest (guest_id)
        on delete set null on update cascade
);

create table order_item (
    order_id   bigint         not null,
    dish_id    bigint         not null,
    quantity   smallint       not null,
    unit_price numeric(12, 2) not null,

    constraint pk_order_item primary key (order_id, dish_id),
    constraint ck_order_item_quantity check (quantity between 1 and 50),
    constraint ck_order_item_unit_price check (unit_price >= 0),
    constraint fk_order_item_order
        foreign key (order_id) references guest_order (order_id)
        on delete cascade on update cascade,
    constraint fk_order_item_dish
        foreign key (dish_id) references dish (dish_id)
        on delete restrict on update cascade
);

create index ix_dining_table_zone_id on dining_table (zone_id);
create index ix_table_booking_guest_id on table_booking (guest_id);
create index ix_table_booking_table_id on table_booking (table_id);
create index ix_guest_order_table_id on guest_order (table_id);
create index ix_guest_order_guest_id on guest_order (guest_id);
create index ix_order_item_dish_id on order_item (dish_id);
