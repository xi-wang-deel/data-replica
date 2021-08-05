------------------------------------------------------------------------------------------------------------------------------------
-- public."Users"

-- UPDATE: tested on dev: 103,210 rows affected in 23 s 90 ms
update public."Users"
set email = (select email from fake.person order by random()+"Users".id limit 1),
    password_digest = substr(md5(random()::text), 20),
    ip = CONCAT(TRUNC(RANDOM() * 250 + 2), '.' , TRUNC(RANDOM() * 250 + 2), '.', TRUNC(RANDOM() * 250 + 2), '.',TRUNC(RANDOM() * 250 + 2))::INET,
    fingerprint = substr(md5(random()::text), 100)
where 1=1;

/* INSERT (archived)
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

 */