{{config({
    "schema": "salesforce",
    "tags": ["salesforce"]
  })
}}

select
    c.contact_id,
    c.account_id as account_id,
    c.created_date as created_date,
    c.name as contact_name,
    c.email as contact_email,
    c.title as title, -- 10% null
    c.mailing_country as contact_country, -- 13% null
    c.phone as phone_number -- 45% null
from {{ sf_active_snapshot('sf_contacts_snapshot') }} as c
order by 1



