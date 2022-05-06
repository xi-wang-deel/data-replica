{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "global_payroll",
    tags = ["hourly", "transform"]
) }}

with active_gp_contracts as (
    select 
        d.date,
        c.country as contract_country,
        count(distinct c.contract_id) as count_gp_contracts
    from 
        {{ ref('dim_date') }} d
        join {{ ref('fact_contracts') }} c
            on c.created_at <= d.date
            and c.created_at is not null
            and c.contract_id > 0
            and (
                (c.status in ('in_progress', 'processing_payment', 'waiting_for_client_payment')  -- finished or still 'in_progress'
                    and c.completed_at is null)
                or (c.status in ('completed', 'cancelled', 'user_cancelled')
                    and c.completed_at >= d.date)
                )
        join {{ ref('dim_legal_entity') }} le
            on le.legal_entity_id = c.client_legal_entity_id
    where
        c.contract_type = 'global_payroll'
        and d.date <= current_date()
    group by 1,2
    order by 1
),

active_gp_legal_entities as (
    select
        d.date,
        le.country_code as legal_entity_country,
        count(distinct le.legal_entity_id) as count_gp_le
    from
        {{ ref('dim_date') }} d
        join {{ ref('fact_contracts') }} c
            on c.created_at <= d.date
            and c.created_at is not null
            and c.contract_id > 0
            and (
                (c.status in ('in_progress', 'processing_payment', 'waiting_for_client_payment')  -- finished or still 'in_progress'
                    and c.completed_at is null)
                or (c.status in ('completed', 'cancelled', 'user_cancelled')
                    and c.completed_at >= d.date)
                )
        join {{ ref('dim_legal_entity') }} le
            on le.legal_entity_id = c.client_legal_entity_id
    where
        c.contract_type = 'global_payroll'
        and d.date <= current_date()
    group by 1,2
    order by 1
),

active_gp_orgs as (
    select
        d.date,
        org.legal_entity_country_code as org_country,
        count(distinct org.organization_id) as count_gp_orgs
    from
        {{ ref('dim_date') }} d
        join {{ ref('fact_contracts') }} c
            on c.created_at <= d.date
            and c.created_at is not null
            and c.contract_id > 0
            and (
                (c.status in ('in_progress', 'processing_payment', 'waiting_for_client_payment')  -- finished or still 'in_progress'
                    and c.completed_at is null)
                or (c.status in ('completed', 'cancelled', 'user_cancelled')
                    and c.completed_at >= d.date)
                )
        join {{ ref('dim_legal_entity') }} le
            on le.legal_entity_id = c.client_legal_entity_id
        join {{ ref('dim_organization') }} org
            on org.organization_id = le.organization_id
    where
        c.contract_type = 'global_payroll'
        and d.date <= current_date()
    group by 1,2
    order by 1
)

select
    coalesce(c.date, le.date, org.date) as day,
    case
        when day = last_day(day) and date_trunc('month', day) != date_trunc('month', current_date()) then 1
        when day = current_date() then 1
        else 0
    end as is_month_last_day_or_now,
    coalesce(c.contract_country, le.legal_entity_country, org.org_country) as country,
    c.count_gp_contracts,
    le.count_gp_le,
    org.count_gp_orgs
from active_gp_contracts c
    full outer join active_gp_legal_entities le
        on le.date = c.date
        and le.legal_entity_country = c.contract_country
    full outer join active_gp_orgs org
        on org.date = c.date
        and org.org_country = c.contract_country
order by 1