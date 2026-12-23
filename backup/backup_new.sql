--
-- PostgreSQL database dump
--

\restrict SDa9Bj8Ac4mNskkyhU6JmOB5dmjdoVf3j58KA4Vbsb01EuuZsIyY2OjNOaCjv9y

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

ALTER TABLE IF EXISTS ONLY public.section DROP CONSTRAINT IF EXISTS section_building_id_fkey;
ALTER TABLE IF EXISTS ONLY public.personal_account DROP CONSTRAINT IF EXISTS personal_account_apartment_id_fkey;
ALTER TABLE IF EXISTS ONLY public.ownership DROP CONSTRAINT IF EXISTS ownership_owner_id_fkey;
ALTER TABLE IF EXISTS ONLY public.ownership DROP CONSTRAINT IF EXISTS ownership_apartment_id_fkey;
ALTER TABLE IF EXISTS ONLY public.financial_transactions DROP CONSTRAINT IF EXISTS financial_transactions_pa_id_fkey;
ALTER TABLE IF EXISTS ONLY public.building DROP CONSTRAINT IF EXISTS building_association_id_fkey;
ALTER TABLE IF EXISTS ONLY public.apartment DROP CONSTRAINT IF EXISTS apartment_section_id_fkey;
DROP TRIGGER IF EXISTS date_trigger ON public.financial_transactions;
DROP INDEX IF EXISTS public.idx_section_building_id;
DROP INDEX IF EXISTS public.idx_personal_account_apartment_id;
DROP INDEX IF EXISTS public.idx_ownership_owner_id;
DROP INDEX IF EXISTS public.idx_ownership_apartment_id;
DROP INDEX IF EXISTS public.idx_financial_transactions_pa_id;
DROP INDEX IF EXISTS public.idx_building_association_id;
DROP INDEX IF EXISTS public.idx_apartment_section_id;
ALTER TABLE IF EXISTS ONLY public.section DROP CONSTRAINT IF EXISTS section_pkey;
ALTER TABLE IF EXISTS ONLY public.personal_account DROP CONSTRAINT IF EXISTS personal_account_pkey;
ALTER TABLE IF EXISTS ONLY public.personal_account DROP CONSTRAINT IF EXISTS personal_account_pa_number_key;
ALTER TABLE IF EXISTS ONLY public.ownership DROP CONSTRAINT IF EXISTS ownership_pkey;
ALTER TABLE IF EXISTS ONLY public.owner DROP CONSTRAINT IF EXISTS owner_pkey;
ALTER TABLE IF EXISTS ONLY public.owner DROP CONSTRAINT IF EXISTS owner_phone_key;
ALTER TABLE IF EXISTS ONLY public.owner DROP CONSTRAINT IF EXISTS owner_email_key;
ALTER TABLE IF EXISTS ONLY public.financial_transactions DROP CONSTRAINT IF EXISTS financial_transactions_pkey;
ALTER TABLE IF EXISTS ONLY public.building DROP CONSTRAINT IF EXISTS building_pkey;
ALTER TABLE IF EXISTS ONLY public.associations DROP CONSTRAINT IF EXISTS associations_registered_address_key;
ALTER TABLE IF EXISTS ONLY public.associations DROP CONSTRAINT IF EXISTS associations_pkey;
ALTER TABLE IF EXISTS ONLY public.associations DROP CONSTRAINT IF EXISTS associations_name_key;
ALTER TABLE IF EXISTS ONLY public.associations DROP CONSTRAINT IF EXISTS associations_edrpou_key;
ALTER TABLE IF EXISTS ONLY public.apartment DROP CONSTRAINT IF EXISTS apartment_pkey;
ALTER TABLE IF EXISTS public.section ALTER COLUMN section_id DROP DEFAULT;
ALTER TABLE IF EXISTS public.personal_account ALTER COLUMN pa_id DROP DEFAULT;
ALTER TABLE IF EXISTS public.ownership ALTER COLUMN ownership_id DROP DEFAULT;
ALTER TABLE IF EXISTS public.owner ALTER COLUMN owner_id DROP DEFAULT;
ALTER TABLE IF EXISTS public.financial_transactions ALTER COLUMN finances_id DROP DEFAULT;
ALTER TABLE IF EXISTS public.building ALTER COLUMN building_id DROP DEFAULT;
ALTER TABLE IF EXISTS public.associations ALTER COLUMN association_id DROP DEFAULT;
ALTER TABLE IF EXISTS public.apartment ALTER COLUMN apartment_id DROP DEFAULT;
DROP SEQUENCE IF EXISTS public.section_section_id_seq;
DROP TABLE IF EXISTS public.section;
DROP SEQUENCE IF EXISTS public.personal_account_pa_id_seq;
DROP TABLE IF EXISTS public.personal_account;
DROP SEQUENCE IF EXISTS public.ownership_ownership_id_seq;
DROP TABLE IF EXISTS public.ownership;
DROP SEQUENCE IF EXISTS public.owner_owner_id_seq;
DROP TABLE IF EXISTS public.owner;
DROP SEQUENCE IF EXISTS public.financial_transactions_finances_id_seq;
DROP TABLE IF EXISTS public.financial_transactions;
DROP SEQUENCE IF EXISTS public.building_building_id_seq;
DROP TABLE IF EXISTS public.building;
DROP SEQUENCE IF EXISTS public.associations_association_id_seq;
DROP TABLE IF EXISTS public.associations;
DROP SEQUENCE IF EXISTS public.apartment_apartment_id_seq;
DROP TABLE IF EXISTS public.apartment;
DROP FUNCTION IF EXISTS public.set_date();
--
-- Name: set_date(); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.set_date() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN
IF NEW.date IS NULL THEN
NEW.date := CURRENT_DATE;
END IF;
RETURN NEW;
END;
$$;


