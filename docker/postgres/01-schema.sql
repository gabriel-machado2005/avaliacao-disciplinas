--
-- PostgreSQL database dump
--

\restrict FasBJRt4n9ScdXBNyQswkjvrb0c5TdNDWKsoqYaXUa7hiQN9bBY8OOkYU1I719o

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
-- Name: uuid-ossp; Type: EXTENSION; Schema: -; Owner: -
--

CREATE EXTENSION IF NOT EXISTS "uuid-ossp" WITH SCHEMA public;


--
-- Name: EXTENSION "uuid-ossp"; Type: COMMENT; Schema: -; Owner: -
--

COMMENT ON EXTENSION "uuid-ossp" IS 'generate universally unique identifiers (UUIDs)';


--
-- Name: improvement_plan_status; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.improvement_plan_status AS ENUM (
    'PENDING',
    'IN_PROGRESS',
    'COMPLETED'
);


--
-- Name: questions_type_enum; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.questions_type_enum AS ENUM (
    'SCALE',
    'SINGLE_CHOICE',
    'TEXT'
);


--
-- Name: users_role_enum; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.users_role_enum AS ENUM (
    'STUDENT',
    'PROFESSOR',
    'COORDINATOR',
    'ADMIN'
);


SET default_table_access_method = heap;

--
-- Name: academic_terms; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.academic_terms (
    id uuid DEFAULT public.uuid_generate_v4() NOT NULL,
    code character varying(20) NOT NULL,
    start_date date NOT NULL,
    end_date date NOT NULL,
    active boolean DEFAULT true NOT NULL
);


