--
-- PostgreSQL database dump
--

\restrict qUEGMgg0HRchjY3zccSgefHYBBX0PzduddR5ez9mK3M6L5Gf71t5AgJ2uBTYah5

-- Dumped from database version 18.3
-- Dumped by pg_dump version 18.3

-- Started on 2026-05-05 00:01:37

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
-- TOC entry 910 (class 1247 OID 17165)
-- Name: cyrillic_25; Type: DOMAIN; Schema: public; Owner: postgres
--

CREATE DOMAIN public.cyrillic_25 AS character varying(25)
	CONSTRAINT cyrillic_25_check CHECK (((VALUE)::text ~ '^[А-ЯЁа-яё ]*$'::text));


ALTER DOMAIN public.cyrillic_25 OWNER TO postgres;

--
-- TOC entry 906 (class 1247 OID 17162)
-- Name: cyrillic_50; Type: DOMAIN; Schema: public; Owner: postgres
--

CREATE DOMAIN public.cyrillic_50 AS character varying(50)
	CONSTRAINT cyrillic_50_check CHECK (((VALUE)::text ~ '^[А-ЯЁа-яё ]*$'::text));


ALTER DOMAIN public.cyrillic_50 OWNER TO postgres;

--
-- TOC entry 890 (class 1247 OID 17150)
-- Name: latin_digits_25; Type: DOMAIN; Schema: public; Owner: postgres
--

CREATE DOMAIN public.latin_digits_25 AS character varying(25)
	CONSTRAINT latin_digits_25_check CHECK (((VALUE)::text ~ '^[A-Za-z0-9.\- /]*$'::text));


ALTER DOMAIN public.latin_digits_25 OWNER TO postgres;

--
-- TOC entry 886 (class 1247 OID 17147)
-- Name: latin_digits_50; Type: DOMAIN; Schema: public; Owner: postgres
--

CREATE DOMAIN public.latin_digits_50 AS character varying(50)
	CONSTRAINT latin_digits_50_check CHECK (((VALUE)::text ~ '^[A-Za-z0-9@._\-]*$'::text));


ALTER DOMAIN public.latin_digits_50 OWNER TO postgres;

--
-- TOC entry 898 (class 1247 OID 17156)
-- Name: mixed_100; Type: DOMAIN; Schema: public; Owner: postgres
--

CREATE DOMAIN public.mixed_100 AS character varying(100)
	CONSTRAINT mixed_100_check CHECK (((VALUE)::text ~ '^[А-ЯЁа-яёA-Za-z0-9 .,!?:;()\"''-]*$'::text));


ALTER DOMAIN public.mixed_100 OWNER TO postgres;

--
-- TOC entry 894 (class 1247 OID 17153)
-- Name: mixed_200; Type: DOMAIN; Schema: public; Owner: postgres
--

CREATE DOMAIN public.mixed_200 AS character varying(200)
	CONSTRAINT mixed_200_check CHECK (((VALUE)::text ~ '^[А-ЯЁа-яёA-Za-z0-9 .,!?:;()\"''-]*$'::text));


ALTER DOMAIN public.mixed_200 OWNER TO postgres;

--
-- TOC entry 902 (class 1247 OID 17159)
-- Name: mixed_50; Type: DOMAIN; Schema: public; Owner: postgres
--

CREATE DOMAIN public.mixed_50 AS character varying(50)
	CONSTRAINT mixed_50_check CHECK (((VALUE)::text ~ '^[А-ЯЁа-яёA-Za-z0-9 .,!?:;()\"''-]*$'::text));


ALTER DOMAIN public.mixed_50 OWNER TO postgres;

--
-- TOC entry 882 (class 1247 OID 17144)
-- Name: phone_25; Type: DOMAIN; Schema: public; Owner: postgres
--

CREATE DOMAIN public.phone_25 AS character varying(25)
	CONSTRAINT phone_25_check CHECK (((VALUE)::text ~ '^[0-9+\-() ]*$'::text));


ALTER DOMAIN public.phone_25 OWNER TO postgres;

--
-- TOC entry 878 (class 1247 OID 17141)
-- Name: threat_level; Type: DOMAIN; Schema: public; Owner: postgres
--

CREATE DOMAIN public.threat_level AS integer
	CONSTRAINT threat_level_check CHECK ((VALUE IS NOT NULL));


ALTER DOMAIN public.threat_level OWNER TO postgres;

--
-- TOC entry 251 (class 1255 OID 17314)
-- Name: avg_response_time(integer); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.avg_response_time(p_employee_id integer) RETURNS numeric
    LANGUAGE plpgsql
    AS $$DECLARE avg_hours NUMERIC(10,2); 
BEGIN SELECT AVG(EXTRACT(EPOCH FROM (i.Дата_изменения - i.Дата_появления)) / 3600) 
INTO avg_hours FROM Инцидент i 
WHERE i.ID_сотрудника = p_employee_id AND i.Статус = 'Закрыт'; 
RETURN COALESCE(avg_hours, 0); 
END;$$;


ALTER FUNCTION public.avg_response_time(p_employee_id integer) OWNER TO postgres;

--
-- TOC entry 256 (class 1255 OID 17335)
-- Name: check_employee_workload(); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.check_employee_workload() RETURNS trigger
    LANGUAGE plpgsql
    AS $$DECLARE v_count INT; BEGIN SELECT COUNT(*) INTO v_count FROM Инцидент WHERE ID_сотрудника = NEW.ID_сотрудника AND Статус IN ('Новый', 'В работе', 'Локализован'); IF v_count >= 5 THEN RAISE EXCEPTION 'Сотрудник ID=% уже имеет % активных инцидентов. Максимум: 5', NEW.ID_сотрудника, v_count; END IF; RETURN NEW; END;$$;


