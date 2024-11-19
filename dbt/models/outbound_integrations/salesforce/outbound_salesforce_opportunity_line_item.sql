-- outbound_salesforce_opportunity_line_item.sql

{{ config(
    materialized = 'incremental',
    transient = false,
    unique_key = 'line_item_id',
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 'outbound_salesforce',
    tags = ['daily'],
) }}

with opportunity_line_items as (
    select *
    from {{ ref('stg_salesforce_deel__opportunity_line_items') }}
    {% if is_incremental() %} --noqa
        where line_item_created_at::date >= (select max(updated_at::date) from {{ this }})
    {% endif %}
),

opportunity_types as (
    select *
    from {{ ref('int_salesforce_opportunity_type_gtm') }}
),

final as (
    select
        oli.line_item_id,
        ot.opportunity_type_gtm as deel_opportunity_type,
        current_timestamp as updated_at
    from opportunity_line_items as oli
        inner join opportunity_types as ot
            on oli.line_item_id = ot.line_item_id
)

select * from final