ALTER FUNCTION public.set_date() OWNER TO postgres;

SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: apartment; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.apartment (
    apartment_id integer NOT NULL,
    number integer,
    floor integer,
    type character varying(20),
    area numeric(20,2),
    section_id integer,
    CONSTRAINT apartment_area_check CHECK ((area > (0)::numeric))
);


ALTER TABLE public.apartment OWNER TO postgres;

--
-- Name: apartment_apartment_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.apartment_apartment_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.apartment_apartment_id_seq OWNER TO postgres;

--
-- Name: apartment_apartment_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.apartment_apartment_id_seq OWNED BY public.apartment.apartment_id;


--
-- Name: associations; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.associations (
    association_id integer NOT NULL,
    name character varying(100) NOT NULL,
    registered_address character varying(500) NOT NULL,
    edrpou character varying(20) NOT NULL
);


ALTER TABLE public.associations OWNER TO postgres;

--
-- Name: associations_association_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.associations_association_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.associations_association_id_seq OWNER TO postgres;

--
-- Name: associations_association_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.associations_association_id_seq OWNED BY public.associations.association_id;


--
-- Name: building; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.building (
    building_id integer NOT NULL,
    address character varying(500),
    association_id integer
);


ALTER TABLE public.building OWNER TO postgres;

--
-- Name: building_building_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.building_building_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.building_building_id_seq OWNER TO postgres;

--
-- Name: building_building_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.building_building_id_seq OWNED BY public.building.building_id;


--
-- Name: financial_transactions; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.financial_transactions (
    finances_id integer NOT NULL,
    type character varying(20),
    appointment character varying(20),
    sum numeric(20,2),
    date date,
    pa_id integer,
    CONSTRAINT financial_transactions_sum_check CHECK ((sum > (0)::numeric))
);


ALTER TABLE public.financial_transactions OWNER TO postgres;

--
-- Name: financial_transactions_finances_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.financial_transactions_finances_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.financial_transactions_finances_id_seq OWNER TO postgres;

--
-- Name: financial_transactions_finances_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.financial_transactions_finances_id_seq OWNED BY public.financial_transactions.finances_id;


--
-- Name: owner; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.owner (
    owner_id integer NOT NULL,
    surname character varying(30) NOT NULL,
    first_name character varying(30) NOT NULL,
    patronymic character varying(30) NOT NULL,
    phone character varying(20) NOT NULL,
    email character varying(50) NOT NULL,
    password text NOT NULL,
    role character varying
);


ALTER TABLE public.owner OWNER TO postgres;

--
-- Name: owner_owner_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.owner_owner_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.owner_owner_id_seq OWNER TO postgres;

--
-- Name: owner_owner_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.owner_owner_id_seq OWNED BY public.owner.owner_id;


--
-- Name: ownership; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.ownership (
    ownership_id integer NOT NULL,
    owner_id integer,
    apartment_id integer,
    part numeric
);


ALTER TABLE public.ownership OWNER TO postgres;

--
-- Name: ownership_ownership_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.ownership_ownership_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.ownership_ownership_id_seq OWNER TO postgres;

--
-- Name: ownership_ownership_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.ownership_ownership_id_seq OWNED BY public.ownership.ownership_id;


--
-- Name: personal_account; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.personal_account (
    pa_id integer NOT NULL,
    pa_number integer,
    balance numeric(20,2) DEFAULT 0.00 NOT NULL,
    apartment_id integer
);


ALTER TABLE public.personal_account OWNER TO postgres;

