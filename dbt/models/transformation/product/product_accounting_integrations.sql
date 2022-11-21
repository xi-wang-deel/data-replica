{{ config(
    materialized = "table",
    schema = "product",
    tags = ["hourly", "product"]
) }}

with accounting_int_distinct_id as (
    select distinct
        accounting_integration_id,
        team_id
    from {{ active_snapshot('accounting_vendors_snapshot') }}
),

integration_billing_timeframe as (
    select
        accounting_integration_id,
        min(created_at) as first_bill,
        max(created_at) + interval '1 month' as latest_bill
    from
        {{ active_snapshot('accounting_bills_snapshot') }}
    where status != 'failed'
    group by 1
)

select
    p.profile_id,
    p.profile_type,
    t.team_id,
    org.organization_id,
    org.name as organization_name,
    b.first_bill,
    b.latest_bill,
    i.accounting_integration_id,
    --deprecated
    --i.service_id,
    i.type,
    i.status,
    i.reference,
    i.access_token,
    i.expired_at,
    i.refresh_token,
    i.refresh_expired_at,
    i.data,
    i.created_at,
    i.updated_at,
    i.deleted_at
from
    {{ active_snapshot('deel_accounting__integrations_snapshot') }} as i
    left join accounting_int_distinct_id as v
          on v.accounting_integration_id = i.accounting_integration_id
    left join {{ active_snapshot('profile_snapshot') }} as p
          on i.reference = p.profile_id::varchar
    left join {{ active_snapshot('teams_snapshot') }} as t
          on t.team_id::varchar = v.team_id
    left join {{ active_snapshot('organizations_snapshot') }} as org
          on org.organization_id = t.organization_id
    left join integration_billing_timeframe as b
          on b.accounting_integration_id = i.accounting_integration_id
where i.deleted_at is null
order by 1
