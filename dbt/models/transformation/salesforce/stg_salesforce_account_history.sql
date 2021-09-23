{{config({
    "schema": "salesforce",
    "tags": ["salesforce"]
  })
}}

select
    ah.id as action_id,
    ah.account_id as account_id,
    ah.created_by_id as action_by,
    ah.created_date as action_date,
    ah.field as action_type,
    ah.old_value as old_value,
    ah.new_value as new_value
--from RAW.SALESFORCE.ACCOUNT_HISTORY ah
from {{source('salesforce','account_history')}} as ah
where ah.is_deleted is null
order by created_date desc