--
-- Name: personal_account_pa_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.personal_account_pa_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.personal_account_pa_id_seq OWNER TO postgres;

--
-- Name: personal_account_pa_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.personal_account_pa_id_seq OWNED BY public.personal_account.pa_id;


--
-- Name: section; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.section (
    section_id integer NOT NULL,
    number integer,
    building_id integer
);


ALTER TABLE public.section OWNER TO postgres;

--
-- Name: section_section_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.section_section_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.section_section_id_seq OWNER TO postgres;

--
-- Name: section_section_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.section_section_id_seq OWNED BY public.section.section_id;


--
-- Name: apartment apartment_id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.apartment ALTER COLUMN apartment_id SET DEFAULT nextval('public.apartment_apartment_id_seq'::regclass);


--
-- Name: associations association_id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.associations ALTER COLUMN association_id SET DEFAULT nextval('public.associations_association_id_seq'::regclass);


--
-- Name: building building_id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.building ALTER COLUMN building_id SET DEFAULT nextval('public.building_building_id_seq'::regclass);


--
-- Name: financial_transactions finances_id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.financial_transactions ALTER COLUMN finances_id SET DEFAULT nextval('public.financial_transactions_finances_id_seq'::regclass);


--
-- Name: owner owner_id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.owner ALTER COLUMN owner_id SET DEFAULT nextval('public.owner_owner_id_seq'::regclass);


--
-- Name: ownership ownership_id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.ownership ALTER COLUMN ownership_id SET DEFAULT nextval('public.ownership_ownership_id_seq'::regclass);


--
-- Name: personal_account pa_id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.personal_account ALTER COLUMN pa_id SET DEFAULT nextval('public.personal_account_pa_id_seq'::regclass);


--
-- Name: section section_id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.section ALTER COLUMN section_id SET DEFAULT nextval('public.section_section_id_seq'::regclass);


--
-- Data for Name: apartment; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.apartment (apartment_id, number, floor, type, area, section_id) FROM stdin;
1	10	1	однокімнатна	33.00	1
2	11	1	двокімнатна	45.00	1
3	12	1	трьохкімнатна	60.00	1
4	13	2	однокімнатна	33.00	1
5	14	2	двокімнатна	45.00	1
6	15	3	трьохкімнатна	60.00	1
7	16	3	однокімнатна	36.00	1
8	17	3	двокімнатна	40.00	1
9	18	4	трьохкімнатна	58.00	1
10	19	4	однокімнатна	35.00	1
11	20	4	двокімнатна	45.00	1
12	21	4	трьохкімнатна	62.00	1
13	22	1	однокімнатна	30.00	2
14	23	1	двокімнатна	48.00	2
15	24	1	трьохкімнатна	65.00	2
16	25	2	однокімнатна	33.00	2
17	26	2	двокімнатна	43.00	2
18	27	3	трьохкімнатна	63.00	2
19	28	3	однокімнатна	36.00	2
20	29	3	двокімнатна	50.00	2
21	30	4	трьохкімнатна	58.00	2
22	31	4	однокімнатна	33.00	2
23	32	4	двокімнатна	48.00	2
24	33	4	трьохкімнатна	62.00	2
25	34	1	однокімнатна	30.00	3
26	35	1	двокімнатна	40.00	3
27	36	1	трьохкімнатна	60.00	3
28	37	2	однокімнатна	30.00	3
29	38	2	двокімнатна	45.00	3
30	39	3	трьохкімнатна	58.00	3
31	40	3	однокімнатна	33.00	3
32	41	3	двокімнатна	45.00	3
33	42	4	трьохкімнатна	58.00	3
34	43	4	однокімнатна	33.00	3
35	44	4	двокімнатна	48.00	3
36	45	4	трьохкімнатна	58.00	3
37	4	1	двокімнатна	48.00	4
38	5	1	двокімнатна	50.00	4
39	6	1	трьохкімнатна	60.00	4
40	7	2	двокімнатна	50.00	4
41	8	2	двокімнатна	50.00	5
42	9	2	трьохкімнатна	58.00	5
43	10	3	двокімнатна	50.00	5
44	11	3	двокімнатна	50.00	5
45	12	3	трьохкімнатна	65.00	6
46	13	4	двокімнатна	55.00	6
47	14	4	двокімнатна	48.00	6
48	15	4	трьохкімнатна	60.00	6
49	1	1	двокімнатна	55.00	7
50	2	1	двокімнатна	48.00	7
51	3	1	трьохкімнатна	65.00	7
52	4	1	трьохкімнатна	66.00	7
53	5	2	двокімнатна	55.00	8
54	6	2	двокімнатна	48.00	8
55	7	2	трьохкімнатна	65.00	8
56	8	2	трьохкімнатна	66.00	8
\.


