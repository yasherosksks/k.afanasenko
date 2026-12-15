--
-- PostgreSQL database dump
--

\restrict ygjbiW2h5B7UxiOTCOed95hY3DndcLFeiRVny8gKrmSiiWa2urqr8G1xCyfM3an

-- Dumped from database version 18.6
-- Dumped by pg_dump version 18.6

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET transaction_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

DROP DATABASE IF EXISTS "k.afanasenko";
--
-- Name: k.afanasenko; Type: DATABASE; Schema: -; Owner: -
--

CREATE DATABASE "k.afanasenko" WITH TEMPLATE = template0 ENCODING = 'UTF8' LOCALE_PROVIDER = libc LOCALE = 'Russian_Russia.1251';


\unrestrict ygjbiW2h5B7UxiOTCOed95hY3DndcLFeiRVny8gKrmSiiWa2urqr8G1xCyfM3an
\connect "k.afanasenko"
\restrict ygjbiW2h5B7UxiOTCOed95hY3DndcLFeiRVny8gKrmSiiWa2urqr8G1xCyfM3an

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET transaction_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

--
-- Name: btree_gist; Type: EXTENSION; Schema: -; Owner: -
--

CREATE EXTENSION IF NOT EXISTS btree_gist WITH SCHEMA public;


--
-- Name: EXTENSION btree_gist; Type: COMMENT; Schema: -; Owner: -
--

COMMENT ON EXTENSION btree_gist IS 'support for indexing common datatypes in GiST';


SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: dining_table; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.dining_table (
    table_id bigint NOT NULL,
    zone_id bigint NOT NULL,
    table_number smallint NOT NULL,
    seats_count smallint NOT NULL,
    min_deposit numeric(12,2) DEFAULT 0.00 NOT NULL,
    CONSTRAINT ck_dining_table_deposit CHECK ((min_deposit >= (0)::numeric)),
    CONSTRAINT ck_dining_table_number CHECK ((table_number > 0)),
    CONSTRAINT ck_dining_table_seats CHECK (((seats_count >= 1) AND (seats_count <= 20)))
);


--
-- Name: dining_table_table_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.dining_table ALTER COLUMN table_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.dining_table_table_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: dish; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.dish (
    dish_id bigint NOT NULL,
    title text NOT NULL,
    category text NOT NULL,
    price numeric(12,2) NOT NULL,
    weight_grams integer NOT NULL,
    prep_minutes smallint NOT NULL,
    is_available boolean DEFAULT true NOT NULL,
    CONSTRAINT ck_dish_category CHECK ((category = ANY (ARRAY['starter'::text, 'main'::text, 'dessert'::text, 'drink'::text]))),
    CONSTRAINT ck_dish_prep CHECK (((prep_minutes >= 0) AND (prep_minutes <= 180))),
    CONSTRAINT ck_dish_price CHECK ((price > (0)::numeric)),
    CONSTRAINT ck_dish_title_len CHECK (((length(TRIM(BOTH FROM title)) >= 2) AND (length(TRIM(BOTH FROM title)) <= 100))),
    CONSTRAINT ck_dish_weight CHECK (((weight_grams >= 10) AND (weight_grams <= 5000)))
);


--
-- Name: dish_dish_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.dish ALTER COLUMN dish_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.dish_dish_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: guest; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.guest (
    guest_id bigint NOT NULL,
    first_name text NOT NULL,
    last_name text NOT NULL,
    phone text NOT NULL,
    email text,
    discount_pct smallint DEFAULT 0 NOT NULL,
    registered_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT ck_guest_discount CHECK (((discount_pct >= 0) AND (discount_pct <= 30))),
    CONSTRAINT ck_guest_email_fmt CHECK (((email IS NULL) OR (email ~ '^[^@\s]+@[^@\s]+\.[^@\s]+$'::text))),
    CONSTRAINT ck_guest_first_name CHECK (((length(TRIM(BOTH FROM first_name)) >= 1) AND (length(TRIM(BOTH FROM first_name)) <= 50))),
    CONSTRAINT ck_guest_last_name CHECK (((length(TRIM(BOTH FROM last_name)) >= 1) AND (length(TRIM(BOTH FROM last_name)) <= 50))),
    CONSTRAINT ck_guest_phone_fmt CHECK ((phone ~ '^\+[1-9][0-9]{7,14}$'::text))
);


--
-- Name: guest_guest_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.guest ALTER COLUMN guest_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.guest_guest_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: guest_order; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.guest_order (
    order_id bigint NOT NULL,
    table_id bigint NOT NULL,
    guest_id bigint,
    opened_at timestamp with time zone DEFAULT now() NOT NULL,
    closed_at timestamp with time zone,
    status text DEFAULT 'open'::text NOT NULL,
    CONSTRAINT ck_guest_order_dates CHECK (((closed_at IS NULL) OR (closed_at >= opened_at))),
    CONSTRAINT ck_guest_order_status CHECK ((status = ANY (ARRAY['open'::text, 'paid'::text, 'cancelled'::text])))
);


