------------------------------------------------------------------------------------------------------------------------------------
-- cards."Addresses"
with
     random_street as (select street, row_number() over () rn from fake.address order by random()),
     random_country as (select country, row_number() over () rn from fake.address order by random()),
     random_city as (select city, row_number() over () rn from fake.address order by random()),
     random_state as (select state, row_number() over () rn from fake.address order by random()),
     random_zip as (select zip, row_number() over () rn from fake.address order by random())

insert into cards."Addresses" (address1, address2, country, city, state, "zipCode", "createdAt", "updatedAt", "deletedAt")
select rs.street as address1, '' as address2, rc.country, rci.city, rst.state, rz.zip as zipCode, now() as createdAt, now() as updatedAt, null as deletedAt
from random_street rs
join random_country rc on rc.rn = rs.rn
join random_city rci on rci.rn = rs.rn
join random_state rst on rst.rn = rs.rn
join random_zip rz on rz.rn = rs.rn;