--
-- Data for Name: associations; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.associations (association_id, name, registered_address, edrpou) FROM stdin;
1	ОСББ "Верхня Вольта 35"	вул. Верхня Вольта 35	111111
2	ОСББ "Сорочинська 27"	вул. Сорочинська 27	222222
\.


--
-- Data for Name: building; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.building (building_id, address, association_id) FROM stdin;
1	вул. Верхня Вольта 35	1
2	вул. Сорочинська 27	2
3	вул. Сорочинська 26	2
\.


--
-- Data for Name: financial_transactions; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.financial_transactions (finances_id, type, appointment, sum, date, pa_id) FROM stdin;
1	Оплата	Внесок ОСББ	696.00	2026-12-18	33
2	Оплата	Внесок ОСББ	396.00	2026-12-18	1
3	Оплата	Утримання будинку	576.00	2026-12-21	54
4	Оплата	Утримання будинку	540.00	2026-12-22	2
5	Оплата	Утримання будинку	696.00	2026-12-22	33
6	Оплата	Утримання будинку	555.00	2026-12-23	1
7	Оплата	Утримання будинку	555.00	2026-12-23	1
8	Оплата	Утримання будинку	555.00	2026-12-23	6
\.


--
-- Data for Name: owner; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.owner (owner_id, surname, first_name, patronymic, phone, email, password, role) FROM stdin;
1	Іванов	Денис	Ростиславович	380661112233	denis1@gmail.com	$2b$12$Oi2DTA0pdFFhrcOab8sHk.84QpXMMeAEsd/6Dxe0Wzkro2x3IUlMa	user
2	Петренко	Іван	Давидович	380991231122	ivan2@gmail.com	$2b$12$HPTT/6iGHc7bp0ctxcuoEe2NTtzwpqkoxB.LNanVXGp210kBsSCwW	user
3	Сердюк	Тарас	Ігоревич	380502211335	taras3@gmail.com	$2b$12$qUlGZlq1BFgEKMPyX28XtuWOhOukX5FmVY.uAcP.zO5m.BCDeK5Ra	user
4	Бондаренко	Олександр	Іванович	380671234567	sasha@gmail.com	$2b$12$DAMoCO8hma8SzHwxfSMxA.fhBMpHEHEnTIAPXBFUWEWHbw.8ASIh2	user
5	Поліщук	Ірина	Олександрівна	380931245678	iryna32@gmail.com	$2b$12$1tqvehTqtY/bhi6cPvqvXupQDcHgsdWDgCqHhZHoZWyWP.VvAliHC	user
6	Собеський	Ян	Петрович	380501367892	yanyan@gmail.com	$2b$12$1zPzc9PDa863rUgIGhmlvuB4dPcUSuaQKTGRWJ.PR87oFqG1xojM2	user
7	Хмара	Іван	Іванович	380681457923	ivanovich1@gmail.com	$2b$12$LW90KsAl5OZcEmi9rQpfX.VSwdxoiEiCR9/QGxcW7BcDBSdb1OnLK	user
8	Остапчук	Дмитро	Олегович	380951236784	dimon1@gmail.com	$2b$12$45p8b1IG2VSQgL1zIPDSkObZVhSF9WOz7VV7USuP8K65IiijdGCkG	user
9	Петров	Левко	Олексійович	380631578942	levko22@gmail.com	$2b$12$yCZUsWPjhYvxFdp7ZIo/Ce1tetYb9ODg6PRAzn1Eql7HjwgH5KoD2	user
10	Руцька	Олена	Вікторівна	380731246895	lena55@gmail.com	$2b$12$2tmlUYrDSFsH5sX6PlizDenGjIFr9A2TZH06pxntto6ALpYfJRHkS	user
11	Феденко	Зоя	Михайлівна	380981357246	zoya@gmail.com	$2b$12$kKXcq1dNqYAj4CGKujqDDOJtcHs125Kvbu778NocO9bw/IhJ1xRc6	user
12	Федоров	Віктор	Сергійович	380661478529	vitya99@gmail.com	$2b$12$zH/ydNjhryhwzhdmCe9qg.E6UPdkfofq2TXD/U/cvD3o9xgGaCzNS	user
13	Фролов	Олексій	Ростиславович	380991582637	lyosha88@gmail.com	$2b$12$Ikrg2M9Z3U6GNu30wOUEde/iUV1c7m1VDn1.thF1v7JGcbeJvOWEe	user
14	Рябко	Олександр	Іванович	380501693748	shura32@gmail.com	$2b$12$0L32A9XE.yXyrsBD2chjL.16juK6XUlH.bve30GdMyqMZ4QeK/31m	user
15	Сорочинець	Дмитро	Андрійович	380671824935	dima44@gmail.com	$2b$12$yC9N/KGmtjz.rVTDRX6Jj.cqoXGvIoYrbqoqJc9RgrLZwg0Uehiu2	user
16	Шевченко	Сергій	Вікторович	380931975246	seryy55@gmail.com	$2b$12$l7EFqP33tJA2k.6d0prh7unQtJvAFHQaVCNdvU2/v7vfRtzFv53N2	user
47	Франко	Оксана	Георгіївна	380682136547	oksanka4@gmail.com	$2b$12$eCEpDZb4vYmElOopnk5RgeBC0lUYaWk55hrF7/3YrPTO6.pMZawYy	user
48	Пузанов	Владислав	Ігоревич	380952347658	vladislave2313@gmail.com	$2b$12$COoXqhR5xK9GfEUIEDq2W.mn103HEIVnly7MbAO.jyZJcvSGTDmd6	user
49	Гончар	Олексій	Петрович	380632458769	lyoha123@gmail.com	$2b$12$VgDhfpExVO7c8GuvCj9YZe.feHstp2nzSxWRwthiW3QXCcvmmbnSq	user
50	Самойлов	Константин	Ігоревич	380733569871	kosyan302103@gmail.com	$2b$12$NfrXC5dOGBhLtlz3CTENVeV5SZMF/ao5.I2xnq.8zH0KxmXr8k6Ou	user
51	Диркач	Давид	Владиславович	380984671982	david07@gmail.com	$2b$12$KKhoIvLCCyqVzLNriVyHi.W2OqrBBelpi6ATIJCKoYC5nir/QK0oy	user
52	Дикун	Данило	Вікторович	380665782193	danilo94@gmail.com	$2b$12$KMjbS6/zL2z3Qo3FG4h/R.3PcjQbYkB1yHHTlpE6HBEB29X4uVCzq	user
53	Козлов	Кирило	Павлович	380996893214	kiril30@gmail.com	$2b$12$tvpy2NGV0zp75iQdlwGBCOwkKGmu2Vv3MwcuJ5SZBXCbdTVlEC18i	user
54	Пугачов	Євгеній	Юрійович	380507914325	zhenya39@gmail.com	$2b$12$4M60lS9O0om68h7naIaFu.Ty5kO25fY6fsATwqiFO5d2IkZsKoowW	user
55	Шмідт	Анна	Леонідівна	380678125436	anya3030@gmail.com	$2b$12$tS4zXWxEhPMXRlNvvOH//uV2Lq6IDHKhjJ/zFy7X67reIoYmibGd.	user
56	Тополів	Руслан	Мойшович	380939236547	rusya3213@gmail.com	$2b$12$nVCF88cIbkULVEcXYYnN/u.MwxCFx.69IzXOpPoAHaKK1QSiH7OqK	user
57	Тернова	Ольга	Олександрівна	380683471658	olya323@gmail.com	$2b$12$oCmd47xSz9cbbRndZ/QWE.1WuVOti0KXHUq5A6cLEaNSR.YT6e8WG	user
58	Жовнір	Роман	Денисович	380954582769	romchick99@gmail.com	$2b$12$BN5kGurzq5TiGMmoqt7ZJOJQ4Dq0W2OQvbHU30n6QctFAn7WchKkW	user
59	Винниченко	Володимир	Владиславович	380635693871	volodya99@gmail.com	$2b$12$UWnYqzOBQRXwH4rExpMkNuK4Sp5gFuSrPoZMvNmXvLEihYLWHhWRC	user
60	Романова	Любов	Іванівна	380736714982	lyuba99@gmail.com	$2b$12$4Fz1m0UZo7zJ.pfz4bUcTujip/hDc6/FvYXvML9v2.HF8ERfSd0fW	user
61	Онопрієнко	Любов	Сергіївна	380987825193	lyuba3456@gmail.com	$2b$12$3Iu9onWV0kC/VNX8d0ZE9O1BWs7B6BBnedLQ1ebZKpgC.lCBhd7u.	user
62	Мєдвєдєва	Єлизавета	Ігорівна	380668936214	liza9990@gmail.com	$2b$12$L5zNG7N5Hf0k7aO36EaCf.CQePZgtr1ZvROvOyV5Ocqh5CdtPIWeG	user
64	Скрипак	Іван	Іванович	380502158436	vasya94@gmail.com	$2b$12$xMbazcuSZg.R9Fw.ckZlcOo9TxaT5EKHuMcr4GscagBbajoNfOEMu	user
65	Антоненко	Владлен	Іванович	380673269547	vladleni4@gmail.com	$2b$12$a6zIE/Dt./4ZRbXXMs244unSpmvaPbCr5N/1pAuUrenU..oLTWxoS	user
66	Євдокімов	Андрій	Павлович	380934371658	adryuha999@gmail.com	$2b$12$pPkaXgEb8m8Hi1yIW.KBYuz.U1k97sc/IGCnV2D023XRBZl/hwm6O	user
63	Бондаренко	Гертруда	Владленівна	380999147325	gertruda004432@gmail.com	$2b$12$Q23AWq2NGWwPAtpr8aTVNOBCsT12kIT0XY5.GAHZAHVLZ2w0e6Xey	editor
68	Петренко	Петро	Петрович	380000000000	admin@gmail.com	$2b$12$XXfVS0IDayW5o4ig7laYo.byQKU8GaTuo0cVHrksdIMjcgICWH5wK	admin
69	Петренко	Олег	Вікторович	380685482769	oleg888@gmail.com	$2b$12$ODSHnslBquWQaSZHu14k7Oe/lP83u5yPYwr7t36niKW6kas41CwpG	user
70	Степаненко	Симон	Тарасович	380956593871	symon39012@gmail.com	$2b$12$ei7ywf4dQfP4oGz5WQKzROUhXLUrfCFu29IuvbD7qPC/1B2z9qC6m	user
72	Зінченко	Людмила	Іванівна	380738725193	lyuda3923@gmail.com	$2b$12$89pQGSJV7cpbmIm1Lt0Zh.q5GFTcW1Fgsb3Uwt3F.nBNn.VojMJ.6	user
73	Виговський	Іван	Микитович	380637896654	ivanivan391@gmail.com	$2b$12$.MrkW2gAprfbCZu6oWk.BOIccjcmVcnWlElY72BqQdCRab8n9rIgW	user
74	Жданович	Артем	Артурович	380996571234	artem94@gmail.com	$2b$12$4sio.0y6IALunIaKyU5UGuSkPLMoGg98peGg0SvSJdtTw7um3br9C	user
75	Сірко	Іван	Сергійович	380507896954	ivanser93412@gmail.com	$2b$12$CYOOWze1rLPuYuC1jCE2UOnNdq8SxQxdAXRUWwsOYBXlefL5k9QVK	user
76	Богун	Іван	Іванович	380502505642	ivan309959@gmail.com	$2b$12$uN7IgPIHo4gLjUgZG8VMnOS/Vfpc8ITxNhPPFNbE.vo/zKw2E34uC	user
77	Коваль	Марія	Миколаїівна	380661694285	maria293@gmail.com	$2b$12$hr3Ohk0AU82PpJuuTi/PhuZdk3WSLGUqGkoHh8R23zzEXkUBtr.hG	user
78	Шмулька	Ірина	Максимівна	380668754312	ira94994@gmail.com	$2b$12$4YQnmQncJqerOFFtFxThvuw3Oa3HnhAtmn8LmMawADhrVp27haeJC	user
79	Артемчук	Лідія	Іванівна	380509986543	lida93993@gmail.com	$2b$12$6thE01ILz1nuX2XbRx98S.rg4a1qxwfQ0Q/58bNbLfw9/KBTC0krq	user
80	Верещук	Наталія	Володимирівна	380632119845	natalya94904@gmail.com	$2b$12$oY0VSQqt9Zf7V2zDMZH.6O2uriIqF64JqEbzEPVXrPQmu.9KlK7OC	user
81	Клименко	Світлана	Петрівна	380994136655	sveta949@gmail.com	$2b$12$ssp0XOfDbxaB5gJiU4ATtuqK79L1kChbqzcowxiaqSsgWWtxZqjse	user
82	Шингур	Інна	Ігорівна	380504431298	inna04994@gmail.com	$2b$12$9u4Eah.aeLPtBdZ5baz1FOk9a4V7AhQvok3eocvpLaBOSRmmQUJV6	user
83	Маркова	Світлана	Микитівна	380992288814	sveta95959@gmail.com	$2b$12$6BT5trJdAUEYvaAhLrwMZuzCFrhiG3Cnz4OHoR5LWcAxqd6dQj/sK	user
84	Поліщук	Богдан	Венедиктович	380984418783	bodya9595@gmail.com	$2b$12$I4UcaRAZX39FwZYT4ceFzO43GnqImgxoleje9Jn.6Nyqf4dCACn9u	user
85	Антропов	Павло	Йосипович	380678831234	pavel4959@gmail.com	$2b$12$.cW8tGL39ucAZA7PayWmfO4nB7A1ckPZ6JS28mcAYhQsB4xN1djmS	user
86	Брежнєва	Оксана	Леонидівна	380999882213	oksa0505@gmail.com	$2b$12$8AHAjAKnLgzen7iDZoHqtugDhUsx6q/.8FC6wR1V3BTf0adIKc8zG	user
88	Кухарчук	Ніна	Петрівна	380681234950	nina0041@gmail.com	$2b$12$1Yhm4AYsCJ7VxAtHLRHd5udq02QqQugyLumGlklIp1NL6G0o5g4he	user
87	Крупська	Надія	Констянтинівна	380507654357	nadya94906@gmail.com	$2b$12$6Wnlh7ndYHBsyxmP2HETS.ZKvPy19ODCu1SG1cJebjLJQUKEMvsUC	editor
71	Хміль	Богдан	Зиновій	380637614982	bogdan394@gmail.com	$2b$12$HqoJEKoLR/wG0GPpmj0Tu.iZS3EiE3tSMWVOFmhqmCC5V.bS3HWN2	editor
\.