--
-- Name: guest_order_order_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.guest_order ALTER COLUMN order_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.guest_order_order_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: hall_zone; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.hall_zone (
    zone_id bigint NOT NULL,
    name text NOT NULL,
    floor_number smallint DEFAULT 1 NOT NULL,
    is_smoking_allowed boolean DEFAULT false NOT NULL,
    CONSTRAINT ck_hall_zone_floor CHECK (((floor_number >= '-1'::integer) AND (floor_number <= 5))),
    CONSTRAINT ck_hall_zone_name_len CHECK (((length(TRIM(BOTH FROM name)) >= 2) AND (length(TRIM(BOTH FROM name)) <= 60)))
);


--
-- Name: hall_zone_zone_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.hall_zone ALTER COLUMN zone_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.hall_zone_zone_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: order_item; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.order_item (
    order_id bigint NOT NULL,
    dish_id bigint NOT NULL,
    quantity smallint NOT NULL,
    unit_price numeric(12,2) NOT NULL,
    CONSTRAINT ck_order_item_quantity CHECK (((quantity >= 1) AND (quantity <= 50))),
    CONSTRAINT ck_order_item_unit_price CHECK ((unit_price >= (0)::numeric))
);


--
-- Name: table_booking; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.table_booking (
    booking_id bigint NOT NULL,
    guest_id bigint NOT NULL,
    table_id bigint NOT NULL,
    period tstzrange NOT NULL,
    guests_count smallint NOT NULL,
    status text DEFAULT 'confirmed'::text NOT NULL,
    comment text,
    CONSTRAINT ck_table_booking_guests CHECK (((guests_count >= 1) AND (guests_count <= 20))),
    CONSTRAINT ck_table_booking_period CHECK (((NOT isempty(period)) AND lower_inc(period) AND (NOT upper_inc(period)))),
    CONSTRAINT ck_table_booking_status CHECK ((status = ANY (ARRAY['confirmed'::text, 'completed'::text, 'cancelled'::text])))
);


--
-- Name: table_booking_booking_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.table_booking ALTER COLUMN booking_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.table_booking_booking_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Data for Name: dining_table; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.dining_table (table_id, zone_id, table_number, seats_count, min_deposit) FROM stdin;
1	1	101	2	0.00
2	1	102	4	0.00
3	1	103	4	2000.00
4	2	201	2	0.00
5	2	202	6	3000.00
6	3	301	4	5000.00
7	4	401	10	15000.00
8	5	501	4	4000.00
9	6	601	1	0.00
10	8	801	12	20000.00
\.


--
-- Data for Name: dish; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.dish (dish_id, title, category, price, weight_grams, prep_minutes, is_available) FROM stdin;
1	Beef Carpaccio	starter	890.00	140	10	t
2	Caesar Salad with Shrimp	starter	760.00	230	12	t
3	Bruschetta with Salmon	starter	640.00	160	8	t
4	Burrata with Tomatoes	starter	950.00	250	7	f
5	Ribeye Steak	main	3200.00	350	25	t
6	Grilled Sea Bass	main	1850.00	280	20	t
7	Duck Confit	main	1690.00	320	22	t
8	Truffle Risotto	main	1290.00	300	18	t
9	Carbonara Pasta	main	820.00	310	15	t
10	Tiramisu Classic	dessert	540.00	150	5	t
11	Chocolate Fondant	dessert	620.00	170	15	t
12	Cheesecake New York	dessert	510.00	160	5	t
13	Espresso	drink	220.00	40	2	t
14	Cappuccino	drink	310.00	180	3	t
15	Fresh Orange Juice	drink	450.00	250	4	t
16	Still Mineral Water	drink	290.00	500	0	t
\.


