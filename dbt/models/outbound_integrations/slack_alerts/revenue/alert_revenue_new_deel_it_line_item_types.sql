-- alert_revenue_new_deel_it_line_item_types.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 'slack_alerts',
    tags = ['slack_alerts']
) }}

with revenue_types as (
    select distinct type
    from {{ ref('int_rev_deel_it') }}
),

line_items as (
    select distinct type
    from {{ ref('stg_deel_public__invoice_line_item') }}
    where type ilike 'DEEL_IT%'
),

final as (
    select li.type
    from line_items as li
        left join revenue_types as rt
            on li.type = rt.type
    where rt.type is null
),

previous_alerts as (
    select f.value['TYPE']::string as type
    from {{ ref('stg_deel_airflow__slack_alert_results') }} as r,
        lateral flatten(input => r.query_results) as f
    where r.dag_name = 'z_alert_alert_revenue_new_deel_it_line_item_types'
)


select f.*
from final as f
    left join previous_alerts as pa
        on f.type = pa.type
where pa.type is null