--
-- Data for Name: ownership; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.ownership (ownership_id, owner_id, apartment_id, part) FROM stdin;
1	1	1	1
2	2	2	1
3	3	3	1
4	4	4	1
5	5	5	1
6	6	6	1
7	7	7	1
8	8	8	1
9	9	9	1
10	10	10	1
11	11	11	1
12	12	12	1
13	13	13	1
14	14	14	1
15	15	15	1
16	16	16	1
47	47	17	1
48	48	18	1
49	49	19	1
50	50	20	1
51	51	21	1
52	52	22	1
53	53	23	1
54	54	24	1
55	55	25	1
56	56	26	1
57	57	27	1
58	58	28	1
59	59	29	1
60	60	30	1
61	61	31	1
62	62	32	1
63	63	33	1
64	64	34	1
65	65	35	1
66	66	36	1
67	69	37	1
68	70	38	1
69	71	39	1
70	72	40	1
71	73	41	1
72	74	42	1
73	75	43	1
74	76	44	1
75	77	45	1
76	78	46	1
77	79	47	1
78	80	48	1
79	81	49	1
80	82	50	1
81	83	51	1
82	84	52	1
83	85	53	1
84	86	54	1
85	87	55	1
86	88	56	1
\.


--
-- Data for Name: personal_account; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.personal_account (pa_id, pa_number, balance, apartment_id) FROM stdin;
3	83205218	0.00	3
4	42322782	0.00	4
7	50162794	0.00	7
8	21510323	0.00	8
9	61644653	0.00	9
10	47278046	0.00	10
11	87033549	0.00	11
12	15136598	0.00	12
13	91032800	0.00	13
14	72873263	0.00	14
15	14627070	0.00	15
16	91121206	0.00	16
17	22395331	0.00	17
18	90643585	0.00	18
19	54574147	0.00	19
20	93926338	0.00	20
21	27895407	0.00	21
22	22385207	0.00	22
23	80888071	0.00	23
24	16356452	0.00	24
25	87734928	0.00	25
26	67453368	0.00	26
27	44677525	0.00	27
28	99275907	0.00	28
29	15640272	0.00	29
30	87994265	0.00	30
31	22421048	0.00	31
32	25780578	0.00	32
34	72371388	0.00	34
35	49684522	0.00	35
36	80666145	0.00	36
37	58394716	0.00	37
38	72468139	0.00	38
39	91635284	0.00	39
40	43817592	0.00	40
41	67592413	0.00	41
42	89246357	0.00	42
43	35178624	0.00	43
44	74921865	0.00	44
45	52639481	0.00	45
46	81367529	0.00	46
47	46712938	0.00	47
48	93584261	0.00	48
49	68251794	0.00	49
50	39476185	0.00	50
51	75829346	0.00	51
52	62184973	0.00	52
53	84735619	0.00	53
55	96317452	0.00	55
56	28573964	0.00	56
54	51968247	576.00	54
2	56689453	540.00	2
33	98468085	1392.00	33
1	97959431	896.00	1
5	66752126	500.00	5
6	69443725	555.00	6
\.


