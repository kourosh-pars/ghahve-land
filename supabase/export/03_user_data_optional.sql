-- ===========================================================================
--  OPTIONAL: user-owned rows (profiles, orders, order_items, cart, reviews)
--
--  WARNING: these rows reference auth.users. They only import cleanly if the
--  SAME user UUIDs already exist in the cloud project. Either:
--    a) create the users with identical ids:
--         const { data } = await supabase.auth.admin.createUser({
--           id: "<uuid-from-this-file>", email, password, email_confirm: true })
--    b) or skip this file (recommended for production) and start with fresh
--       orders; customers will get new orders under their new accounts.
--
--  After importing, promote your admin:
--    update public.profiles set is_admin = true where id = '<your-user-uuid>';
-- ===========================================================================

begin;

-- profile rows may already exist because public.handle_new_user() fired when
-- the auth users were (re)created; the exported values should win.
delete from public.cart_items;
delete from public.order_items;
delete from public.reviews;
delete from public.orders;
delete from public.contact_messages;
delete from public.profiles;

--
-- PostgreSQL database dump
--


-- Dumped from database version 17.12
-- Dumped by pg_dump version 17.12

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
-- Data for Name: cart_items; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.cart_items (id, user_id, product_id, weight_g, qty, created_at) FROM stdin;
7	e5367ded-490d-46d0-9b15-ac329147c7f1	fe98af10-28bb-48b0-b624-0f85bf3cf6e1	1000	1	2026-11-28 08:59:03.270523+00
\.


--
-- Data for Name: contact_messages; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.contact_messages (id, name, email, phone, subject, body, is_read, created_at) FROM stdin;
\.


--
-- Data for Name: orders; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.orders (id, user_id, status, total_amount, shipping_fee, payable_amount, authority, ref_id, address, created_at, status_history) FROM stdin;
e9282e46-9c09-4333-bfef-af21eed94c97	e5367ded-490d-46d0-9b15-ac329147c7f1	paid	420000	45000	465000	S000000000000000000000000000000128zl	23851601	{"city": "تهران", "phone": "09123456789", "address": "خیابان انقلاب، کوچه قهوه، پلاک ۱۰، واحد ۲", "province": "تهران", "full_name": "علی محمدی", "postal_code": ""}	2026-11-27 13:57:21.520252+00	[{"at": "2026-11-27T13:57:21.520252+00:00", "status": "paid"}]
82202471-0bf3-4a6b-8e48-559b8e2d3c73	b41b13f0-72eb-4fbd-be77-f0ced94f7234	delivered	150000	45000	195000	S000000000000000000000000000000wyrro	25218301	{"city": "شیراز", "phone": "09338484796", "address": "قدوسی غربی", "province": "فارس", "full_name": "اشکان صادقی", "postal_code": ""}	2026-11-28 08:42:20.22214+00	[{"at": "2026-11-28T08:42:20.22214+00:00", "status": "processing"}, {"at": "2026-11-28T08:54:47.042726+00:00", "status": "shipped"}, {"at": "2026-11-28T09:00:53.589925+00:00", "status": "delivered"}]
\.


--
-- Data for Name: order_items; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.order_items (id, order_id, product_id, name, weight_g, qty, unit_price, line_total) FROM stdin;
1	e9282e46-9c09-4333-bfef-af21eed94c97	\N	قهوه اتیوپی یرگاشف	250	1	225000	225000
2	e9282e46-9c09-4333-bfef-af21eed94c97	\N	قهوه کلمبیا سوپریمو	250	1	195000	195000
3	82202471-0bf3-4a6b-8e48-559b8e2d3c73	fe98af10-28bb-48b0-b624-0f85bf3cf6e1	کاپوچینو لترا ساده ۱.۵ کیلوگرم	1000	1	150000	150000
\.


--
-- Data for Name: profiles; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.profiles (id, full_name, phone, is_admin, created_at) FROM stdin;
e5367ded-490d-46d0-9b15-ac329147c7f1	مدیر فروشگاه	\N	t	2026-11-27 13:51:09.252966+00
b41b13f0-72eb-4fbd-be77-f0ced94f7234	اشکان صادقی	\N	f	2026-11-28 08:40:54.547557+00
\.


--
-- Data for Name: reviews; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.reviews (id, product_id, user_id, rating, comment, created_at) FROM stdin;
\.


--
-- Name: cart_items_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.cart_items_id_seq', 7, true);


--
-- Name: order_items_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.order_items_id_seq', 3, true);


--
-- PostgreSQL database dump complete
--



-- keep the identity counters in sync with the imported rows
select setval(
  pg_get_serial_sequence('public.order_items', 'id'),
  coalesce((select max(id) from public.order_items), 0) + 1,
  false
);
select setval(
  pg_get_serial_sequence('public.cart_items', 'id'),
  coalesce((select max(id) from public.cart_items), 0) + 1,
  false
);

commit;
