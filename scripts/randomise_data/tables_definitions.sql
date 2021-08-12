create schema fake;
create table fake.address (
    street character varying,
    city character varying,
    state character varying,
    zip character varying,
    country character varying
);

create table fake.company (
    name character varying,
    team character varying
);

create table fake.person (
    firstName character varying,
    lastName character varying,
    title character varying,
    phone character varying,
    email character varying,
    timezone character varying,
    birthDate date,
    ssn character varying,
    username character varying
);
alter table fake.person add id serial primary key;

grant usage on schema fake to public;
grant all privileges on fake.address to public;
grant all privileges on fake.company to public;
grant all privileges on fake.person to public;

alter schema fake owner to deel;