ALTER FUNCTION public.check_employee_workload() OWNER TO postgres;

--
-- TOC entry 254 (class 1255 OID 17331)
-- Name: check_fire_threat(); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.check_fire_threat() RETURNS trigger
    LANGUAGE plpgsql
    AS $$BEGIN IF NEW.Тип = 'Пожар' AND NEW.Степень_угрозы < 4 THEN RAISE EXCEPTION 'Для инцидента типа "Пожар" степень угрозы должна быть 4 или 5. Указано: %', NEW.Степень_угрозы; END IF; RETURN NEW; END;$$;


ALTER FUNCTION public.check_fire_threat() OWNER TO postgres;

--
-- TOC entry 231 (class 1255 OID 17315)
-- Name: check_threat_level(integer); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.check_threat_level(p_incident_id integer) RETURNS boolean
    LANGUAGE plpgsql
    AS $$DECLARE v_level INT; BEGIN SELECT Степень_угрозы INTO v_level FROM Инцидент WHERE ID_инцидента = p_incident_id; IF NOT FOUND THEN RETURN FALSE; END IF; IF v_level BETWEEN 1 AND 5 THEN RETURN TRUE; ELSE RETURN FALSE; END IF; END;$$;


ALTER FUNCTION public.check_threat_level(p_incident_id integer) OWNER TO postgres;

--
-- TOC entry 236 (class 1255 OID 17322)
-- Name: check_threat_level_trigger(); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.check_threat_level_trigger() RETURNS trigger
    LANGUAGE plpgsql
    AS $$BEGIN IF NEW.Степень_угрозы < 1 OR NEW.Степень_угрозы > 5 THEN RAISE EXCEPTION 'Некорректная степень угрозы: %. Допустимый диапазон: 1-5', NEW.Степень_угрозы; END IF; RETURN NEW; END;$$;


ALTER FUNCTION public.check_threat_level_trigger() OWNER TO postgres;

--
-- TOC entry 232 (class 1255 OID 17316)
-- Name: count_incidents_by_period(timestamp without time zone, timestamp without time zone); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.count_incidents_by_period(p_start_date timestamp without time zone, p_end_date timestamp without time zone) RETURNS integer
    LANGUAGE plpgsql
    AS $$DECLARE v_count INT; BEGIN SELECT COUNT(*) INTO v_count FROM Инцидент WHERE Дата_появления BETWEEN p_start_date AND p_end_date; RETURN v_count; END;$$;


ALTER FUNCTION public.count_incidents_by_period(p_start_date timestamp without time zone, p_end_date timestamp without time zone) OWNER TO postgres;

--
-- TOC entry 239 (class 1255 OID 17328)
-- Name: count_incidents_by_type(timestamp without time zone, timestamp without time zone, character varying); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.count_incidents_by_type(p_start_date timestamp without time zone, p_end_date timestamp without time zone, p_type character varying) RETURNS integer
    LANGUAGE plpgsql
    AS $$DECLARE v_count INT; BEGIN SELECT COUNT(*) INTO v_count FROM Инцидент WHERE Дата_появления BETWEEN p_start_date AND p_end_date AND Тип = p_type; RETURN v_count; END;$$;


ALTER FUNCTION public.count_incidents_by_type(p_start_date timestamp without time zone, p_end_date timestamp without time zone, p_type character varying) OWNER TO postgres;

--
-- TOC entry 252 (class 1255 OID 17329)
-- Name: employee_rating(integer); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.employee_rating(p_limit integer DEFAULT 5) RETURNS TABLE("Сотрудник" character varying, "Среднее_время_часов" numeric, "Закрыто_инцидентов" bigint)
    LANGUAGE plpgsql
    AS $$BEGIN RETURN QUERY SELECT (e.Фамилия || ' ' || e.Имя)::VARCHAR(100), AVG(EXTRACT(EPOCH FROM (i.Дата_изменения - i.Дата_появления)) / 3600)::NUMERIC(10,2), COUNT(i.ID_инцидента) FROM Сотрудник e JOIN Инцидент i ON e.ID_сотрудника = i.ID_сотрудника WHERE i.Статус = 'Закрыт' GROUP BY e.ID_сотрудника, e.Фамилия, e.Имя HAVING COUNT(i.ID_инцидента) > 0 ORDER BY AVG(EXTRACT(EPOCH FROM (i.Дата_изменения - i.Дата_появления)) / 3600) ASC LIMIT p_limit; END;$$;


ALTER FUNCTION public.employee_rating(p_limit integer) OWNER TO postgres;

--
-- TOC entry 234 (class 1255 OID 17318)
-- Name: log_incident_insert(); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.log_incident_insert() RETURNS trigger
    LANGUAGE plpgsql
    AS $$BEGIN INSERT INTO Журнал_изменений (ID_инцидента, Тип_действия, Старое_значение, Новое_значение, Пользователь, Дата) VALUES (NEW.ID_инцидента, 'INSERT', NULL, NEW.Статус, CURRENT_USER, NOW()); RETURN NEW; END;$$;


ALTER FUNCTION public.log_incident_insert() OWNER TO postgres;

