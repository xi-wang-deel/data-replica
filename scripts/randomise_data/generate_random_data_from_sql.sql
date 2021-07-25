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

------------------------------------------------------------------------------------------------------------------------------------
-- cards."Users"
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

------------------------------------------------------------------------------------------------------------------------------------
-- public."Addresses"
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

------------------------------------------------------------------------------------------------------------------------------------
-- public."Users"
with
    random_email as (select email, row_number() over () rn from fake.person order by random())

insert into public."Users" (email, password_digest, "createdAt", "updatedAt", salt,
                            "verifiedAt", "loggedOutAt", "resettedAt", firebase, "normalizedEmail", blocked, source,
                            ip,
                            "userAgent", fingerprint, "totpSecret", attempts, affiliate, "reasonBlocked")
select re.email, substr(md5(random()::text), 20) as password_digest, now() as createdAt, now() as updatedAt, substr(md5(random()::text), 20) as salt,
       now() as verifiedAt, null as loggedOutAt, null as resettedAt, null as firebase, lower(re.email) as normalizedEmail, false as blocked, null as source,
       CONCAT(TRUNC(RANDOM() * 250 + 2), '.' , TRUNC(RANDOM() * 250 + 2), '.', TRUNC(RANDOM() * 250 + 2), '.',TRUNC(RANDOM() * 250 + 2))::INET as ip,
       'axios/0.21.1' as userAgent, substr(md5(random()::text), 100) as fingerprint, null as totpSecret, 0 as attempts, null as affiliate, null as reasonBlocked
from random_email re;