--
-- Data for Name: guest; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.guest (guest_id, first_name, last_name, phone, email, discount_pct, registered_at) FROM stdin;
1	Anna	Smirnova	+79111000001	anna.smirnova@example.com	10	2025-01-10 12:15:00+03
2	Dmitry	Volkov	+79111000002	d.volkov@example.com	5	2025-01-14 18:40:00+03
3	Elena	Kuznetsova	+79111000003	\N	0	2025-02-02 14:20:00+03
4	Maxim	Popov	+79111000004	max.popov@example.com	15	2025-02-11 20:05:00+03
5	Olga	Sokolova	+79111000005	olga.s@example.com	0	2025-02-19 13:10:00+03
6	Ivan	Lebedev	+79111000006	\N	5	2025-03-01 19:30:00+03
7	Maria	Kozlova	+79111000007	maria.kozlova@example.com	20	2025-03-08 17:00:00+03
8	Sergey	Novikov	+79111000008	s.novikov@example.com	0	2025-03-15 21:10:00+03
9	Natalia	Morozova	+79111000009	n.morozova@example.com	10	2025-03-22 15:45:00+03
10	Alexey	Petrov	+79111000010	\N	0	2025-04-03 12:50:00+03
11	Tatiana	Vasilieva	+79111000011	t.vasilieva@example.com	30	2025-04-10 19:00:00+03
12	Pavel	Zaytsev	+79111000012	pavel.z@example.com	5	2025-04-18 16:30:00+03
13	Irina	Solovieva	+79111000013	irina.sol@example.com	10	2025-05-01 14:00:00+03
14	Andrey	Borisov	+79111000014	\N	0	2025-05-09 20:20:00+03
15	Ksenia	Yakovleva	+79111000015	ksenia.ya@example.com	15	2025-05-14 18:10:00+03
16	Roman	Grigoriev	+79111000016	roman.g@example.com	0	2025-05-20 11:30:00+03
\.


--
-- Data for Name: guest_order; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.guest_order (order_id, table_id, guest_id, opened_at, closed_at, status) FROM stdin;
1	1	1	2025-06-01 18:10:00+03	2025-06-01 19:50:00+03	paid
2	2	2	2025-06-01 19:15:00+03	2025-06-01 21:20:00+03	paid
3	6	3	2025-06-02 20:10:00+03	2025-06-02 22:45:00+03	paid
4	7	4	2025-06-03 19:10:00+03	2025-06-03 22:50:00+03	paid
5	1	1	2025-06-05 18:05:00+03	2025-06-05 19:55:00+03	paid
6	7	7	2025-06-06 19:15:00+03	2025-06-06 22:15:00+03	paid
7	9	\N	2025-06-07 13:10:00+03	2025-06-07 13:45:00+03	paid
8	4	6	2025-06-07 15:00:00+03	2025-06-07 16:10:00+03	cancelled
9	3	8	2025-06-07 18:40:00+03	\N	open
10	8	15	2025-06-09 20:05:00+03	\N	open
\.


--
-- Data for Name: hall_zone; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.hall_zone (zone_id, name, floor_number, is_smoking_allowed) FROM stdin;
1	Main Hall	1	f
2	Summer Veranda	1	t
3	Panoramic Terrace	2	t
4	VIP Lounge	2	f
5	Fireplace Room	1	f
6	Bar Counter Area	1	f
7	Winter Garden	2	f
8	Banquet Hall	2	f
9	Basement Cellar	-1	f
\.


--
-- Data for Name: order_item; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.order_item (order_id, dish_id, quantity, unit_price) FROM stdin;
1	1	1	890.00
1	6	1	1850.00
1	14	2	310.00
2	2	2	760.00
2	9	2	820.00
2	10	2	540.00
3	3	2	640.00
3	5	2	3200.00
3	11	2	620.00
3	16	2	290.00
4	1	4	890.00
4	5	4	3200.00
4	7	2	1690.00
4	13	6	220.00
5	8	1	1290.00
5	15	2	450.00
6	2	3	760.00
6	6	4	1850.00
6	12	4	510.00
6	16	3	290.00
7	13	1	220.00
7	10	1	540.00
8	9	1	820.00
9	1	2	890.00
9	7	2	1690.00
10	3	1	640.00
10	8	2	1290.00
\.


--
-- Data for Name: table_booking; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.table_booking (booking_id, guest_id, table_id, period, guests_count, status, comment) FROM stdin;
1	1	1	["2025-06-01 18:00:00+03","2025-06-01 20:00:00+03")	2	completed	Window seat please
2	2	2	["2025-06-01 19:00:00+03","2025-06-01 21:30:00+03")	4	completed	\N
3	3	6	["2025-06-02 20:00:00+03","2025-06-02 23:00:00+03")	3	completed	Birthday dinner
4	4	7	["2025-06-03 19:00:00+03","2025-06-03 23:00:00+03")	8	completed	Business meeting
5	5	4	["2025-06-04 14:00:00+03","2025-06-04 16:00:00+03")	2	cancelled	Plans changed
6	1	1	["2025-06-05 18:00:00+03","2025-06-05 20:00:00+03")	2	completed	\N
7	7	7	["2025-06-06 19:00:00+03","2025-06-06 22:30:00+03")	9	completed	Anniversary
8	8	3	["2025-06-07 18:30:00+03","2025-06-07 20:30:00+03")	4	confirmed	\N
9	11	10	["2025-06-08 17:00:00+03","2025-06-08 22:00:00+03")	12	confirmed	Corporate banquet
10	15	8	["2025-06-09 20:00:00+03","2025-06-09 22:00:00+03")	4	confirmed	Quiet corner
\.