--
-- TOC entry 235 (class 1255 OID 17320)
-- Name: log_incident_update(); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.log_incident_update() RETURNS trigger
    LANGUAGE plpgsql
    AS $$BEGIN INSERT INTO Журнал_изменений (ID_инцидента, Тип_действия, Старое_значение, Новое_значение, Пользователь, Дата) VALUES (NEW.ID_инцидента, 'UPDATE', OLD.Статус, NEW.Статус, CURRENT_USER, NOW()); RETURN NEW; END;$$;


ALTER FUNCTION public.log_incident_update() OWNER TO postgres;

--
-- TOC entry 237 (class 1255 OID 17324)
-- Name: prevent_delete_open_incident(); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.prevent_delete_open_incident() RETURNS trigger
    LANGUAGE plpgsql
    AS $$BEGIN IF OLD.Статус <> 'Закрыт' THEN RAISE EXCEPTION 'Нельзя удалить инцидент ID=%. Статус: %. Удаление возможно только для закрытых инцидентов.', OLD.ID_инцидента, OLD.Статус; END IF; RETURN OLD; END;$$;


ALTER FUNCTION public.prevent_delete_open_incident() OWNER TO postgres;

--
-- TOC entry 253 (class 1255 OID 17330)
-- Name: source_statistics(); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.source_statistics() RETURNS TABLE("Источник" character varying, "Тип_источника" character varying, "Количество" bigint, "Средняя_угроза" numeric, "Последний_инцидент" timestamp without time zone)
    LANGUAGE plpgsql
    AS $$BEGIN RETURN QUERY SELECT s.Название::VARCHAR(50), s.Тип::VARCHAR(50), COUNT(i.ID_инцидента), AVG(i.Степень_угрозы)::NUMERIC(3,1), MAX(i.Дата_появления) FROM Источник s LEFT JOIN Инцидент i ON s.ID_источника = i.ID_источника GROUP BY s.ID_источника, s.Название, s.Тип ORDER BY Количество DESC; END;$$;


ALTER FUNCTION public.source_statistics() OWNER TO postgres;

--
-- TOC entry 233 (class 1255 OID 17317)
-- Name: top_vulnerabilities(integer); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.top_vulnerabilities(p_limit integer DEFAULT 5) RETURNS TABLE("id_уязвимости" integer, "Название" character varying, "Тип" character varying, "Статус" character varying, "Количество" bigint)
    LANGUAGE plpgsql
    AS $$BEGIN RETURN QUERY SELECT v.ID_уязвимости, v.Название::VARCHAR(50), v.Тип::VARCHAR(50), v.Статус::VARCHAR(25), COUNT(i.ID_инцидента) AS Количество FROM Уязвимость v JOIN Инцидент i ON v.ID_уязвимости = i.ID_уязвимости GROUP BY v.ID_уязвимости, v.Название, v.Тип, v.Статус ORDER BY Количество DESC LIMIT p_limit; END;$$;


ALTER FUNCTION public.top_vulnerabilities(p_limit integer) OWNER TO postgres;

--
-- TOC entry 238 (class 1255 OID 17326)
-- Name: update_last_modified(); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.update_last_modified() RETURNS trigger
    LANGUAGE plpgsql
    AS $$BEGIN NEW.Дата_изменения = NOW(); RETURN NEW; END;$$;


ALTER FUNCTION public.update_last_modified() OWNER TO postgres;

--
-- TOC entry 255 (class 1255 OID 17333)
-- Name: update_vulnerability_on_close(); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.update_vulnerability_on_close() RETURNS trigger
    LANGUAGE plpgsql
    AS $$BEGIN IF NEW.Статус = 'Закрыт' AND OLD.Статус <> 'Закрыт' THEN UPDATE Уязвимость SET Статус = 'В работе' WHERE ID_уязвимости = NEW.ID_уязвимости AND Статус = 'Открыта'; END IF; RETURN NEW; END;$$;


ALTER FUNCTION public.update_vulnerability_on_close() OWNER TO postgres;

SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- TOC entry 230 (class 1259 OID 17293)
-- Name: Журнал_изменений; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public."Журнал_изменений" (
    "id_записи" integer NOT NULL,
    "id_инцидента" integer NOT NULL,
    "Тип_действия" public.latin_digits_25 CONSTRAINT "Журнал_изменени_Тип_действия_not_null" NOT NULL,
    "Старое_значение" public.cyrillic_25,
    "Новое_значение" public.cyrillic_25 CONSTRAINT "Журнал_изменен_Новое_значени_not_null" NOT NULL,
    "Пользователь" public.latin_digits_50 CONSTRAINT "Журнал_изменени_Пользователь_not_null" NOT NULL,
    "Дата" timestamp without time zone DEFAULT now() NOT NULL
);


ALTER TABLE public."Журнал_изменений" OWNER TO postgres;

--
-- TOC entry 229 (class 1259 OID 17292)
-- Name: Журнал_изменений_id_записи_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public."Журнал_изменений_id_записи_seq"
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public."Журнал_изменений_id_записи_seq" OWNER TO postgres;

--
-- TOC entry 5030 (class 0 OID 0)
-- Dependencies: 229
-- Name: Журнал_изменений_id_записи_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public."Журнал_изменений_id_записи_seq" OWNED BY public."Журнал_изменений"."id_записи";


--
-- TOC entry 228 (class 1259 OID 17232)
-- Name: Инцидент; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public."Инцидент" (
    "id_инцидента" integer NOT NULL,
    "id_источника" integer NOT NULL,
    "id_уязвимости" integer NOT NULL,
    "id_сотрудника" integer,
    "id_меры_реагирования" integer NOT NULL,
    "Тип" public.mixed_50 NOT NULL,
    "Степень_угрозы" public.threat_level NOT NULL,
    "Статус" public.cyrillic_25 NOT NULL,
    "Описание" public.mixed_200,
    "Дата_появления" timestamp without time zone DEFAULT now() NOT NULL,
    "Дата_изменения" timestamp without time zone DEFAULT now() NOT NULL
);


