-- dim_gp_countries

{{ config(
    materialized = 'table',
    unique_key = 'alpha_2',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'payroll',
    tags = ['hourly']
) }}

with gp_country_activation as (
    select
        country_code,
        lower(status) as gp_country_status,
        created_at as gp_enabled_at
    from {{ ref('int_deel_engine_rules') }}
    where code = 'GP_ACTIVATION' and status = 'Active'
),

payspace_country_activation as (
    select
        payroll_legal_entity_country_code as country_code,
        min(cycle_start_date) as first_payspace_cycle_start_date,
        max(cycle_start_date) as last_payspace_cycle_start_date,
        count(distinct payroll_event_id) as count_payspace_payroll_cycles
    from {{ ref('fact_payroll_cycles') }}
    where vendor = 'PAYSPACE'
    group by all
),

payspace_presence_coutries as (
    select distinct country
    from {{ ref('fact_payspace_entity_metrics') }}
    where is_managed_payspace = true
),

final as (
    select
        d.alpha_2,
        d.name as country_name,
        iff(rules.gp_country_status is null, 'not_enabled', rules.gp_country_status) as gp_country_status,
        rules.gp_enabled_at,
        payspace.country_code is not null as is_payspace_actived,
        payspace.first_payspace_cycle_start_date,
        payspace.last_payspace_cycle_start_date,
        payspace.count_payspace_payroll_cycles,
        pp.country is not null as has_payspace_presence
    from
        {{ ref('dim_country') }} as d
        left join gp_country_activation as rules
            on d.alpha_2 = rules.country_code
        left join payspace_country_activation as payspace
            on d.alpha_2 = payspace.country_code
        left join payspace_presence_coutries pp
            on pp.country = d.name
)

select *
from final
