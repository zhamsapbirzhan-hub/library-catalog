--
-- PostgreSQL database dump
--

\restrict SaUbYmz2D0BEKsFYHbt4qFRFH0K800c8zXda0cplQI6QvcoWlcM2v4WDiZ07b2e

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

--
-- Name: calc_fine(integer); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.calc_fine(p_loan_id integer) RETURNS numeric
    LANGUAGE plpgsql
    AS $$
DECLARE
    v_due  DATE;
    v_ret  DATE;
    v_days INT;
BEGIN
    SELECT due_date, COALESCE(return_date, CURRENT_DATE)
    INTO v_due, v_ret
    FROM loans
    WHERE loan_id = p_loan_id;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Loan % not found', p_loan_id;
    END IF;

    v_days := GREATEST(v_ret - v_due, 0);
    RETURN v_days * 50;
END;
$$;


--
-- Name: trg_create_fine(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.trg_create_fine() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN
    IF OLD.return_date IS NULL
       AND NEW.return_date IS NOT NULL
       AND NEW.return_date > NEW.due_date
       AND NOT EXISTS (SELECT 1 FROM fines WHERE loan_id = NEW.loan_id)
    THEN
        INSERT INTO fines (loan_id, amount, paid)
        VALUES (NEW.loan_id, calc_fine(NEW.loan_id), false);
    END IF;
    RETURN NEW;
END;
$$;


SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: authors; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.authors (
    author_id integer NOT NULL,
    full_name character varying(255) NOT NULL,
    country character varying(255)
);


--
-- Name: authors_author_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.authors_author_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: authors_author_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.authors_author_id_seq OWNED BY public.authors.author_id;


--
-- Name: authors_book; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.authors_book (
    author_id integer NOT NULL,
    book_id integer NOT NULL
);


--
-- Name: books; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.books (
    book_id integer NOT NULL,
    title character varying(255) NOT NULL,
    genre character varying(255),
    publish_year date
);


--
-- Name: books_book_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.books_book_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: books_book_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.books_book_id_seq OWNED BY public.books.book_id;


--
-- Name: loans; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.loans (
    loan_id integer NOT NULL,
    book_id integer,
    member_id integer,
    loan_date date,
    due_date date,
    return_date date
);


--
-- Name: books_on_loan; Type: VIEW; Schema: public; Owner: -
--

CREATE VIEW public.books_on_loan AS
 SELECT b.title,
    b.genre,
    l.loan_date
   FROM (public.books b
     JOIN public.loans l ON ((l.book_id = b.book_id)))
  WHERE (l.return_date IS NULL);


--
-- Name: fines; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.fines (
    fine_id integer NOT NULL,
    loan_id integer,
    amount numeric(8,2),
    paid boolean
);


--
-- Name: fines_fine_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.fines_fine_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: fines_fine_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.fines_fine_id_seq OWNED BY public.fines.fine_id;


--
-- Name: loans_loan_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.loans_loan_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: loans_loan_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.loans_loan_id_seq OWNED BY public.loans.loan_id;


--
-- Name: members; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.members (
    member_id integer NOT NULL,
    full_name character varying(255) NOT NULL,
    email character varying(255),
    phone bigint
);


--
-- Name: members_member_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.members_member_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: members_member_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.members_member_id_seq OWNED BY public.members.member_id;


--
-- Name: reservation; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.reservation (
    res_id integer NOT NULL,
    book_id integer,
    member_id integer,
    reservation_date date,
    status boolean
);


--
-- Name: reservation_res_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.reservation_res_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: reservation_res_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.reservation_res_id_seq OWNED BY public.reservation.res_id;


--
-- Name: authors author_id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.authors ALTER COLUMN author_id SET DEFAULT nextval('public.authors_author_id_seq'::regclass);


--
-- Name: books book_id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.books ALTER COLUMN book_id SET DEFAULT nextval('public.books_book_id_seq'::regclass);


--
-- Name: fines fine_id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.fines ALTER COLUMN fine_id SET DEFAULT nextval('public.fines_fine_id_seq'::regclass);


--
-- Name: loans loan_id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.loans ALTER COLUMN loan_id SET DEFAULT nextval('public.loans_loan_id_seq'::regclass);


--
-- Name: members member_id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.members ALTER COLUMN member_id SET DEFAULT nextval('public.members_member_id_seq'::regclass);


--
-- Name: reservation res_id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.reservation ALTER COLUMN res_id SET DEFAULT nextval('public.reservation_res_id_seq'::regclass);


--
-- Data for Name: authors; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.authors (author_id, full_name, country) FROM stdin;
1	Leo Tolstoy	Russia
2	Fyodor Dostoevsky	Russia
3	Anton Chekhov	Russia
4	Alexander Pushkin	Russia
5	Nikolai Gogol	Russia
6	Ivan Turgenev	Russia
7	George Orwell	United Kingdom
8	Jane Austen	United Kingdom
9	Charles Dickens	United Kingdom
10	Virginia Woolf	United Kingdom
11	Agatha Christie	United Kingdom
12	Mary Shelley	United Kingdom
13	Emily Bronte	United Kingdom
14	Charlotte Bronte	United Kingdom
15	Oscar Wilde	Ireland
16	James Joyce	Ireland
17	Mark Twain	USA
18	Ernest Hemingway	USA
19	F. Scott Fitzgerald	USA
20	Harper Lee	USA
21	John Steinbeck	USA
22	Toni Morrison	USA
23	Edgar Allan Poe	USA
24	Herman Melville	USA
25	Kurt Vonnegut	USA
26	Ray Bradbury	USA
27	J.D. Salinger	USA
28	Franz Kafka	Germany
29	Thomas Mann	Germany
30	Johann Wolfgang von Goethe	Germany
31	Hermann Hesse	Germany
32	Victor Hugo	France
33	Albert Camus	France
34	Jean-Paul Sartre	France
35	Gustave Flaubert	France
36	Honore de Balzac	France
37	Marcel Proust	France
38	Voltaire	France
39	Miguel de Cervantes	Spain
40	Gabriel Garcia Marquez	Colombia
41	Jorge Luis Borges	Argentina
42	Isabel Allende	Chile
43	Pablo Neruda	Chile
44	Mario Vargas Llosa	Peru
45	Haruki Murakami	Japan
46	Yukio Mishima	Japan
47	Kazuo Ishiguro	United Kingdom
48	Chinua Achebe	Nigeria
49	Naguib Mahfouz	Egypt
50	Rabindranath Tagore	India
51	Arundhati Roy	India
52	Salman Rushdie	United Kingdom
53	Khaled Hosseini	USA
54	Abai Kunanbaev	Kazakhstan
55	Mukhtar Auezov	Kazakhstan
56	Olzhas Suleimenov	Kazakhstan
57	Ilyas Yesenberlin	Kazakhstan
58	Anna Akhmatova	Russia
59	Boris Pasternak	Russia
60	Mikhail Bulgakov	Russia
61	Vladimir Nabokov	Russia
62	Aleksandr Solzhenitsyn	Russia
63	Maxim Gorky	Russia
64	H.G. Wells	United Kingdom
65	J.R.R. Tolkien	United Kingdom
66	C.S. Lewis	United Kingdom
67	Arthur Conan Doyle	United Kingdom
68	Bram Stoker	Ireland
69	Jonathan Swift	Ireland
70	William Shakespeare	United Kingdom
71	Homer	Greece
72	Dante Alighieri	Italy
73	Umberto Eco	Italy
74	Italo Calvino	Italy
75	Elena Ferrante	Italy
76	Milan Kundera	Czech Republic
77	Karel Capek	Czech Republic
78	Henrik Ibsen	Norway
79	Knut Hamsun	Norway
80	Astrid Lindgren	Sweden
81	Stieg Larsson	Sweden
82	Hans Christian Andersen	Denmark
83	Isabel Miranda	Brazil
84	Jorge Amado	Brazil
85	Paulo Coelho	Brazil
86	Clarice Lispector	Brazil
87	Chimamanda Ngozi Adichie	Nigeria
88	Wole Soyinka	Nigeria
89	Nadine Gordimer	South Africa
90	J.M. Coetzee	South Africa
91	Doris Lessing	United Kingdom
92	Iris Murdoch	Ireland
93	Graham Greene	United Kingdom
94	Ian McEwan	United Kingdom
95	Zadie Smith	United Kingdom
96	Margaret Atwood	Canada
97	Alice Munro	Canada
98	Yann Martel	Canada
99	Michael Ondaatje	Canada
100	Cormac McCarthy	USA
\.


--
-- Data for Name: authors_book; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.authors_book (author_id, book_id) FROM stdin;
1	1
2	2
3	3
4	4
5	5
6	6
7	7
8	8
9	9
10	10
11	11
12	12
13	13
14	14
15	15
16	16
17	17
18	18
19	19
20	20
21	21
22	22
23	23
24	24
25	25
26	26
27	27
28	28
29	29
30	30
31	31
32	32
33	33
34	34
35	35
36	36
37	37
38	38
39	39
40	40
41	41
42	42
43	43
44	44
45	45
46	46
47	47
48	48
49	49
50	50
51	51
52	52
53	53
54	54
55	55
56	56
57	57
58	58
59	59
60	60
61	61
62	62
63	63
64	64
65	65
66	66
67	67
68	68
69	69
70	70
71	71
72	72
73	73
74	74
75	75
76	76
77	77
78	78
79	79
80	80
81	81
82	82
83	83
84	84
85	85
86	86
87	87
88	88
89	89
90	90
91	91
92	92
93	93
94	94
95	95
96	96
97	97
98	98
99	99
100	100
\.


--
-- Data for Name: books; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.books (book_id, title, genre, publish_year) FROM stdin;
1	War and Peace	Novel	1869-01-01
2	Crime and Punishment	Novel	1866-01-01
3	Anna Karenina	Novel	1877-01-01
4	The Brothers Karamazov	Novel	1880-01-01
5	Dead Souls	Novel	1842-01-01
6	Fathers and Sons	Novel	1862-01-01
7	1984	Dystopian	1949-01-01
8	Animal Farm	Dystopian	1945-01-01
9	Pride and Prejudice	Romance	1813-01-01
10	Sense and Sensibility	Romance	1811-01-01
11	Great Expectations	Novel	1861-01-01
12	Oliver Twist	Novel	1837-01-01
13	A Tale of Two Cities	History	1859-01-01
14	Mrs Dalloway	Novel	1925-01-01
15	To the Lighthouse	Novel	1927-01-01
16	Murder on the Orient Express	Drama	1934-01-01
17	Frankenstein	Fantasy	1818-01-01
18	Wuthering Heights	Romance	1847-01-01
19	Jane Eyre	Romance	1847-01-01
20	The Picture of Dorian Gray	Novel	1890-01-01
21	Ulysses	Novel	1922-01-01
22	The Adventures of Huckleberry Finn	Novel	1884-01-01
23	The Old Man and the Sea	Novel	1952-01-01
24	The Great Gatsby	Novel	1925-01-01
25	To Kill a Mockingbird	Novel	1960-01-01
26	The Grapes of Wrath	History	1939-01-01
27	Beloved	Novel	1987-01-01
28	The Tell-Tale Heart	Drama	1843-01-01
29	Moby-Dick	Novel	1851-01-01
30	Slaughterhouse-Five	Dystopian	1969-01-01
31	Fahrenheit 451	Dystopian	1953-01-01
32	The Catcher in the Rye	Novel	1951-01-01
33	The Trial	Novel	1925-01-01
34	The Metamorphosis	Novel	1915-01-01
35	Death in Venice	Novel	1912-01-01
36	Faust	Drama	1808-01-01
37	Siddhartha	Novel	1922-01-01
38	Les Miserables	History	1862-01-01
39	The Stranger	Novel	1942-01-01
40	Nausea	Novel	1938-01-01
41	Madame Bovary	Romance	1856-01-01
42	Le Pere Goriot	Novel	1835-01-01
43	In Search of Lost Time	Novel	1913-01-01
44	Candide	Drama	1759-01-01
45	Don Quixote	Novel	1605-01-01
46	One Hundred Years of Solitude	Fantasy	1967-01-01
47	Ficciones	Fantasy	1944-01-01
48	The House of the Spirits	Fantasy	1982-01-01
49	Twenty Love Poems	Poetry	1924-01-01
50	The Feast of the Goat	History	1974-01-01
51	Norwegian Wood	Romance	1987-01-01
52	Kafka on the Shore	Fantasy	2002-01-01
53	The Remains of the Day	Novel	1989-01-01
54	Things Fall Apart	History	1958-01-01
55	Palace Walk	History	1956-01-01
56	Gitanjali	Poetry	1910-01-01
57	The God of Small Things	Novel	1997-01-01
58	Midnight's Children	History	1981-01-01
59	The Kite Runner	Drama	2003-01-01
60	Abai Zholy	History	1942-01-01
61	Abai Path	History	1942-01-01
62	Nomads	History	1969-01-01
63	The Nomads Return	History	1971-01-01
64	Requiem	Poetry	1963-01-01
65	Doctor Zhivago	Romance	1957-01-01
66	The Master and Margarita	Fantasy	1967-01-01
67	Lolita	Novel	1955-01-01
68	The Gulag Archipelago	History	1973-01-01
69	Mother	Drama	1906-01-01
70	The War of the Worlds	Fantasy	1898-01-01
71	The Hobbit	Fantasy	1937-01-01
72	The Chronicles of Narnia	Fantasy	1950-01-01
73	The Hound of the Baskervilles	Drama	1902-01-01
74	Dracula	Fantasy	1897-01-01
75	Gulliver's Travels	Drama	1726-01-01
76	Hamlet	Drama	1601-01-01
77	The Odyssey	History	0700-01-01
78	The Divine Comedy	Poetry	1320-01-01
79	The Name of the Rose	History	1980-01-01
80	Invisible Cities	Fantasy	1972-01-01
81	My Brilliant Friend	Novel	2011-01-01
82	The Unbearable Lightness of Being	Novel	1984-01-01
83	War with the Newts	Fantasy	1936-01-01
84	A Doll's House	Drama	1879-01-01
85	Hunger	Novel	1890-01-01
86	Pippi Longstocking	Drama	1945-01-01
87	The Girl with the Dragon Tattoo	Drama	2005-01-01
88	The Little Mermaid	Poetry	1837-01-01
89	Gabriela, Clove and Cinnamon	Romance	1958-01-01
90	The Alchemist	Novel	1988-01-01
91	The Hour of the Star	Novel	1977-01-01
92	Half of a Yellow Sun	History	2006-01-01
93	Death and the King's Horseman	Drama	1975-01-01
94	July's People	Novel	1981-01-01
95	Disgrace	Novel	1999-01-01
96	The Golden Notebook	Novel	1962-01-01
97	The Sea, the Sea	Novel	1978-01-01
98	The Quiet American	History	1955-01-01
99	Atonement	Novel	2001-01-01
100	White Teeth	Novel	2000-01-01
\.


--
-- Data for Name: fines; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.fines (fine_id, loan_id, amount, paid) FROM stdin;
1	3	250.00	f
2	6	400.00	t
3	9	550.00	f
4	12	200.00	t
5	15	350.00	f
6	18	500.00	t
7	21	150.00	f
8	24	300.00	t
9	27	450.00	f
10	30	100.00	t
11	33	250.00	f
12	36	400.00	t
13	39	550.00	f
14	42	200.00	t
15	45	350.00	f
16	48	500.00	t
17	51	150.00	f
18	54	300.00	t
19	57	450.00	f
20	60	100.00	t
21	63	250.00	f
22	66	400.00	t
23	69	550.00	f
24	72	200.00	t
25	75	350.00	f
26	78	500.00	t
27	81	150.00	f
28	84	300.00	t
29	87	450.00	f
30	90	100.00	t
31	93	250.00	f
32	96	400.00	t
33	99	550.00	f
35	103	500.00	f
\.


--
-- Data for Name: loans; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.loans (loan_id, book_id, member_id, loan_date, due_date, return_date) FROM stdin;
1	11	16	2026-01-02	2026-01-16	2026-01-15
2	37	56	2026-01-03	2026-01-17	2026-01-16
3	83	41	2026-01-04	2026-01-18	\N
4	61	98	2026-01-05	2026-01-19	2026-01-18
5	42	22	2026-01-06	2026-01-20	2026-01-19
6	13	29	2026-01-07	2026-01-21	\N
7	43	95	2026-01-08	2026-01-22	2026-01-21
8	60	87	2026-01-09	2026-01-23	2026-01-22
9	70	82	2026-01-10	2026-01-24	\N
10	40	58	2026-01-11	2026-01-25	2026-01-24
11	77	97	2026-01-12	2026-01-26	2026-01-25
12	63	2	2026-01-13	2026-01-27	\N
13	24	70	2026-01-14	2026-01-28	2026-01-27
14	22	93	2026-01-15	2026-01-29	2026-01-28
15	25	59	2026-01-16	2026-01-30	\N
16	33	60	2026-01-17	2026-01-31	2026-01-30
17	18	7	2026-01-18	2026-02-01	2026-01-31
19	14	15	2026-01-20	2026-02-03	2026-02-02
20	76	50	2026-01-21	2026-02-04	2026-02-03
21	57	63	2026-01-22	2026-02-05	\N
22	51	9	2026-01-23	2026-02-06	2026-02-05
23	69	1	2026-01-24	2026-02-07	2026-02-06
24	67	47	2026-01-25	2026-02-08	\N
25	98	5	2026-01-26	2026-02-09	2026-02-08
26	21	48	2026-01-27	2026-02-10	2026-02-09
27	90	33	2026-01-28	2026-02-11	\N
28	19	100	2026-01-29	2026-02-12	2026-02-11
29	79	3	2026-01-30	2026-02-13	2026-02-12
30	75	84	2026-01-31	2026-02-14	\N
31	54	4	2026-02-01	2026-02-15	2026-02-14
32	92	31	2026-02-02	2026-02-16	2026-02-15
33	59	32	2026-02-03	2026-02-17	\N
34	6	75	2026-02-04	2026-02-18	2026-02-17
35	80	66	2026-02-05	2026-02-19	2026-02-18
36	94	52	2026-02-06	2026-02-20	\N
37	45	37	2026-02-07	2026-02-21	2026-02-20
38	39	72	2026-02-08	2026-02-22	2026-02-21
39	10	36	2026-02-09	2026-02-23	\N
40	15	28	2026-02-10	2026-02-24	2026-02-23
41	7	96	2026-02-11	2026-02-25	2026-02-24
42	16	24	2026-02-12	2026-02-26	\N
43	29	46	2026-02-13	2026-02-27	2026-02-26
44	30	81	2026-02-14	2026-02-28	2026-02-27
45	91	78	2026-02-15	2026-03-01	\N
46	89	42	2026-02-16	2026-03-02	2026-03-01
47	5	39	2026-02-17	2026-03-03	2026-03-02
48	1	67	2026-02-18	2026-03-04	\N
49	96	12	2026-02-19	2026-03-05	2026-03-04
50	38	89	2026-02-20	2026-03-06	2026-03-05
51	93	49	2026-02-21	2026-03-07	\N
52	66	77	2026-02-22	2026-03-08	2026-03-07
53	82	92	2026-02-23	2026-03-09	2026-03-08
54	46	13	2026-02-24	2026-03-10	\N
55	71	27	2026-02-25	2026-03-11	2026-03-10
56	88	38	2026-02-26	2026-03-12	2026-03-11
57	9	51	2026-02-27	2026-03-13	\N
58	2	44	2026-02-28	2026-03-14	2026-03-13
59	78	80	2026-03-01	2026-03-15	2026-03-14
60	85	30	2026-03-02	2026-03-16	\N
61	55	54	2026-03-03	2026-03-17	2026-03-16
62	20	25	2026-03-04	2026-03-18	2026-03-17
63	62	40	2026-03-05	2026-03-19	\N
64	56	53	2026-03-06	2026-03-20	2026-03-19
65	58	71	2026-03-07	2026-03-21	2026-03-20
66	52	61	2026-03-08	2026-03-22	\N
67	86	86	2026-03-09	2026-03-23	2026-03-22
68	100	18	2026-03-10	2026-03-24	2026-03-23
69	81	69	2026-03-11	2026-03-25	\N
70	95	88	2026-03-12	2026-03-26	2026-03-25
71	28	21	2026-03-13	2026-03-27	2026-03-26
72	84	35	2026-03-14	2026-03-28	\N
73	65	73	2026-03-15	2026-03-29	2026-03-28
74	17	34	2026-03-16	2026-03-30	2026-03-29
75	47	45	2026-03-17	2026-03-31	\N
76	74	23	2026-03-18	2026-04-01	2026-03-31
77	36	6	2026-03-19	2026-04-02	2026-04-01
78	64	74	2026-03-20	2026-04-03	\N
79	8	14	2026-03-21	2026-04-04	2026-04-03
80	97	10	2026-03-22	2026-04-05	2026-04-04
81	35	43	2026-03-23	2026-04-06	\N
82	49	79	2026-03-24	2026-04-07	2026-04-06
83	27	94	2026-03-25	2026-04-08	2026-04-07
84	68	19	2026-03-26	2026-04-09	\N
85	87	57	2026-03-27	2026-04-10	2026-04-09
86	50	62	2026-03-28	2026-04-11	2026-04-10
87	53	20	2026-03-29	2026-04-12	\N
88	3	76	2026-03-30	2026-04-13	2026-04-12
89	26	65	2026-03-31	2026-04-14	2026-04-13
90	73	26	2026-04-01	2026-04-15	\N
91	34	90	2026-04-02	2026-04-16	2026-04-15
92	48	85	2026-04-03	2026-04-17	2026-04-16
93	31	55	2026-04-04	2026-04-18	\N
94	41	11	2026-04-05	2026-04-19	2026-04-18
95	99	64	2026-04-06	2026-04-20	2026-04-19
96	72	8	2026-04-07	2026-04-21	\N
97	44	91	2026-04-08	2026-04-22	2026-04-21
98	23	99	2026-04-09	2026-04-23	2026-04-22
99	12	68	2026-04-10	2026-04-24	\N
100	32	83	2026-04-11	2026-04-25	2026-04-24
103	1	1	2026-11-01	2026-11-10	2026-11-20
18	4	17	2026-01-19	2026-02-02	2026-11-30
\.


--
-- Data for Name: members; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.members (member_id, full_name, email, phone) FROM stdin;
1	Zarina Zhumagulova	zarina.zhumagulova1@gmail.com	77010000001
2	Aizhan Serikov	aizhan.serikov2@gmail.com	77010000002
3	Daulet Zhumagulova	daulet.zhumagulova3@gmail.com	77010000003
4	Serik Akhmetov	serik.akhmetov4@gmail.com	77010000004
5	Zhibek Satpayeva	zhibek.satpayeva5@gmail.com	77010000005
6	Zhibek Omarova	zhibek.omarova6@gmail.com	77010000006
7	Arman Akhmetov	arman.akhmetov7@gmail.com	77010000007
8	Aruzhan Omarova	aruzhan.omarova8@gmail.com	77010000008
9	Dana Tulegenov	dana.tulegenov9@gmail.com	77010000009
10	Symbat Nurlanova	symbat.nurlanova10@gmail.com	77010000010
11	Aigerim Amanova	aigerim.amanova11@gmail.com	77010000011
12	Aliya Bekova	aliya.bekova12@gmail.com	77010000012
13	Yergali Kairov	yergali.kairov13@gmail.com	77010000013
14	Saltanat Kudaibergen	saltanat.kudaibergen14@gmail.com	77010000014
15	Aigerim Tulegenov	aigerim.tulegenov15@gmail.com	77010000015
16	Yerbolat Toleubek	yerbolat.toleubek16@gmail.com	77010000016
17	Zarina Bekova	zarina.bekova17@gmail.com	77010000017
18	Aizhan Amanova	aizhan.amanova18@gmail.com	77010000018
19	Aselya Yerimbetova	aselya.yerimbetova19@gmail.com	77010000019
20	Zarina Sadykov	zarina.sadykov20@gmail.com	77010000020
21	Aizhan Zhaksybekov	aizhan.zhaksybekov21@gmail.com	77010000021
22	Yerlan Kudaibergen	yerlan.kudaibergen22@gmail.com	77010000022
23	Aidos Nurlanova	aidos.nurlanova23@gmail.com	77010000023
24	Madina Zhumagulova	madina.zhumagulova24@gmail.com	77010000024
25	Zarina Toleubek	zarina.toleubek25@gmail.com	77010000025
26	Nurlan Yerimbetova	nurlan.yerimbetova26@gmail.com	77010000026
27	Zhanel Toleubek	zhanel.toleubek27@gmail.com	77010000027
28	Yerbolat Kairov	yerbolat.kairov28@gmail.com	77010000028
29	Yerlan Amanova	yerlan.amanova29@gmail.com	77010000029
30	Moldir Toleubek	moldir.toleubek30@gmail.com	77010000030
31	Kanat Kudaibergen	kanat.kudaibergen31@gmail.com	77010000031
32	Nurlan Omarova	nurlan.omarova32@gmail.com	77010000032
33	Saule Dzhaksybekov	saule.dzhaksybekov33@gmail.com	77010000033
34	Adilet Kairov	adilet.kairov34@gmail.com	77010000034
35	Dinara Tulegenov	dinara.tulegenov35@gmail.com	77010000035
36	Aruzhan Bekova	aruzhan.bekova36@gmail.com	77010000036
37	Gaukhar Zhumagulova	gaukhar.zhumagulova37@gmail.com	77010000037
38	Madina Zhandosov	madina.zhandosov38@gmail.com	77010000038
39	Madina Serikov	madina.serikov39@gmail.com	77010000039
40	Symbat Yerimbetova	symbat.yerimbetova40@gmail.com	77010000040
41	Adilet Ospanova	adilet.ospanova41@gmail.com	77010000041
42	Saule Amanova	saule.amanova42@gmail.com	77010000042
43	Aselya Yesimova	aselya.yesimova43@gmail.com	77010000043
44	Yergali Toleubek	yergali.toleubek44@gmail.com	77010000044
45	Marat Zhandosov	marat.zhandosov45@gmail.com	77010000045
46	Ruslan Yerimbetova	ruslan.yerimbetova46@gmail.com	77010000046
47	Saltanat Zhaksybekov	saltanat.zhaksybekov47@gmail.com	77010000047
48	Yergali Zhumagulova	yergali.zhumagulova48@gmail.com	77010000048
49	Zhanel Serikov	zhanel.serikov49@gmail.com	77010000049
50	Alibek Akhmetov	alibek.akhmetov50@gmail.com	77010000050
51	Aliya Zhandosov	aliya.zhandosov51@gmail.com	77010000051
52	Aruzhan Sadykov	aruzhan.sadykov52@gmail.com	77010000052
53	Ruslan Tulegenov	ruslan.tulegenov53@gmail.com	77010000053
54	Aidos Dzhaksybekov	aidos.dzhaksybekov54@gmail.com	77010000054
55	Yerbolat Omarova	yerbolat.omarova55@gmail.com	77010000055
56	Alibek Amanova	alibek.amanova56@gmail.com	77010000056
57	Yerbolat Satpayeva	yerbolat.satpayeva57@gmail.com	77010000057
58	Zhanel Amanova	zhanel.amanova58@gmail.com	77010000058
59	Zarina Serikov	zarina.serikov59@gmail.com	77010000059
60	Dinara Zhandosov	dinara.zhandosov60@gmail.com	77010000060
61	Alibek Kudaibergen	alibek.kudaibergen61@gmail.com	77010000061
62	Daulet Omarova	daulet.omarova62@gmail.com	77010000062
63	Aizhan Toleubek	aizhan.toleubek63@gmail.com	77010000063
64	Gaukhar Nurlanova	gaukhar.nurlanova64@gmail.com	77010000064
65	Arman Omarova	arman.omarova65@gmail.com	77010000065
66	Aselya Kudaibergen	aselya.kudaibergen66@gmail.com	77010000066
67	Daulet Satpayeva	daulet.satpayeva67@gmail.com	77010000067
68	Yerbolat Serikov	yerbolat.serikov68@gmail.com	77010000068
69	Yerbolat Bayseitova	yerbolat.bayseitova69@gmail.com	77010000069
70	Gulnara Sadykov	gulnara.sadykov70@gmail.com	77010000070
71	Arman Zhumagulova	arman.zhumagulova71@gmail.com	77010000071
72	Gulnara Zhandosov	gulnara.zhandosov72@gmail.com	77010000072
73	Sanzhar Kairov	sanzhar.kairov73@gmail.com	77010000073
74	Dastan Zhumagulova	dastan.zhumagulova74@gmail.com	77010000074
75	Saule Satpayeva	saule.satpayeva75@gmail.com	77010000075
76	Nurbek Bekova	nurbek.bekova76@gmail.com	77010000076
77	Zhanel Bayseitova	zhanel.bayseitova77@gmail.com	77010000077
78	Timur Serikov	timur.serikov78@gmail.com	77010000078
79	Gaukhar Zhandosov	gaukhar.zhandosov79@gmail.com	77010000079
80	Saltanat Kairov	saltanat.kairov80@gmail.com	77010000080
81	Alibek Bayseitova	alibek.bayseitova81@gmail.com	77010000081
82	Saule Serikov	saule.serikov82@gmail.com	77010000082
83	Zarina Omarova	zarina.omarova83@gmail.com	77010000083
84	Kanat Omarova	kanat.omarova84@gmail.com	77010000084
85	Aruzhan Kudaibergen	aruzhan.kudaibergen85@gmail.com	77010000085
86	Sanzhar Amanova	sanzhar.amanova86@gmail.com	77010000086
87	Serik Amanova	serik.amanova87@gmail.com	77010000087
88	Kanat Bekova	kanat.bekova88@gmail.com	77010000088
89	Timur Toleubek	timur.toleubek89@gmail.com	77010000089
90	Yergali Bekova	yergali.bekova90@gmail.com	77010000090
91	Daulet Ospanova	daulet.ospanova91@gmail.com	77010000091
92	Gaukhar Bekova	gaukhar.bekova92@gmail.com	77010000092
93	Madina Sadykov	madina.sadykov93@gmail.com	77010000093
94	Aliya Dzhaksybekov	aliya.dzhaksybekov94@gmail.com	77010000094
95	Timur Yerimbetova	timur.yerimbetova95@gmail.com	77010000095
96	Aidos Zhumagulova	aidos.zhumagulova96@gmail.com	77010000096
97	Gaukhar Toleubek	gaukhar.toleubek97@gmail.com	77010000097
98	Adilet Toleubek	adilet.toleubek98@gmail.com	77010000098
99	Arman Kudaibergen	arman.kudaibergen99@gmail.com	77010000099
100	Aruzhan Akhmetov	aruzhan.akhmetov100@gmail.com	77010000100
\.


--
-- Data for Name: reservation; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.reservation (res_id, book_id, member_id, reservation_date, status) FROM stdin;
1	94	61	2026-02-02	f
2	82	98	2026-02-03	t
3	97	50	2026-02-04	f
4	68	96	2026-02-05	t
5	22	43	2026-02-06	f
6	80	2	2026-02-07	t
7	37	14	2026-02-08	f
8	81	93	2026-02-09	t
9	74	64	2026-02-10	f
10	66	4	2026-02-11	t
11	50	97	2026-02-12	f
12	23	82	2026-02-13	t
13	86	60	2026-02-14	f
14	24	85	2026-02-15	t
15	19	75	2026-02-16	f
16	11	24	2026-02-17	t
17	34	33	2026-02-18	f
18	54	91	2026-02-19	t
19	84	31	2026-02-20	f
20	14	18	2026-02-21	t
21	99	61	2026-02-22	f
22	64	98	2026-02-23	t
23	13	50	2026-02-24	f
24	55	96	2026-02-25	t
25	65	43	2026-02-26	f
26	3	2	2026-02-27	t
27	36	14	2026-02-28	f
28	29	93	2026-03-01	t
29	89	64	2026-03-02	f
30	38	4	2026-03-03	t
31	62	97	2026-03-04	f
32	71	82	2026-03-05	t
33	59	60	2026-03-06	f
34	100	85	2026-03-07	t
35	10	75	2026-03-08	f
36	57	24	2026-03-09	t
37	93	33	2026-03-10	f
38	92	91	2026-03-11	t
39	51	31	2026-03-12	f
40	69	18	2026-03-13	t
41	79	61	2026-03-14	f
42	28	98	2026-03-15	t
43	63	50	2026-03-16	f
44	87	96	2026-03-17	t
45	30	43	2026-03-18	f
46	31	2	2026-03-19	t
47	91	14	2026-03-20	f
48	15	93	2026-03-21	t
49	2	64	2026-03-22	f
50	75	4	2026-03-23	t
51	41	97	2026-03-24	f
52	78	82	2026-03-25	t
53	39	60	2026-03-26	f
54	76	85	2026-03-27	t
55	67	75	2026-03-28	f
56	1	24	2026-03-29	t
57	20	33	2026-03-30	f
58	18	91	2026-03-31	t
59	21	31	2026-04-01	f
60	45	18	2026-04-02	t
61	95	61	2026-04-03	f
62	88	98	2026-04-04	t
63	17	50	2026-04-05	f
64	77	96	2026-04-06	t
65	43	43	2026-04-07	f
66	35	2	2026-04-08	t
67	83	14	2026-04-09	f
68	44	93	2026-04-10	t
69	73	64	2026-04-11	f
70	85	4	2026-04-12	t
71	33	97	2026-04-13	f
72	8	82	2026-04-14	t
73	9	60	2026-04-15	f
74	60	85	2026-04-16	t
75	5	75	2026-04-17	f
76	96	24	2026-04-18	t
77	6	33	2026-04-19	f
78	52	91	2026-04-20	t
79	32	31	2026-04-21	f
80	53	18	2026-04-22	t
81	4	61	2026-04-23	f
82	90	98	2026-04-24	t
83	47	50	2026-04-25	f
84	42	96	2026-04-26	t
85	25	43	2026-04-27	f
86	58	2	2026-04-28	t
87	70	14	2026-04-29	f
88	48	93	2026-04-30	t
89	26	64	2026-05-01	f
90	61	4	2026-05-02	t
91	7	97	2026-05-03	f
92	12	82	2026-05-04	t
93	56	60	2026-05-05	f
94	40	85	2026-05-06	t
95	46	75	2026-05-07	f
96	49	24	2026-05-08	t
97	27	33	2026-05-09	f
98	98	91	2026-05-10	t
99	72	31	2026-05-11	f
100	16	18	2026-05-12	t
\.


--
-- Name: authors_author_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.authors_author_id_seq', 104, true);


--
-- Name: books_book_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.books_book_id_seq', 100, true);


--
-- Name: fines_fine_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.fines_fine_id_seq', 35, true);


--
-- Name: loans_loan_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.loans_loan_id_seq', 103, true);


--
-- Name: members_member_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.members_member_id_seq', 103, true);


--
-- Name: reservation_res_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.reservation_res_id_seq', 100, true);


--
-- Name: authors_book authors_book_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.authors_book
    ADD CONSTRAINT authors_book_pkey PRIMARY KEY (author_id, book_id);


--
-- Name: authors authors_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.authors
    ADD CONSTRAINT authors_pkey PRIMARY KEY (author_id);


--
-- Name: books books_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.books
    ADD CONSTRAINT books_pkey PRIMARY KEY (book_id);


--
-- Name: fines fines_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.fines
    ADD CONSTRAINT fines_pkey PRIMARY KEY (fine_id);


--
-- Name: loans loans_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.loans
    ADD CONSTRAINT loans_pkey PRIMARY KEY (loan_id);


--
-- Name: members members_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.members
    ADD CONSTRAINT members_pkey PRIMARY KEY (member_id);


--
-- Name: reservation reservation_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.reservation
    ADD CONSTRAINT reservation_pkey PRIMARY KEY (res_id);


--
-- Name: idx_loans_book_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_loans_book_id ON public.loans USING btree (book_id);


--
-- Name: loans loans_late_return_fine; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER loans_late_return_fine AFTER UPDATE OF return_date ON public.loans FOR EACH ROW EXECUTE FUNCTION public.trg_create_fine();


--
-- Name: authors_book authors_book_author_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.authors_book
    ADD CONSTRAINT authors_book_author_id_fkey FOREIGN KEY (author_id) REFERENCES public.authors(author_id);


--
-- Name: authors_book authors_book_book_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.authors_book
    ADD CONSTRAINT authors_book_book_id_fkey FOREIGN KEY (book_id) REFERENCES public.books(book_id);


--
-- Name: fines fines_loan_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.fines
    ADD CONSTRAINT fines_loan_id_fkey FOREIGN KEY (loan_id) REFERENCES public.loans(loan_id);


--
-- Name: loans loans_book_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.loans
    ADD CONSTRAINT loans_book_id_fkey FOREIGN KEY (book_id) REFERENCES public.books(book_id);


--
-- Name: loans loans_member_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.loans
    ADD CONSTRAINT loans_member_id_fkey FOREIGN KEY (member_id) REFERENCES public.members(member_id);


--
-- Name: reservation reservation_book_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.reservation
    ADD CONSTRAINT reservation_book_id_fkey FOREIGN KEY (book_id) REFERENCES public.books(book_id);


--
-- Name: reservation reservation_member_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.reservation
    ADD CONSTRAINT reservation_member_id_fkey FOREIGN KEY (member_id) REFERENCES public.members(member_id);


--
-- PostgreSQL database dump complete
--

\unrestrict SaUbYmz2D0BEKsFYHbt4qFRFH0K800c8zXda0cplQI6QvcoWlcM2v4WDiZ07b2e