--
-- Name: dining_table_table_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.dining_table_table_id_seq', 10, true);


--
-- Name: dish_dish_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.dish_dish_id_seq', 16, true);


--
-- Name: guest_guest_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.guest_guest_id_seq', 16, true);


--
-- Name: guest_order_order_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.guest_order_order_id_seq', 10, true);


--
-- Name: hall_zone_zone_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.hall_zone_zone_id_seq', 9, true);


--
-- Name: table_booking_booking_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.table_booking_booking_id_seq', 10, true);


--
-- Name: table_booking ex_table_booking_no_overlap; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.table_booking
    ADD CONSTRAINT ex_table_booking_no_overlap EXCLUDE USING gist (table_id WITH =, period WITH &&) WHERE ((status <> 'cancelled'::text));


--
-- Name: dining_table pk_dining_table; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.dining_table
    ADD CONSTRAINT pk_dining_table PRIMARY KEY (table_id);


--
-- Name: dish pk_dish; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.dish
    ADD CONSTRAINT pk_dish PRIMARY KEY (dish_id);


--
-- Name: guest pk_guest; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.guest
    ADD CONSTRAINT pk_guest PRIMARY KEY (guest_id);


--
-- Name: guest_order pk_guest_order; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.guest_order
    ADD CONSTRAINT pk_guest_order PRIMARY KEY (order_id);


--
-- Name: hall_zone pk_hall_zone; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.hall_zone
    ADD CONSTRAINT pk_hall_zone PRIMARY KEY (zone_id);


--
-- Name: order_item pk_order_item; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.order_item
    ADD CONSTRAINT pk_order_item PRIMARY KEY (order_id, dish_id);


--
-- Name: table_booking pk_table_booking; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.table_booking
    ADD CONSTRAINT pk_table_booking PRIMARY KEY (booking_id);


--
-- Name: dining_table uq_dining_table_number; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.dining_table
    ADD CONSTRAINT uq_dining_table_number UNIQUE (table_number);


--
-- Name: dish uq_dish_title; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.dish
    ADD CONSTRAINT uq_dish_title UNIQUE (title);


--
-- Name: guest uq_guest_email; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.guest
    ADD CONSTRAINT uq_guest_email UNIQUE (email);


--
-- Name: guest uq_guest_phone; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.guest
    ADD CONSTRAINT uq_guest_phone UNIQUE (phone);


--
-- Name: hall_zone uq_hall_zone_name; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.hall_zone
    ADD CONSTRAINT uq_hall_zone_name UNIQUE (name);


--
-- Name: ix_dining_table_zone_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_dining_table_zone_id ON public.dining_table USING btree (zone_id);


--
-- Name: ix_guest_order_guest_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_guest_order_guest_id ON public.guest_order USING btree (guest_id);


--
-- Name: ix_guest_order_table_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_guest_order_table_id ON public.guest_order USING btree (table_id);


--
-- Name: ix_order_item_dish_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_order_item_dish_id ON public.order_item USING btree (dish_id);


--
-- Name: ix_table_booking_guest_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_table_booking_guest_id ON public.table_booking USING btree (guest_id);


--
-- Name: ix_table_booking_table_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_table_booking_table_id ON public.table_booking USING btree (table_id);


--
-- Name: dining_table fk_dining_table_zone; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.dining_table
    ADD CONSTRAINT fk_dining_table_zone FOREIGN KEY (zone_id) REFERENCES public.hall_zone(zone_id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: guest_order fk_guest_order_guest; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.guest_order
    ADD CONSTRAINT fk_guest_order_guest FOREIGN KEY (guest_id) REFERENCES public.guest(guest_id) ON UPDATE CASCADE ON DELETE SET NULL;


--
-- Name: guest_order fk_guest_order_table; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.guest_order
    ADD CONSTRAINT fk_guest_order_table FOREIGN KEY (table_id) REFERENCES public.dining_table(table_id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: order_item fk_order_item_dish; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.order_item
    ADD CONSTRAINT fk_order_item_dish FOREIGN KEY (dish_id) REFERENCES public.dish(dish_id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: order_item fk_order_item_order; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.order_item
    ADD CONSTRAINT fk_order_item_order FOREIGN KEY (order_id) REFERENCES public.guest_order(order_id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: table_booking fk_table_booking_guest; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.table_booking
    ADD CONSTRAINT fk_table_booking_guest FOREIGN KEY (guest_id) REFERENCES public.guest(guest_id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: table_booking fk_table_booking_table; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.table_booking
    ADD CONSTRAINT fk_table_booking_table FOREIGN KEY (table_id) REFERENCES public.dining_table(table_id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- PostgreSQL database dump complete
--

\unrestrict ygjbiW2h5B7UxiOTCOed95hY3DndcLFeiRVny8gKrmSiiWa2urqr8G1xCyfM3an

