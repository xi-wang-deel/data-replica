{{ config(
    materialized = "table",
    schema = "salesforce",
    tags = ["salesforce"]
  )
}}

with owners as (
    select
        account_id,
        new_value as owner_id,
        old_value as old_owner_id,
        created_date as valid_from,
        lead(created_date) over (partition by account_id order by created_date) as valid_to,
        row_number() over (partition by account_id order by created_date) as owner_number
    from {{ source('salesforce', 'account_history') }}
    where
        field = 'Owner'
        and data_type = 'EntityId'
),

owners_sequence as (
    select
        o.account_id,
        o.old_owner_id as owner_id,
        '2019-01-01'::date as valid_from,
        o.valid_from::date as valid_to,
        'salesforce first' as source,
        iff(u.department ilike '%success%', true, false) as is_csm
    from 
        owners o
        join {{ ref('stg_salesforce_users') }} u
            on u.user_id = o.old_owner_id
    where
        owner_number = 1

    union all
    select
        o.account_id,
        o.owner_id,
        o.valid_from::date as valid_from,
        ifnull(o.valid_to::date, current_date()) as valid_to,
        'salesforce' as source,
        iff(u.department ilike '%success%', true, false) as is_csm
    from 
        owners o
        join {{ ref('stg_salesforce_users') }} u
            on u.user_id = o.owner_id
    qualify row_number() over (partition by o.valid_from::date, o.account_id order by o.valid_from desc) = 1
),

opportunity as (
    select
        o.account_id,
        o.owner_id,
        min(o.close_date) as first_close_date,
        row_number() over (partition by o.account_id order by first_close_date) = 1 as is_first_owner,
        lead(first_close_date) over (partition by o.account_id order by first_close_date) as valid_to,
        iff(is_first_owner = true, '2019-01-01'::date, first_close_date) as valid_from,
        'opportunity' as source
    from 
        {{ ref('stg_salesforce_opportunities') }} o
    where
        o.account_id is not null
        and o.stage_name = 'Closed Won'
        and exists (select 1 as v from {{ ref('stg_salesforce_users') }} u where u.user_id = o.owner_id and u.department not ilike '%success%')
    group by 
        1, 2
),

active_org_acc as (
    select
        organization_id,
        sf_account_id as account_id
    from {{ active_snapshot('salesforce_accounts_snapshot') }}
),

daily_opportunity as (
    select 
        d.date,
        o.account_id,
        o.owner_id,
        ac.organization_id,
        o.source
    from 
        opportunity o
        join active_org_acc ac
            on o.account_id = ac.account_id
        join {{ ref('dim_date') }} d
            on d.date >= o.valid_from
            and d.date < ifnull(o.valid_to, current_date)
)   


select
    ifnull(d.date, op.date) as date,
    iff(o.account_id is not null and o.is_csm = false, o.account_id, op.account_id) as account_id,
    iff(o.account_id is not null and o.is_csm = false, o.owner_id, op.owner_id) as owner_id,
    iff(o.account_id is not null and o.is_csm = false, ac.organization_id, op.organization_id) as organization_id,
    iff(o.account_id is not null and o.is_csm = false, o.source, op.source) as source
from 
    owners_sequence o
    join active_org_acc ac
        on o.account_id = ac.account_id
    join {{ ref('dim_date') }} d
        on d.date >= o.valid_from
        and d.date < ifnull(o.valid_to, current_date)
    full outer join daily_opportunity op
        on o.account_id = op.account_id
        and d.date = op.date

-- Fill up missing
union all 
select
    d.date,
    a.sf_account_id,
    a.sf_owner_user_id,
    ao.organization_id,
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
    not exists (select 1 as v from opportunity o where o.account_id = a.sf_account_id)
    and not exists (select 1 as v from owners_sequence o where o.account_id = a.sf_account_id and o.is_csm = false)
order by
    2, 1
