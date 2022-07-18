{{ config(
    materialized = "table",
    schema = "salesforce",
    tags = ["salesforce"]
  )
}}

with owners as (
    select
        account_id,
        iff(new_value = '0056Q000007YfVzQAK', '0056Q000007YgC0QAK', new_value) as owner_id, -- juan saldarriaga fake account created in a wrong way
        iff(old_value = '0056Q000007YfVzQAK', '0056Q000007YgC0QAK', old_value) as old_owner_id,
        created_date as valid_from,
        lead(created_date) over (partition by account_id order by created_date) as valid_to,
        row_number() over (partition by account_id order by created_date) = 1 as is_first_owner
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
        'salesforce first' as source
    from 
        owners o
    where
        is_first_owner = true
        and exists (select 1 as v from {{ ref('active_salesforce_users') }} u where u.user_id = o.old_owner_id and ifnull(u.department, '') not ilike '%success%')

    union all
    select
        o.account_id,
        o.owner_id,
        o.valid_from::date as valid_from,
        ifnull(o.valid_to::date, current_date) as valid_to,
        'salesforce' as source
    from 
        owners o
    where
        exists (select 1 as v from {{ ref('active_salesforce_users') }} u where u.user_id = o.owner_id and ifnull(u.department, '') not ilike '%success%')
    qualify row_number() over (partition by o.valid_from::date, o.account_id order by o.valid_from desc) = 1
),

opportunity as (
    select
        o.account_id,
        iff(o.owner_id = '0056Q000007YfVzQAK', '0056Q000007YgC0QAK', o.owner_id) as owner_id,
        min(o.close_date) as first_close_date,
        row_number() over (partition by o.account_id order by first_close_date) = 1 as is_first_owner,
        lead(first_close_date) over (partition by o.account_id order by first_close_date) as valid_to,
        iff(is_first_owner = true, '2019-01-01'::date, first_close_date) as valid_from,
        'opportunity' as source
    from 
        {{ ref('active_salesforce_opportunities') }} o
    where
        o.account_id is not null
        and o.stage_name = 'Closed Won'
        and exists (select 1 as v from {{ ref('active_salesforce_users') }} u where u.user_id = iff(o.owner_id = '0056Q000007YfVzQAK', '0056Q000007YgC0QAK', o.owner_id) and ifnull(u.department, '') not ilike '%success%')
    group by 
        1, 2
),

-- Override start date to the begining of history for the first account owner if not in opportunity
owners_start as (
    select
        o.account_id,
        o.owner_id,
        o.source || ' not in opportunity' as source,
        row_number() over (partition by o.account_id order by o.valid_from) = 1 as is_first_owner,
        iff(is_first_owner = true, '2019-01-01'::date, o.valid_from) as valid_from,
        lead(valid_from) over (partition by o.account_id order by valid_from) as valid_to
    from 
        owners_sequence o
    where not exists (select 1 as v from opportunity op where op.account_id = o.account_id)

    union all 
    select
        o.account_id,
        o.owner_id,
        o.source || ' in opportunity' as source,
        null as is_first_owner,
        o.valid_from,
        lead(o.valid_from) over (partition by o.account_id order by o.valid_from) as valid_to
    from 
        owners_sequence o
    where exists (select 1 as v from opportunity op where op.account_id = o.account_id)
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
        join {{ active_snapshot('salesforce_accounts_snapshot') }} ac
            on o.account_id = ac.sf_account_id
        join {{ ref('dim_date') }} d
            on d.date >= o.valid_from
            and d.date < ifnull(o.valid_to, dateadd(d, 1, current_date))
)   


select
    ifnull(d.date, op.date) as date,
    ifnull(o.account_id, op.account_id) as account_id,
    ifnull(o.owner_id, op.owner_id) as owner_id,
    ifnull(ac.organization_id, op.organization_id) as organization_id,
    ifnull(o.source, op.source) as source
from 
    owners_start o
    join {{ active_snapshot('salesforce_accounts_snapshot') }} ac
        on o.account_id = ac.sf_account_id
    join {{ ref('dim_date') }} d
        on d.date >= o.valid_from
        and d.date < ifnull(o.valid_to, dateadd(d, 1, current_date))
    full outer join daily_opportunity op
        on o.account_id = op.account_id
        and d.date = op.date

-- Fill up missing accounts
union all 
select
    d.date,
    a.sf_account_id,
    iff(ifnull(u.department, '') not ilike '%success%', a.sf_owner_user_id, '0054P00000AidzZQAR') as sf_owner_user_id, -- Set Shuo as the owner if missing a non-csm owner
    ao.organization_id,
    a.source
from 
    {{ daily_snapshot('salesforce_accounts_snapshot', 'sf_account_id', "'2019-01-01'") }} a
    join {{ active_snapshot('salesforce_accounts_snapshot') }} ao
        on a.sf_account_id = ao.sf_account_id
    join {{ source('salesforce','user') }} u
        on a.sf_owner_user_id = u.id
    join {{ ref('dim_date') }} d
        on d.date >= a.valid_from
        and d.date < a.valid_to
where 
    not exists (select 1 as v from owners_sequence o where o.account_id = a.sf_account_id)
    and not exists (select 1 as v from opportunity o where o.account_id = a.sf_account_id)
order by
    2, 1