--
-- Data for Name: section; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.section (section_id, number, building_id) FROM stdin;
1	1	1
2	2	1
3	3	1
4	1	2
5	2	2
6	3	2
7	1	3
8	2	3
\.


--
-- Name: apartment_apartment_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.apartment_apartment_id_seq', 56, true);


--
-- Name: associations_association_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.associations_association_id_seq', 2, true);


--
-- Name: building_building_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.building_building_id_seq', 3, true);


--
-- Name: financial_transactions_finances_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.financial_transactions_finances_id_seq', 8, true);


--
-- Name: owner_owner_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.owner_owner_id_seq', 88, true);


--
-- Name: ownership_ownership_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.ownership_ownership_id_seq', 86, true);


--
-- Name: personal_account_pa_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.personal_account_pa_id_seq', 56, true);


--
-- Name: section_section_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.section_section_id_seq', 8, true);


--
-- Name: apartment apartment_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.apartment
    ADD CONSTRAINT apartment_pkey PRIMARY KEY (apartment_id);


--
-- Name: associations associations_edrpou_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.associations
    ADD CONSTRAINT associations_edrpou_key UNIQUE (edrpou);


--
-- Name: associations associations_name_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.associations
    ADD CONSTRAINT associations_name_key UNIQUE (name);


--
-- Name: associations associations_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.associations
    ADD CONSTRAINT associations_pkey PRIMARY KEY (association_id);