ALTER TABLE public."Инцидент" OWNER TO postgres;

--
-- TOC entry 227 (class 1259 OID 17231)
-- Name: Инцидент_id_инцидента_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public."Инцидент_id_инцидента_seq"
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public."Инцидент_id_инцидента_seq" OWNER TO postgres;

--
-- TOC entry 5031 (class 0 OID 0)
-- Dependencies: 227
-- Name: Инцидент_id_инцидента_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public."Инцидент_id_инцидента_seq" OWNED BY public."Инцидент"."id_инцидента";


--
-- TOC entry 220 (class 1259 OID 17180)
-- Name: Источник; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public."Источник" (
    "id_источника" integer NOT NULL,
    "Название" public.mixed_50 NOT NULL,
    "Тип" public.mixed_50 NOT NULL
);


ALTER TABLE public."Источник" OWNER TO postgres;

--
-- TOC entry 219 (class 1259 OID 17179)
-- Name: Источник_id_источника_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public."Источник_id_источника_seq"
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public."Источник_id_источника_seq" OWNER TO postgres;

--
-- TOC entry 5032 (class 0 OID 0)
-- Dependencies: 219
-- Name: Источник_id_источника_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public."Источник_id_источника_seq" OWNED BY public."Источник"."id_источника";


--
-- TOC entry 226 (class 1259 OID 17220)
-- Name: Мера_реагирования; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public."Мера_реагирования" (
    "id_меры_реагирования" integer CONSTRAINT "Мера_реагирова_id_меры_реагиро_not_null" NOT NULL,
    "Название" public.mixed_50 NOT NULL,
    "Описание" public.mixed_200 NOT NULL
);


ALTER TABLE public."Мера_реагирования" OWNER TO postgres;

--
-- TOC entry 225 (class 1259 OID 17219)
-- Name: Мера_реагирован_id_меры_реагиров_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public."Мера_реагирован_id_меры_реагиров_seq"
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public."Мера_реагирован_id_меры_реагиров_seq" OWNER TO postgres;

--
-- TOC entry 5033 (class 0 OID 0)
-- Dependencies: 225
-- Name: Мера_реагирован_id_меры_реагиров_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public."Мера_реагирован_id_меры_реагиров_seq" OWNED BY public."Мера_реагирования"."id_меры_реагирования";


--
-- TOC entry 224 (class 1259 OID 17207)
-- Name: Сотрудник; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public."Сотрудник" (
    "id_сотрудника" integer NOT NULL,
    "Фамилия" public.cyrillic_50 NOT NULL,
    "Имя" public.cyrillic_50 NOT NULL,
    "Отчество" public.cyrillic_50,
    "Должность" public.mixed_50 NOT NULL,
    "Телефон" public.phone_25,
    email public.latin_digits_50
);


ALTER TABLE public."Сотрудник" OWNER TO postgres;

--
-- TOC entry 223 (class 1259 OID 17206)
-- Name: Сотрудник_id_сотрудника_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public."Сотрудник_id_сотрудника_seq"
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public."Сотрудник_id_сотрудника_seq" OWNER TO postgres;

--
-- TOC entry 5034 (class 0 OID 0)
-- Dependencies: 223
-- Name: Сотрудник_id_сотрудника_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public."Сотрудник_id_сотрудника_seq" OWNED BY public."Сотрудник"."id_сотрудника";


--
-- TOC entry 222 (class 1259 OID 17192)
-- Name: Уязвимость; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public."Уязвимость" (
    "id_уязвимости" integer NOT NULL,
    "Название" public.mixed_50 NOT NULL,
    "Тип" public.mixed_50 NOT NULL,
    "Версия_ПО" public.latin_digits_25,
    "Статус" public.cyrillic_25 NOT NULL,
    "Дата_обнаружения" timestamp without time zone DEFAULT now() NOT NULL
);


ALTER TABLE public."Уязвимость" OWNER TO postgres;

--
-- TOC entry 221 (class 1259 OID 17191)
-- Name: Уязвимость_id_уязвимости_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public."Уязвимость_id_уязвимости_seq"
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public."Уязвимость_id_уязвимости_seq" OWNER TO postgres;

--
-- TOC entry 5035 (class 0 OID 0)
-- Dependencies: 221
-- Name: Уязвимость_id_уязвимости_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public."Уязвимость_id_уязвимости_seq" OWNED BY public."Уязвимость"."id_уязвимости";


--
-- TOC entry 4839 (class 2604 OID 17296)
-- Name: Журнал_изменений id_записи; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."Журнал_изменений" ALTER COLUMN "id_записи" SET DEFAULT nextval('public."Журнал_изменений_id_записи_seq"'::regclass);


--
-- TOC entry 4836 (class 2604 OID 17235)
-- Name: Инцидент id_инцидента; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."Инцидент" ALTER COLUMN "id_инцидента" SET DEFAULT nextval('public."Инцидент_id_инцидента_seq"'::regclass);


--
-- TOC entry 4831 (class 2604 OID 17183)
-- Name: Источник id_источника; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."Источник" ALTER COLUMN "id_источника" SET DEFAULT nextval('public."Источник_id_источника_seq"'::regclass);


