{{config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "product",
    tags = ["product"]
)}}

with
acc_date_series as (
    select
        c.date,
        c.client_profile_id,
        c.contractor_profile_id,
        case when v.vendor_id is not null then 'active' else 'inactive' end as vendor_status,
        ci.organization_name,
        ci.organization_id,
        ci.type,
        ci.created_at,
        ci.team_id,
        ci.accounting_integration_id,
        ci.first_bill,
        ci.latest_bill
    from
        {{ ref('dim_contracts_activity') }} as c
    inner join {{ ref('product_accounting_integrations') }} as ci
        on ci.first_bill <= c.date
            and ci.latest_bill >= c.date
            and c.team_id = ci.team_id
    left join {{ active_snapshot('accounting_vendors_snapshot') }} as v
        on ci.accounting_integration_id = v.accounting_integration_id
               and c.contractor_profile_id::varchar = v.reference
    order by 1,2,3
),

acc_int as (
    select
        date_trunc('month',date) as date,
        organization_id,
        organization_name,
        type as integration_type,
        sum(case when vendor_status = 'active' then 1 else 0 end) as synced,
        sum(case when vendor_status = 'inactive' then 1 else 0 end) as not_synced,
        sum(case when vendor_status = 'active' then 1 else 0 end)::float / count(*) as percent_synced
    from acc_date_series
    where date <= current_date()
    group by 1, 2, 3, 4
)

select
    ai.date,
    ai.organization_id,
    ai.organization_name,
    ai.integration_type,
    ai.synced,
    ai.not_synced,
    ai.percent_synced,
    case
        when foa.total_contracts_active >= 0
        then 1
        else 0
    end as is_company_active
from acc_int as ai
left join {{ ref('fact_organization_activity') }} as foa
    on foa.date = ai.date
    and foa.organization_id = ai.organization_id
order by 1 desc, 2 desc