--
-- Name: associations associations_registered_address_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.associations
    ADD CONSTRAINT associations_registered_address_key UNIQUE (registered_address);


--
-- Name: building building_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.building
    ADD CONSTRAINT building_pkey PRIMARY KEY (building_id);


--
-- Name: financial_transactions financial_transactions_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.financial_transactions
    ADD CONSTRAINT financial_transactions_pkey PRIMARY KEY (finances_id);


--
-- Name: owner owner_email_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.owner
    ADD CONSTRAINT owner_email_key UNIQUE (email);


--
-- Name: owner owner_phone_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.owner
    ADD CONSTRAINT owner_phone_key UNIQUE (phone);


--
-- Name: owner owner_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.owner
    ADD CONSTRAINT owner_pkey PRIMARY KEY (owner_id);


--
-- Name: ownership ownership_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.ownership
    ADD CONSTRAINT ownership_pkey PRIMARY KEY (ownership_id);


--
-- Name: personal_account personal_account_pa_number_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.personal_account
    ADD CONSTRAINT personal_account_pa_number_key UNIQUE (pa_number);


--
-- Name: personal_account personal_account_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.personal_account
    ADD CONSTRAINT personal_account_pkey PRIMARY KEY (pa_id);


--
-- Name: section section_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.section
    ADD CONSTRAINT section_pkey PRIMARY KEY (section_id);