--
-- TOC entry 4835 (class 2604 OID 17223)
-- Name: Мера_реагирования id_меры_реагирования; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."Мера_реагирования" ALTER COLUMN "id_меры_реагирования" SET DEFAULT nextval('public."Мера_реагирован_id_меры_реагиров_seq"'::regclass);


--
-- TOC entry 4834 (class 2604 OID 17210)
-- Name: Сотрудник id_сотрудника; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."Сотрудник" ALTER COLUMN "id_сотрудника" SET DEFAULT nextval('public."Сотрудник_id_сотрудника_seq"'::regclass);


--
-- TOC entry 4832 (class 2604 OID 17195)
-- Name: Уязвимость id_уязвимости; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."Уязвимость" ALTER COLUMN "id_уязвимости" SET DEFAULT nextval('public."Уязвимость_id_уязвимости_seq"'::regclass);


--
-- TOC entry 5024 (class 0 OID 17293)
-- Dependencies: 230
-- Data for Name: Журнал_изменений; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public."Журнал_изменений" ("id_записи", "id_инцидента", "Тип_действия", "Старое_значение", "Новое_значение", "Пользователь", "Дата") FROM stdin;
1	26	INSERT	\N	Новый	system_user	2025-01-20 02:15:00
2	27	INSERT	\N	Новый	system_user	2025-01-22 08:45:00
3	28	INSERT	\N	Новый	system_user	2025-02-05 23:30:00
4	29	INSERT	\N	Новый	system_user	2025-02-10 19:10:00
5	30	INSERT	\N	Новый	system_user	2025-02-28 22:00:00
6	31	INSERT	\N	Новый	system_user	2025-03-01 07:30:00
7	32	INSERT	\N	Новый	system_user	2025-03-05 14:45:00
8	33	INSERT	\N	Новый	system_user	2025-03-12 09:20:00
9	34	INSERT	\N	Новый	system_user	2025-03-18 11:10:00
10	35	INSERT	\N	Новый	system_user	2025-03-22 16:55:00
11	36	INSERT	\N	Новый	system_user	2025-04-01 01:40:00
12	37	INSERT	\N	Новый	system_user	2025-04-15 20:30:00
13	26	UPDATE	Новый	В работе	ivanov_sp	2025-01-20 08:00:00
14	26	UPDATE	В работе	Закрыт	ivanov_sp	2025-01-21 17:30:00
15	27	UPDATE	Новый	В работе	fedorova_od	2025-01-22 09:00:00
16	27	UPDATE	В работе	Закрыт	fedorova_od	2025-01-22 12:00:00
17	28	UPDATE	Новый	В работе	sidorov_ma	2025-02-06 00:15:00
18	28	UPDATE	В работе	Локализован	sidorov_ma	2025-02-06 02:30:00
19	28	UPDATE	Локализован	Закрыт	sidorov_ma	2025-02-07 10:00:00
20	29	UPDATE	Новый	В работе	vasilev_ip	2025-02-10 19:30:00
21	29	UPDATE	В работе	Закрыт	vasilev_ip	2025-02-12 15:45:00
22	31	UPDATE	Новый	В работе	kozlov_ds	2025-03-01 08:00:00
23	31	UPDATE	В работе	Закрыт	kozlov_ds	2025-03-02 16:20:00
24	34	UPDATE	Новый	В работе	kozlov_ds	2025-03-18 12:00:00
25	34	UPDATE	В работе	Локализован	kozlov_ds	2025-03-19 10:45:00
26	52	INSERT	\N	Новый	postgres	2026-05-04 22:08:35.475868
27	52	UPDATE	Новый	В работе	postgres	2026-05-04 22:09:18.847227
28	26	UPDATE	Закрыт	Закрыт	postgres	2026-05-04 22:11:19.945783
29	26	UPDATE	Закрыт	Закрыт	postgres	2026-05-04 22:17:11.010229
30	26	UPDATE	Закрыт	Закрыт	postgres	2026-05-04 22:18:24.163738
31	26	UPDATE	Закрыт	Закрыт	postgres	2026-05-04 22:19:32.735929
32	34	UPDATE	Локализован	Закрыт	postgres	2026-05-04 22:24:54.431094
33	36	UPDATE	В работе	Закрыт	postgres	2026-05-04 22:26:36.744967
34	57	INSERT	\N	Новый	postgres	2026-05-04 22:27:48.057913
35	58	INSERT	\N	Новый	postgres	2026-05-04 22:28:01.85486
36	65	INSERT	\N	Новый	postgres	2026-05-04 23:28:37.995864
37	65	UPDATE	Новый	В работе	postgres	2026-05-04 23:29:41.875671
38	26	UPDATE	Закрыт	Закрыт	postgres	2026-05-04 23:33:48.199552
39	37	UPDATE	Новый	Закрыт	postgres	2026-05-04 23:39:18.472201
\.


