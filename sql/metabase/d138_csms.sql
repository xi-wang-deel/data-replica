create table metabase_precalculations.d138_csms_tmp as
SELECT DISTINCT ON (domain)

    a."Name" AS account_name,
    a."Team_Owner_Email__c" AS owner_email,
    a."Website" AS website,
    CASE
        WHEN split_part(split_part("Website",'@', 2), '.', 1) = 'gmail' THEN "Website"
        WHEN split_part(split_part("Website",'@', 2), '.', 1) = 'yahoo' THEN "Website"
        WHEN split_part(split_part("Website",'@', 2), '.', 1) = 'letsdeel' THEN "Website"
        WHEN split_part(split_part("Website",'@', 2), '.', 1) = 'aol' THEN "Website"
        WHEN split_part(split_part("Website",'@', 2), '.', 1) = 'googlemail' THEN "Website"
        WHEN split_part(split_part("Website",'@', 2), '.', 1) = 'protonmail' THEN "Website"
        WHEN split_part(split_part("Website",'@', 2), '.', 1) = 'outlook' THEN "Website"
        WHEN split_part(split_part("Website",'@', 2), '.', 1) = 'hotmail' THEN "Website"
        WHEN split_part(split_part("Website",'@', 2), '.', 1) = 'mail' THEN "Website"
        WHEN split_part(split_part("Website",'@', 2), '.', 1) = 'heymail' THEN "Website"
        WHEN split_part(split_part("Website",'@', 2), '.', 1) = 'qq' THEN "Website"
        WHEN split_part("Website",'.',1) = 'http://www' THEN split_part("Website",'.',2)
        WHEN split_part("Website",'.',1) = 'www' THEN split_part("Website",'.',2)
        ELSE split_part("Website",'.',1)
    END as domain,
    deel_salesfroce."User"."Name" AS account_owner_name,
    ur."Name" AS account_owner_type,
    CASE
        WHEN split_part("Website",'.',1) = 'letsdeel' THEN 1
        WHEN split_part("Website",'.',1) = '' THEN 1
        ELSE 0
    END as remove_flag
FROM deel_salesfroce."Account" a
LEFT JOIN deel_salesfroce."User" ON a."OwnerId" = deel_salesfroce."User"."Id"
LEFT JOIN deel_salesfroce."UserRole" ur on ur."Id" = deel_salesfroce."User"."UserRoleId"
WHERE
    ur."Name" ILIKE '%success%'
    AND a."Website" IS NOT NULL;

drop table if exists metabase_precalculations.d138_csms;
create table metabase_precalculations.d138_csms as select * from metabase_precalculations.d138_csms_tmp;
drop table metabase_precalculations.d138_csms_tmp;