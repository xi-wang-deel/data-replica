{{config({
    "schema": "salesforce",
    "tags": ["salesforce"]
  })
}}

select
    c.id as contact_id,
    c.account_id as account_id,
    c.created_date as created_date,
    c.name as contact_name,
    c.email as contact_email,
    c.title as title, -- 10% null
    c.mailing_country as contact_country, -- 13% null
    c.phone as phone_number -- 45% null
--from RAW.SALESFORCE.CONTACT c
from {{ source('salesforce','contact') }} as c
where c.is_deleted = false
order by created_date desc



