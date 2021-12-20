{{ config(
    materialized = "table",
    schema = "salesforce",
    tags = ["salesforce"]
  )
}}

with owners as (
    select
        h.account_id,
        h.new_value as owner_id,
        h.old_value as old_owner_id,
        h.created_date as valid_from,
        lead(h.created_date) over (partition by h.account_id order by h.created_date) as valid_to,
        row_number() over (partition by h.account_id order by h.created_date) as owner_number
    from {{ source('salesforce', 'account_history') }} h
    where
        h.field = 'Owner'
        and h.data_type = 'EntityId'
),

owners_sequence as (
    select
        account_id,
        old_owner_id as owner_id,
        null as old_owner_id,
        '2019-01-01'::date as valid_from,
        valid_from::date as valid_to,
        'salesforce first' as source
    from owners
    where
        owner_number = 1

    union all
    select
        account_id,
        owner_id,
        old_owner_id,
        valid_from::date as valid_from,
        ifnull(valid_to::date, current_date()) as valid_to,
        'salesforce' as source
    from owners
    qualify row_number() over (partition by valid_from::date, account_id order by valid_from desc) = 1
),

active_org_acc as (
    select
        organization_id,
        sf_account_id as account_id
    from {{ active_snapshot('salesforce_accounts_snapshot') }}
)


select
    d.date,
    o.account_id,
    o.owner_id,
    ac.organization_id,
    a.name as account_name,
    u.name as owner_name,
    o.source
from 
    owners_sequence o
    join active_org_acc ac
        on o.account_id = ac.account_id
    join {{ source('salesforce', 'account') }} a
        on o.account_id = a.id
    join {{ source('salesforce','user') }} u
        on o.owner_id = u.id
    join {{ ref('dim_date') }} d
        on d.date >= o.valid_from
        and d.date < o.valid_to

-- Fill up missing
union all 
select
    d.date,
    a.sf_account_id,
    a.sf_owner_user_id,
    ao.organization_id,
    ac.name as account_name,
    u.name as owner_name,
    a.source
from 
    {{ daily_snapshot('salesforce_accounts_snapshot', 'sf_account_id', "'2019-01-01'") }} a
    join active_org_acc ao
        on a.sf_account_id = ao.account_id
    join {{ source('salesforce', 'account') }} ac
        on a.sf_account_id = ac.id
    join {{ source('salesforce','user') }} u
        on a.sf_owner_user_id = u.id
    join {{ ref('dim_date') }} d
        on d.date >= a.valid_from
        and d.date < a.valid_to
where 
    not exists (select 1 as v from owners as o where o.account_id = a.sf_account_id)
order by
    2, 1
