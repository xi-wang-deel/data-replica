-- int_organization_spine_daily.sql

{{
  config(
    materialized = 'incremental',
    schema = 'core',
    tags = ['daily', 'core'],
    on_schema_change = 'append_new_columns',
    unique_key = 'unique_key'
  )
}}

with orgs_with_placeholder as ( -- import organization object
    select
        organization_id::text as organization_id,
        account_id,
        created_at::date as created_at
    from {{ ref('base_organization') }}

    union all

    select -- add in placeholder field for records with no org id
        'no_organization_attributed' as organization_id,
        'n/a' as account_id,
        '2018-11-14'::date as created_at
),

distinct_business_unit as ( -- import business unit object
    select distinct business_unit
    from {{ ref('business_unit_revenue_mapping') }}

    union all

    select 'n/a' -- temp union while we are developing
),

first_revenue_month_per_org as ( -- todo: move to dim_org
    select
        coalesce(organization_id::text, 'no_organization_attributed') as organization_id,
        min(revenue_date) as min_revenue_date
    from {{ ref('fact_revenues_base') }}
    group by 1
),

orgs_enhanced as (
    select
        owp.organization_id,
        owp.account_id,
        date_trunc(month, frm.min_revenue_date)::date as min_revenue_month,
        owp.created_at
    from orgs_with_placeholder as owp
        left join first_revenue_month_per_org as frm
            on owp.organization_id = frm.organization_id
),

final as (
    select distinct
        {{ dbt_utils.generate_surrogate_key(['d.date', 'org.organization_id::text', 'dbu.business_unit']) }} as unique_key,
        d.date,
        d.is_week_last_day_or_now,
        d.is_month_last_day_or_now,
        d.is_quarter_last_day_or_now,
        d.is_year_last_day_or_now,
        org.organization_id::text as organization_id,
        org.account_id,
        case  -- todo: move to dim_org
            when date_trunc(month, d.date) between org.min_revenue_month and org.min_revenue_month + interval '2 months' then 'new'
            when date_trunc(month, d.date) > org.min_revenue_month + interval '2 months' then 'existing'
            else 'pre_new'
        end as organization_custom_new_status,
        dbu.business_unit
    from
        {{ ref('dim_date') }} as d
        left join orgs_enhanced as org
            on d.date between org.created_at and current_date()
        left join distinct_business_unit as dbu
    where
        d.date between '2018-11-14' and current_date()
        --         and organization_id in ('3742', '4936', '64939', '24695', 'no_organization_attributed')
)

select *
from final
-- inserting only the dates that do not already exist in the target table
{% if is_incremental() %} --noqa
    where date > (select max(date) from {{ this }})
{% endif %}