--
-- TOC entry 5022 (class 0 OID 17232)
-- Dependencies: 228
-- Data for Name: Инцидент; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public."Инцидент" ("id_инцидента", "id_источника", "id_уязвимости", "id_сотрудника", "id_меры_реагирования", "Тип", "Степень_угрозы", "Статус", "Описание", "Дата_появления", "Дата_изменения") FROM stdin;
26	1	17	5	9	Нарушение периметра	3	Закрыт	Обновлённое описание: проверка триггера	2025-01-20 02:15:00	2026-05-04 23:33:48.199552
37	2	21	2	3	Нарушение периметра	2	Закрыт	Камера зафиксировала подозрительную активность на парковке	2025-04-15 20:30:00	2026-05-04 23:39:18.472201
38	3	26	3	9	Несанкционированный доступ	4	Локализован	Дверь пожарного выхода не заблокирована, возможен проход	2025-05-02 10:05:00	2026-05-04 21:29:34.481724
33	7	23	9	10	Несанкционированный доступ	3	Закрыт	Обнаружен сотрудник с истёкшим сроком допуска	2025-03-12 09:20:00	2025-03-13 14:15:00
32	6	24	8	4	Отказ системы	5	Закрыт	Отказ резервного питания серверной, угроза потери данных	2025-03-05 14:45:00	2025-03-07 12:00:00
31	3	19	4	5	Отказ системы	4	Закрыт	Сбой в работе СКУД из-за устаревшей прошивки	2025-03-01 07:30:00	2025-03-03 18:30:00
30	2	21	2	3	Нарушение периметра	2	Закрыт	Отсутствие ИК-подсветки затруднило идентификацию нарушителя	2025-02-28 22:00:00	2025-03-02 09:00:00
29	5	22	10	7	Взлом	5	Закрыт	Сломан турникет главного входа	2025-02-10 19:10:00	2025-02-13 11:20:00
28	4	18	3	2	Взлом	5	Закрыт	Повреждён замок двери запасного выхода, следы взлома	2025-02-05 23:30:00	2025-02-08 15:45:00
27	3	23	7	1	Несанкционированный доступ	4	Закрыт	Попытка прохода по недействительному пропуску	2025-01-22 08:45:00	2025-01-23 16:00:00
34	8	19	4	5	Отказ системы	4	Закрыт	Повторный сбой СКУД, прошивка всё ещё не обновлена	2025-03-18 11:10:00	2026-05-04 22:24:54.431094
36	1	17	5	6	Нарушение периметра	3	Закрыт	Повторное движение у незащищённого окна 1 этажа	2025-04-01 01:40:00	2026-05-04 22:26:36.744967
39	5	22	10	7	Взлом	5	В работе	Повторная поломка турникета после ремонта	2025-05-10 17:25:00	2026-05-04 21:29:34.481724
40	4	18	6	2	Взлом	5	В работе	Ночной патруль обнаружил открытую дверь запасного выхода	2025-05-20 03:15:00	2026-05-04 21:29:34.481724
41	6	24	8	4	Отказ системы	5	В работе	Сбой ИБП, серверная без резервного питания	2025-06-01 12:30:00	2026-05-04 21:29:34.481724
42	7	19	4	5	Отказ системы	3	Локализован	Ошибка аутентификации пользователей СКУД	2025-06-10 08:50:00	2026-05-04 21:29:34.481724
43	9	26	5	7	Затопление	4	В работе	Сработал датчик протечки в подвале	2025-06-15 06:20:00	2026-05-04 21:29:34.481724
44	1	17	5	6	Нарушение периметра	4	Новый	Третье срабатывание датчика у окна без решётки за месяц	2025-07-05 00:45:00	2026-05-04 21:29:34.481724
45	2	21	2	3	Нарушение периметра	2	Новый	Камера зафиксировала постороннего на парковке	2025-07-12 19:00:00	2026-05-04 21:29:34.481724
46	5	26	10	9	Пожар	5	В работе	Задымление на складе Б, сработал датчик дыма	2025-07-18 15:35:00	2026-05-04 21:29:34.481724
47	8	24	8	4	Отказ системы	5	Локализован	Полный отказ системы охлаждения серверной	2025-07-22 11:15:00	2026-05-04 21:29:34.481724
49	4	22	3	7	Взлом	5	Новый	Ночной патруль обнаружил взломанный турникет	2025-08-01 23:10:00	2026-05-04 21:29:34.481724
50	6	25	4	5	Отказ системы	3	Новый	Очередной сбой VPN из-за просроченного сертификата	2025-08-05 09:30:00	2026-05-04 21:29:34.481724
48	3	23	7	1	Несанкционированный доступ	3	Закрыт	Попытка доступа в серверную постороннего сотрудника	2025-07-28 14:50:00	2025-07-30 16:30:00
35	9	25	4	5	Отказ системы	3	Закрыт	Просроченный сертификат VPN, удалённый доступ невозможен	2025-03-22 16:55:00	2025-03-24 10:45:00
52	1	26	3	1	Нарушение периметра	3	В работе	Тестовый инцидент	2026-05-04 22:08:35.475868	2026-05-04 22:09:18.847227
57	3	23	3	1	Нарушение периметра	3	Новый	Тест нагрузки	2026-05-04 22:27:48.057913	2026-05-04 22:27:48.057913
58	3	24	3	1	Нарушение периметра	3	Новый	Тест нагрузки	2026-05-04 22:28:01.85486	2026-05-04 22:28:01.85486
65	6	18	4	1	Нарушение периметра	3	В работе	Тестовый инцидент для проверки триггера	2026-05-04 23:28:37.995864	2026-05-04 23:29:41.875671
\.


--
-- TOC entry 5014 (class 0 OID 17180)
-- Dependencies: 220
-- Data for Name: Источник; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public."Источник" ("id_источника", "Название", "Тип") FROM stdin;
1	Датчик движения периметр 3	Датчик
2	Камера видеонаблюдения КПП-2	Камера
3	Система СКУД главный вход	Система СКУД
4	Патруль ночной смены	Патруль
5	Очевидец Петров А.В.	Очевидец
6	Датчик дыма склад Б	Датчик
7	Камера видеонаблюдения парковка	Камера
8	Система СКУД серверная	Система СКУД
9	Датчик протечки подвал	Датчик
10	Очевидец Иванов С.П.	Очевидец
\.


