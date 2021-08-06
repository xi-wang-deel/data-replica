------------------------------------------------------------------------------------------------------------------------------------
-- public."Addresses"

-- UPDATE: tested on dev:  6,092 rows affected in 6 s 972 ms
update public."Addresses"
set country = (select country from fake.address order by random()+"Addresses".id limit 1),
    state = (select state from fake.address order by random()+"Addresses".id limit 1),
    province = '',
    city = (select city from fake.address order by random()+"Addresses".id limit 1),
    street = (select street from fake.address order by random()+"Addresses".id limit 1),
    zip = (select zip from fake.address order by random()+"Addresses".id limit 1),
    phone = (select person.phone from fake.person order by random()+"Addresses".id limit 1)
where 1=1;


/* INSERT (archived)
with
     random_country as (select country, row_number() over () rn from fake.address order by random()),
     random_state as (select state, row_number() over () rn from fake.address order by random()),
     random_city as (select city, row_number() over () rn from fake.address order by random()),
     random_street as (select street, row_number() over () rn from fake.address order by random()),
     random_zip as (select zip, row_number() over () rn from fake.address order by random()),
     random_phone as (select phone, row_number() over () rn from fake.person order by random())

insert into public."Addresses" (country, state, province, city, street, zip, phone, "callingCode")
select rc.country, state, null as province, rci.city, rst.street, rz.zip, rp.phone, '+1' as callingCode
from random_country rc
join random_state rs on rs.rn = rc.rn
join random_city rci on rci.rn = rc.rn
join random_street rst on rs.rn = rc.rn
join random_zip rz on rz.rn = rc.rn
join random_phone rp on rp.rn = rc.rn;
 */