--
-- Name: idx_apartment_section_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_apartment_section_id ON public.apartment USING btree (section_id);


--
-- Name: idx_building_association_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_building_association_id ON public.building USING btree (association_id);


--
-- Name: idx_financial_transactions_pa_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_financial_transactions_pa_id ON public.financial_transactions USING btree (pa_id);


--
-- Name: idx_ownership_apartment_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_ownership_apartment_id ON public.ownership USING btree (apartment_id);


--
-- Name: idx_ownership_owner_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_ownership_owner_id ON public.ownership USING btree (owner_id);


--
-- Name: idx_personal_account_apartment_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_personal_account_apartment_id ON public.personal_account USING btree (apartment_id);


--
-- Name: idx_section_building_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_section_building_id ON public.section USING btree (building_id);


--
-- Name: financial_transactions date_trigger; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER date_trigger BEFORE INSERT ON public.financial_transactions FOR EACH ROW EXECUTE FUNCTION public.set_date();


--
-- Name: apartment apartment_section_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.apartment
    ADD CONSTRAINT apartment_section_id_fkey FOREIGN KEY (section_id) REFERENCES public.section(section_id);


--
-- Name: building building_association_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.building
    ADD CONSTRAINT building_association_id_fkey FOREIGN KEY (association_id) REFERENCES public.associations(association_id);


--
-- Name: financial_transactions financial_transactions_pa_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.financial_transactions
    ADD CONSTRAINT financial_transactions_pa_id_fkey FOREIGN KEY (pa_id) REFERENCES public.personal_account(pa_id);


--
-- Name: ownership ownership_apartment_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.ownership
    ADD CONSTRAINT ownership_apartment_id_fkey FOREIGN KEY (apartment_id) REFERENCES public.apartment(apartment_id);


--
-- Name: ownership ownership_owner_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.ownership
    ADD CONSTRAINT ownership_owner_id_fkey FOREIGN KEY (owner_id) REFERENCES public.owner(owner_id);


--
-- Name: personal_account personal_account_apartment_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.personal_account
    ADD CONSTRAINT personal_account_apartment_id_fkey FOREIGN KEY (apartment_id) REFERENCES public.apartment(apartment_id);


--
-- Name: section section_building_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.section
    ADD CONSTRAINT section_building_id_fkey FOREIGN KEY (building_id) REFERENCES public.building(building_id);


--
-- PostgreSQL database dump complete
--

\unrestrict SDa9Bj8Ac4mNskkyhU6JmOB5dmjdoVf3j58KA4Vbsb01EuuZsIyY2OjNOaCjv9y