--
-- Name: administrative_audit_events; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.administrative_audit_events (
    id uuid DEFAULT public.uuid_generate_v4() NOT NULL,
    actor_id uuid NOT NULL,
    action character varying(32) NOT NULL,
    resource_type character varying(32) NOT NULL,
    resource_id uuid NOT NULL,
    occurred_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: answers; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.answers (
    id uuid DEFAULT public.uuid_generate_v4() NOT NULL,
    scale_value integer,
    choice_value text,
    text_value text,
    submission_id uuid NOT NULL,
    question_id uuid NOT NULL
);


--
-- Name: classes; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.classes (
    id uuid DEFAULT public.uuid_generate_v4() NOT NULL,
    code character varying(30) NOT NULL,
    discipline_id uuid NOT NULL,
    professor_id uuid NOT NULL,
    academic_term_id uuid NOT NULL
);


--
-- Name: courses; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.courses (
    id uuid DEFAULT public.uuid_generate_v4() NOT NULL,
    code character varying(30) NOT NULL,
    name character varying(150) NOT NULL,
    active boolean DEFAULT true NOT NULL
);


--
-- Name: dimensions; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.dimensions (
    id uuid DEFAULT public.uuid_generate_v4() NOT NULL,
    name character varying(150) NOT NULL,
    description text,
    "order" integer DEFAULT 0 NOT NULL,
    questionnaire_id uuid NOT NULL
);


--
-- Name: disciplines; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.disciplines (
    id uuid DEFAULT public.uuid_generate_v4() NOT NULL,
    code character varying(30) NOT NULL,
    name character varying(150) NOT NULL,
    active boolean DEFAULT true NOT NULL,
    course_id uuid NOT NULL
);


--
-- Name: evaluation_eligibilities; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.evaluation_eligibilities (
    id uuid DEFAULT public.uuid_generate_v4() NOT NULL,
    created_at timestamp without time zone DEFAULT now() NOT NULL,
    evaluation_id uuid NOT NULL,
    student_id uuid NOT NULL,
    completed boolean DEFAULT false NOT NULL
);


--
-- Name: evaluation_periods; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.evaluation_periods (
    id uuid DEFAULT public.uuid_generate_v4() NOT NULL,
    name character varying(150) NOT NULL,
    start_date timestamp without time zone NOT NULL,
    end_date timestamp without time zone NOT NULL,
    active boolean DEFAULT true NOT NULL
);


--
-- Name: evaluations; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.evaluations (
    id uuid DEFAULT public.uuid_generate_v4() NOT NULL,
    created_at timestamp without time zone DEFAULT now() NOT NULL,
    evaluation_period_id uuid NOT NULL,
    class_group_id uuid NOT NULL,
    questionnaire_id uuid NOT NULL,
    min_responses_for_results integer
);


--
-- Name: improvement_plan_status_history; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.improvement_plan_status_history (
    id integer NOT NULL,
    plan_id uuid NOT NULL,
    previous_status public.improvement_plan_status,
    status public.improvement_plan_status NOT NULL,
    author_id uuid NOT NULL,
    changed_at timestamp with time zone NOT NULL
);


--
-- Name: improvement_plan_status_history_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.improvement_plan_status_history_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: improvement_plan_status_history_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.improvement_plan_status_history_id_seq OWNED BY public.improvement_plan_status_history.id;


--
-- Name: improvement_plans; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.improvement_plans (
    id uuid DEFAULT public.uuid_generate_v4() NOT NULL,
    discipline_id uuid NOT NULL,
    problem text NOT NULL,
    action text NOT NULL,
    assignee_id uuid NOT NULL,
    due_date date NOT NULL,
    status public.improvement_plan_status DEFAULT 'PENDING'::public.improvement_plan_status NOT NULL,
    origin_period_id uuid,
    origin_evaluation_id uuid,
    created_at timestamp without time zone DEFAULT now() NOT NULL,
    updated_at timestamp without time zone DEFAULT now() NOT NULL,
    follow_up_period_id uuid,
    CONSTRAINT "CK_improvement_plans_single_origin" CHECK (((origin_period_id IS NULL) OR (origin_evaluation_id IS NULL)))
);


--
-- Name: questionnaires; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.questionnaires (
    id uuid DEFAULT public.uuid_generate_v4() NOT NULL,
    name character varying(150) NOT NULL,
    description text,
    active boolean DEFAULT true NOT NULL,
    created_at timestamp without time zone DEFAULT now() NOT NULL
);


--
-- Name: questions; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.questions (
    id uuid DEFAULT public.uuid_generate_v4() NOT NULL,
    text text NOT NULL,
    type public.questions_type_enum NOT NULL,
    required boolean DEFAULT false NOT NULL,
    "order" integer DEFAULT 0 NOT NULL,
    scale_min integer,
    scale_max integer,
    options jsonb,
    dimension_id uuid NOT NULL
);


--
-- Name: submissions; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.submissions (
    id uuid DEFAULT public.uuid_generate_v4() NOT NULL,
    submitted_at timestamp without time zone DEFAULT now() NOT NULL,
    evaluation_id uuid NOT NULL
);


--
-- Name: users; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.users (
    id uuid DEFAULT public.uuid_generate_v4() NOT NULL,
    name character varying(150) NOT NULL,
    email character varying(150) NOT NULL,
    password_hash character varying NOT NULL,
    role public.users_role_enum DEFAULT 'STUDENT'::public.users_role_enum NOT NULL,
    active boolean DEFAULT true NOT NULL,
    created_at timestamp without time zone DEFAULT now() NOT NULL,
    updated_at timestamp without time zone DEFAULT now() NOT NULL
);


--
-- Name: improvement_plan_status_history id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.improvement_plan_status_history ALTER COLUMN id SET DEFAULT nextval('public.improvement_plan_status_history_id_seq'::regclass);


--
-- Name: questions PK_08a6d4b0f49ff300bf3a0ca60ac; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.questions
    ADD CONSTRAINT "PK_08a6d4b0f49ff300bf3a0ca60ac" PRIMARY KEY (id);


--
-- Name: submissions PK_10b3be95b8b2fb1e482e07d706b; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.submissions
    ADD CONSTRAINT "PK_10b3be95b8b2fb1e482e07d706b" PRIMARY KEY (id);


--
-- Name: academic_terms PK_1440ed092c70addfe5d5257e364; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.academic_terms
    ADD CONSTRAINT "PK_1440ed092c70addfe5d5257e364" PRIMARY KEY (id);


--
-- Name: evaluation_periods PK_156405dfe6164db09da6c2a9098; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.evaluation_periods
    ADD CONSTRAINT "PK_156405dfe6164db09da6c2a9098" PRIMARY KEY (id);


--
-- Name: courses PK_3f70a487cc718ad8eda4e6d58c9; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.courses
    ADD CONSTRAINT "PK_3f70a487cc718ad8eda4e6d58c9" PRIMARY KEY (id);


--
-- Name: administrative_audit_events PK_7181e9db1702a99bbc2da9ba449; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.administrative_audit_events
    ADD CONSTRAINT "PK_7181e9db1702a99bbc2da9ba449" PRIMARY KEY (id);


--
-- Name: dimensions PK_79693265d800ad0830d1ddddb41; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.dimensions
    ADD CONSTRAINT "PK_79693265d800ad0830d1ddddb41" PRIMARY KEY (id);


--
-- Name: disciplines PK_9b25ea6da0741577a73c9e90aad; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.disciplines
    ADD CONSTRAINT "PK_9b25ea6da0741577a73c9e90aad" PRIMARY KEY (id);


--
-- Name: answers PK_9c32cec6c71e06da0254f2226c6; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.answers
    ADD CONSTRAINT "PK_9c32cec6c71e06da0254f2226c6" PRIMARY KEY (id);


--
-- Name: questionnaires PK_a01d7cdea895ed9796b29233610; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.questionnaires
    ADD CONSTRAINT "PK_a01d7cdea895ed9796b29233610" PRIMARY KEY (id);


--
-- Name: users PK_a3ffb1c0c8416b9fc6f907b7433; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT "PK_a3ffb1c0c8416b9fc6f907b7433" PRIMARY KEY (id);


--
-- Name: evaluation_eligibilities PK_e1eb18aad4ba2ba05d0ce48902a; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.evaluation_eligibilities
    ADD CONSTRAINT "PK_e1eb18aad4ba2ba05d0ce48902a" PRIMARY KEY (id);


--
-- Name: classes PK_e207aa15404e9b2ce35910f9f7f; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.classes
    ADD CONSTRAINT "PK_e207aa15404e9b2ce35910f9f7f" PRIMARY KEY (id);


--
-- Name: improvement_plan_status_history PK_f0df76ab2aacb440957f57e9bfd; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.improvement_plan_status_history
    ADD CONSTRAINT "PK_f0df76ab2aacb440957f57e9bfd" PRIMARY KEY (id);


--
-- Name: evaluations PK_f683b433eba0e6dae7e19b29e29; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.evaluations
    ADD CONSTRAINT "PK_f683b433eba0e6dae7e19b29e29" PRIMARY KEY (id);


--
-- Name: improvement_plans PK_fc41be88c340515ad353d7ac4ad; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.improvement_plans
    ADD CONSTRAINT "PK_fc41be88c340515ad353d7ac4ad" PRIMARY KEY (id);


--
-- Name: evaluations UQ_127c841163a473f585dbac080dc; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.evaluations
    ADD CONSTRAINT "UQ_127c841163a473f585dbac080dc" UNIQUE (evaluation_period_id, class_group_id);


--
-- Name: courses UQ_86b3589486bac01d2903e22471c; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.courses
    ADD CONSTRAINT "UQ_86b3589486bac01d2903e22471c" UNIQUE (code);


--
-- Name: users UQ_97672ac88f789774dd47f7c8be3; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT "UQ_97672ac88f789774dd47f7c8be3" UNIQUE (email);


--
-- Name: disciplines UQ_a985c1bbe7fc381e1174b6f8843; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.disciplines
    ADD CONSTRAINT "UQ_a985c1bbe7fc381e1174b6f8843" UNIQUE (code);


--
-- Name: academic_terms UQ_cbe5cdaae879d4f558fb2e799f0; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.academic_terms
    ADD CONSTRAINT "UQ_cbe5cdaae879d4f558fb2e799f0" UNIQUE (code);


--
-- Name: answers UQ_d6f04cc727893cb5d1778dd8197; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.answers
    ADD CONSTRAINT "UQ_d6f04cc727893cb5d1778dd8197" UNIQUE (submission_id, question_id);


--
-- Name: evaluation_eligibilities UQ_e799a6b03263ece9774d7fd6cea; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.evaluation_eligibilities
    ADD CONSTRAINT "UQ_e799a6b03263ece9774d7fd6cea" UNIQUE (evaluation_id, student_id);


--
-- Name: IDX_24b8e09f13e769c5edb4581813; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX "IDX_24b8e09f13e769c5edb4581813" ON public.administrative_audit_events USING btree (resource_type, resource_id, occurred_at);


--
-- Name: IDX_35144234a4ae630dfebdec4263; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX "IDX_35144234a4ae630dfebdec4263" ON public.improvement_plans USING btree (discipline_id);


--
-- Name: IDX_3df2ca51c33ebbc2dcdc7ace79; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX "IDX_3df2ca51c33ebbc2dcdc7ace79" ON public.improvement_plan_status_history USING btree (plan_id, id);


--
-- Name: IDX_a7a5b17a5318eafe38619ca4b1; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX "IDX_a7a5b17a5318eafe38619ca4b1" ON public.improvement_plans USING btree (origin_evaluation_id);


--
-- Name: IDX_bd998707757e87eff521a32ff8; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX "IDX_bd998707757e87eff521a32ff8" ON public.improvement_plans USING btree (origin_period_id);


--
-- Name: IDX_e7b3a5f0366a2d891d1bcf056f; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX "IDX_e7b3a5f0366a2d891d1bcf056f" ON public.improvement_plans USING btree (assignee_id);


--
-- Name: IDX_fedd0bd1ff1410579befddd9df; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX "IDX_fedd0bd1ff1410579befddd9df" ON public.improvement_plans USING btree (follow_up_period_id);


--
-- Name: answers FK_0d1b656c68dd42b88b5e264e95b; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.answers
    ADD CONSTRAINT "FK_0d1b656c68dd42b88b5e264e95b" FOREIGN KEY (submission_id) REFERENCES public.submissions(id) ON DELETE CASCADE;


--
-- Name: evaluations FK_226ce33d489989ff9aeaf2d6522; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.evaluations
    ADD CONSTRAINT "FK_226ce33d489989ff9aeaf2d6522" FOREIGN KEY (class_group_id) REFERENCES public.classes(id);


--
-- Name: improvement_plans FK_35144234a4ae630dfebdec42635; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.improvement_plans
    ADD CONSTRAINT "FK_35144234a4ae630dfebdec42635" FOREIGN KEY (discipline_id) REFERENCES public.disciplines(id);


--
-- Name: classes FK_37c1a2789fe77eaf069622e86b9; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.classes
    ADD CONSTRAINT "FK_37c1a2789fe77eaf069622e86b9" FOREIGN KEY (academic_term_id) REFERENCES public.academic_terms(id);


--
-- Name: dimensions FK_37cfd6fc5309eb48ba768605559; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.dimensions
    ADD CONSTRAINT "FK_37cfd6fc5309eb48ba768605559" FOREIGN KEY (questionnaire_id) REFERENCES public.questionnaires(id) ON DELETE CASCADE;


--
-- Name: classes FK_44cc43fbbedf9e334b59185d94e; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.classes
    ADD CONSTRAINT "FK_44cc43fbbedf9e334b59185d94e" FOREIGN KEY (discipline_id) REFERENCES public.disciplines(id);


--
-- Name: questions FK_4afde5a1e0347a83e875fd1175c; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.questions
    ADD CONSTRAINT "FK_4afde5a1e0347a83e875fd1175c" FOREIGN KEY (dimension_id) REFERENCES public.dimensions(id) ON DELETE CASCADE;


--
-- Name: disciplines FK_55017c53c96d6a089d0e10aa4f8; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.disciplines
    ADD CONSTRAINT "FK_55017c53c96d6a089d0e10aa4f8" FOREIGN KEY (course_id) REFERENCES public.courses(id);


--
-- Name: evaluation_eligibilities FK_65faae67bd0d15180871be39b9e; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.evaluation_eligibilities
    ADD CONSTRAINT "FK_65faae67bd0d15180871be39b9e" FOREIGN KEY (student_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- Name: answers FK_677120094cf6d3f12df0b9dc5d3; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.answers
    ADD CONSTRAINT "FK_677120094cf6d3f12df0b9dc5d3" FOREIGN KEY (question_id) REFERENCES public.questions(id);


--
-- Name: evaluations FK_74827905d307a61aa4a271974ba; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.evaluations
    ADD CONSTRAINT "FK_74827905d307a61aa4a271974ba" FOREIGN KEY (evaluation_period_id) REFERENCES public.evaluation_periods(id);


--
-- Name: submissions FK_7706c6854a5d6a7cc5990b05c2d; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.submissions
    ADD CONSTRAINT "FK_7706c6854a5d6a7cc5990b05c2d" FOREIGN KEY (evaluation_id) REFERENCES public.evaluations(id) ON DELETE CASCADE;


--
-- Name: evaluation_eligibilities FK_7d2607472d1883a5ae7851896fe; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.evaluation_eligibilities
    ADD CONSTRAINT "FK_7d2607472d1883a5ae7851896fe" FOREIGN KEY (evaluation_id) REFERENCES public.evaluations(id) ON DELETE CASCADE;


--
-- Name: improvement_plan_status_history FK_96731d49e8348965735499127ce; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.improvement_plan_status_history
    ADD CONSTRAINT "FK_96731d49e8348965735499127ce" FOREIGN KEY (author_id) REFERENCES public.users(id);


--
-- Name: classes FK_9eeded6a0236a80d2c4acd33428; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.classes
    ADD CONSTRAINT "FK_9eeded6a0236a80d2c4acd33428" FOREIGN KEY (professor_id) REFERENCES public.users(id);


--
-- Name: improvement_plans FK_a7a5b17a5318eafe38619ca4b1b; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.improvement_plans
    ADD CONSTRAINT "FK_a7a5b17a5318eafe38619ca4b1b" FOREIGN KEY (origin_evaluation_id) REFERENCES public.evaluations(id);


--
-- Name: improvement_plans FK_bd998707757e87eff521a32ff8d; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.improvement_plans
    ADD CONSTRAINT "FK_bd998707757e87eff521a32ff8d" FOREIGN KEY (origin_period_id) REFERENCES public.evaluation_periods(id);


--
-- Name: improvement_plan_status_history FK_c2b4d9988d679de38d6b264ca2e; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.improvement_plan_status_history
    ADD CONSTRAINT "FK_c2b4d9988d679de38d6b264ca2e" FOREIGN KEY (plan_id) REFERENCES public.improvement_plans(id);


--
-- Name: evaluations FK_c5f64a42c82d8e7eaea24a7c31d; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.evaluations
    ADD CONSTRAINT "FK_c5f64a42c82d8e7eaea24a7c31d" FOREIGN KEY (questionnaire_id) REFERENCES public.questionnaires(id);


--
-- Name: improvement_plans FK_e7b3a5f0366a2d891d1bcf056fc; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.improvement_plans
    ADD CONSTRAINT "FK_e7b3a5f0366a2d891d1bcf056fc" FOREIGN KEY (assignee_id) REFERENCES public.users(id);


--
-- Name: improvement_plans FK_fedd0bd1ff1410579befddd9df4; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.improvement_plans
    ADD CONSTRAINT "FK_fedd0bd1ff1410579befddd9df4" FOREIGN KEY (follow_up_period_id) REFERENCES public.evaluation_periods(id);


--
-- PostgreSQL database dump complete
--

\unrestrict FasBJRt4n9ScdXBNyQswkjvrb0c5TdNDWKsoqYaXUa7hiQN9bBY8OOkYU1I719o