--
-- TOC entry 5020 (class 0 OID 17220)
-- Dependencies: 226
-- Data for Name: Мера_реагирования; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public."Мера_реагирования" ("id_меры_реагирования", "Название", "Описание") FROM stdin;
1	Блокировка доступа в помещение	Физическая блокировка входа в указанное помещение до выяснения обстоятельств
2	Вызов группы быстрого реагирования	Вызов ГБР для физического пресечения нарушения
3	Проверка записей видеонаблюдения	Просмотр архива камер за указанный период времени
4	Замена неисправного оборудования	Демонтаж старого и установка нового оборудования
5	Обновление программного обеспечения	Установка актуальной версии ПО или прошивки
6	Усиление физической охраны периметра	Выставление дополнительного поста охраны по периметру
7	Ремонт инженерных систем	Восстановление работоспособности инженерных систем здания
8	Эвакуация персонала	Организованная эвакуация сотрудников согласно плану
9	Изоляция зоны нарушения	Ограничение доступа в зону, где зафиксировано нарушение
10	Оповещение руководства	Немедленное информирование ответственных лиц об инциденте
\.


--
-- TOC entry 5018 (class 0 OID 17207)
-- Dependencies: 224
-- Data for Name: Сотрудник; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public."Сотрудник" ("id_сотрудника", "Фамилия", "Имя", "Отчество", "Должность", "Телефон", email) FROM stdin;
1	Иванов	Сергей	Петрович	Начальник охраны	+7(926)111-22-33	ivanov@security.ru
2	Петрова	Анна	Игоревна	Оператор видеонаблюдения	+7(926)222-33-44	petrova@security.ru
3	Сидоров	Михаил	Александрович	Дежурный охранник	+7(926)333-44-55	sidorov@security.ru
4	Козлов	Дмитрий	Сергеевич	Системный администратор	+7(926)444-55-66	kozlov@security.ru
5	Новикова	Елена	Викторовна	Специалист по физической защите	+7(926)555-66-77	novikova@security.ru
6	Морозов	Алексей	Николаевич	Дежурный охранник	+7(926)666-77-88	morozov@security.ru
7	Фёдорова	Ольга	Дмитриевна	Оператор СКУД	+7(926)777-88-99	fedorova@security.ru
8	Григорьев	Павел	Андреевич	Инженер по безопасности	+7(926)888-99-00	grigorev@security.ru
9	Смирнова	Татьяна	Ивановна	Администратор безопасности	+7(926)999-00-11	smirnova@security.ru
10	Васильев	Игорь	Петрович	Сотрудник патруля	+7(926)000-11-22	vasilev@security.ru
\.


--
-- TOC entry 5016 (class 0 OID 17192)
-- Dependencies: 222
-- Data for Name: Уязвимость; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public."Уязвимость" ("id_уязвимости", "Название", "Тип", "Версия_ПО", "Статус", "Дата_обнаружения") FROM stdin;
18	Замок двери запасного выхода	Физическая	\N	В работе	2025-02-20 14:30:00
20	Отсутствие антивируса на АРМ охраны	Программная	\N	Исправлена	2024-12-05 11:00:00
22	Сломанный турникет главного входа	Физическая	\N	В работе	2025-03-10 16:20:00
23	Неактуальный список доступа сотрудников	Организационная	\N	Открыта	2025-02-01 12:00:00
24	Отсутствие резервного питания серверной	Аппаратная	APC Smart-UPS 1500	Исправлена	2024-11-20 10:30:00
25	Просроченный сертификат VPN	Программная	OpenVPN 2.5.8	Повторно открыта	2025-01-25 15:45:00
26	Дверь пожарного выхода не закрывается	Физическая	\N	Открыта	2025-03-15 09:10:00
19	Устаревшая прошивка СКУД	Программная	v2.1.3	В работе	2025-01-10 09:15:00
17	Окно без решётки 1 этаж	Физическая	\N	В работе	2025-01-15 10:00:00
21	Камера без ИК-подсветки	Аппаратная	Hikvision DS-2CD2T47G2-L	В работе	2025-03-01 08:45:00
\.


--
-- TOC entry 5036 (class 0 OID 0)
-- Dependencies: 229
-- Name: Журнал_изменений_id_записи_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public."Журнал_изменений_id_записи_seq"', 39, true);


--
-- TOC entry 5037 (class 0 OID 0)
-- Dependencies: 227
-- Name: Инцидент_id_инцидента_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public."Инцидент_id_инцидента_seq"', 72, true);


--
-- TOC entry 5038 (class 0 OID 0)
-- Dependencies: 219
-- Name: Источник_id_источника_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public."Источник_id_источника_seq"', 10, true);


--
-- TOC entry 5039 (class 0 OID 0)
-- Dependencies: 225
-- Name: Мера_реагирован_id_меры_реагиров_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public."Мера_реагирован_id_меры_реагиров_seq"', 10, true);


--
-- TOC entry 5040 (class 0 OID 0)
-- Dependencies: 223
-- Name: Сотрудник_id_сотрудника_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public."Сотрудник_id_сотрудника_seq"', 10, true);


--
-- TOC entry 5041 (class 0 OID 0)
-- Dependencies: 221
-- Name: Уязвимость_id_уязвимости_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public."Уязвимость_id_уязвимости_seq"', 26, true);


--
-- TOC entry 4852 (class 2606 OID 17307)
-- Name: Журнал_изменений Журнал_изменений_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."Журнал_изменений"
    ADD CONSTRAINT "Журнал_изменений_pkey" PRIMARY KEY ("id_записи");


