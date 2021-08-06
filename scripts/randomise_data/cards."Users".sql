------------------------------------------------------------------------------------------------------------------------------------
-- cards."Users"

-- UPDATE: tested on DEV: 6,341 rows affected in 7 s 438 ms
update cards."Users"
set "firstName" = (select firstname from fake.person order by random()+"Users".id limit 1),
    "lastName" = (select lastname from fake.person order by random()+"Users".id limit 1),
    "dateOfBirth" = (select birthdate from fake.person order by random()+"Users".id limit 1),
    email = (select email from fake.person order by random()+"Users".id limit 1),
    mobile = (select phone from fake.person order by random()+"Users".id limit 1),
    "countryCode" = (select country from fake.address order by random()+"Users".id limit 1)
where 1=1;

/* INSERT (archived)
with
    random_firstName as (select firstname, row_number() over () rn from fake.person order by random()),
    random_lasttName as (select lastname, row_number() over () rn from fake.person order by random()),
    random_dateOfBirth as (select birthdate, row_number() over () rn from fake.person order by random()),
    random_email as (select email, row_number() over () rn from fake.person order by random()),
    random_mobile as (select phone, row_number() over () rn from fake.person order by random()),
    random_countryCode as (select country, row_number() over () rn from fake.address order by random()),
    random_billingAddressId as (select row_number() over () rn from fake.address order by random())

insert into cards."Users" ("firstName", "lastName", reference, active, integrations,
                           "dateOfBirth", nationality, email, mobile, "countryCode",
                           "createdAt", "updatedAt", "deletedAt",
                           "billingAddressId", "deliveryAddressId", "ServiceId", verified)
select rf.firstname as firstName, rl.lastname as lastName, null as reference, true as active, null as integrations,
       rb.birthdate as dateOfBirth, null as nationality, re.email, rm.phone as mobile, rc.country as countryCode,
       now() as createdAt, now() as updatedAt, null as deletedAt,
       rba.rn as billingAddressId, rba.rn as deliveryAddressId, null as ServiceId, true as verified
from random_firstName rf
join random_lasttName rl on rl.rn = rf.rn
join random_dateOfBirth rb on rb.rn = rf.rn
join random_email re on re.rn = rf.rn
join random_mobile rm on rm.rn = rf.rn
join random_countryCode rc on rc.rn = rf.rn
join random_billingAddressId rba on rba.rn = rf.rn;

 */