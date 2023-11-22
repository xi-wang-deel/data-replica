-- dim_gp_countries.sql

{{ config(
    materialized = 'table',
    unique_key = 'alpha_2',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'payroll',
    tags = ['hourly'],
    persist_docs = {'relation': true, 'columns': true}
) }}

with gp_country_activation as (
    select
        country_code,
        lower(status) as gp_country_status,
        created_at as gp_enabled_at
    from {{ ref('int_deel_engine_rules') }}
    where code = 'GP_ACTIVATION' and status = 'Enabled'
),

final as (
    select
        d.alpha_2,
        d.name as country_name,
        iff(rules.gp_country_status is null, 'not_enabled', rules.gp_country_status) as gp_country_status,
        rules.gp_enabled_at
    from
        {{ ref('dim_country') }} as d
        left join gp_country_activation as rules
            on rules.country_code = d.alpha_2
)

select *
from final