--
-- TOC entry 4850 (class 2606 OID 17250)
-- Name: Инцидент Инцидент_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."Инцидент"
    ADD CONSTRAINT "Инцидент_pkey" PRIMARY KEY ("id_инцидента");


--
-- TOC entry 4842 (class 2606 OID 17190)
-- Name: Источник Источник_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."Источник"
    ADD CONSTRAINT "Источник_pkey" PRIMARY KEY ("id_источника");


--
-- TOC entry 4848 (class 2606 OID 17230)
-- Name: Мера_реагирования Мера_реагирования_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."Мера_реагирования"
    ADD CONSTRAINT "Мера_реагирования_pkey" PRIMARY KEY ("id_меры_реагирования");


--
-- TOC entry 4846 (class 2606 OID 17218)
-- Name: Сотрудник Сотрудник_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."Сотрудник"
    ADD CONSTRAINT "Сотрудник_pkey" PRIMARY KEY ("id_сотрудника");


--
-- TOC entry 4844 (class 2606 OID 17205)
-- Name: Уязвимость Уязвимость_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."Уязвимость"
    ADD CONSTRAINT "Уязвимость_pkey" PRIMARY KEY ("id_уязвимости");


--
-- TOC entry 4858 (class 2620 OID 17332)
-- Name: Инцидент trg_check_fire_threat; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER trg_check_fire_threat BEFORE INSERT OR UPDATE ON public."Инцидент" FOR EACH ROW EXECUTE FUNCTION public.check_fire_threat();


--
-- TOC entry 4859 (class 2620 OID 17323)
-- Name: Инцидент trg_check_threat_level; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER trg_check_threat_level BEFORE INSERT OR UPDATE ON public."Инцидент" FOR EACH ROW EXECUTE FUNCTION public.check_threat_level_trigger();


--
-- TOC entry 4860 (class 2620 OID 17336)
-- Name: Инцидент trg_check_workload; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER trg_check_workload BEFORE INSERT OR UPDATE ON public."Инцидент" FOR EACH ROW EXECUTE FUNCTION public.check_employee_workload();


--
-- TOC entry 4861 (class 2620 OID 17319)
-- Name: Инцидент trg_incident_insert; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER trg_incident_insert AFTER INSERT ON public."Инцидент" FOR EACH ROW EXECUTE FUNCTION public.log_incident_insert();


--
-- TOC entry 4862 (class 2620 OID 17321)
-- Name: Инцидент trg_incident_update; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER trg_incident_update AFTER UPDATE ON public."Инцидент" FOR EACH ROW EXECUTE FUNCTION public.log_incident_update();


--
-- TOC entry 4863 (class 2620 OID 17325)
-- Name: Инцидент trg_prevent_delete; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER trg_prevent_delete BEFORE DELETE ON public."Инцидент" FOR EACH ROW EXECUTE FUNCTION public.prevent_delete_open_incident();


--
-- TOC entry 4864 (class 2620 OID 17327)
-- Name: Инцидент trg_update_last_modified; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER trg_update_last_modified BEFORE UPDATE ON public."Инцидент" FOR EACH ROW EXECUTE FUNCTION public.update_last_modified();


--
-- TOC entry 4865 (class 2620 OID 17334)
-- Name: Инцидент trg_update_vuln_on_close; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER trg_update_vuln_on_close AFTER UPDATE ON public."Инцидент" FOR EACH ROW EXECUTE FUNCTION public.update_vulnerability_on_close();


--
-- TOC entry 4857 (class 2606 OID 17308)
-- Name: Журнал_изменений fk_Журнал_изменений_Инцидент; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."Журнал_изменений"
    ADD CONSTRAINT "fk_Журнал_изменений_Инцидент" FOREIGN KEY ("id_инцидента") REFERENCES public."Инцидент"("id_инцидента");


--
-- TOC entry 4853 (class 2606 OID 17251)
-- Name: Инцидент fk_Инцидент_Источник; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."Инцидент"
    ADD CONSTRAINT "fk_Инцидент_Источник" FOREIGN KEY ("id_источника") REFERENCES public."Источник"("id_источника");


--
-- TOC entry 4854 (class 2606 OID 17266)
-- Name: Инцидент fk_Инцидент_Мера_реагирования; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."Инцидент"
    ADD CONSTRAINT "fk_Инцидент_Мера_реагирования" FOREIGN KEY ("id_меры_реагирования") REFERENCES public."Мера_реагирования"("id_меры_реагирования");


--
-- TOC entry 4855 (class 2606 OID 17261)
-- Name: Инцидент fk_Инцидент_Сотрудник; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."Инцидент"
    ADD CONSTRAINT "fk_Инцидент_Сотрудник" FOREIGN KEY ("id_сотрудника") REFERENCES public."Сотрудник"("id_сотрудника");


--
-- TOC entry 4856 (class 2606 OID 17256)
-- Name: Инцидент fk_Инцидент_Уязвимость; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."Инцидент"
    ADD CONSTRAINT "fk_Инцидент_Уязвимость" FOREIGN KEY ("id_уязвимости") REFERENCES public."Уязвимость"("id_уязвимости");


-- Completed on 2026-05-05 00:01:37

--
-- PostgreSQL database dump complete
--

\unrestrict qUEGMgg0HRchjY3zccSgefHYBBX0PzduddR5ez9mK3M6L5Gf71t5AgJ2uBTYah5

