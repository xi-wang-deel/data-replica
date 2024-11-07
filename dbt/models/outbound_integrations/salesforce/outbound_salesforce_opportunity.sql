-- outbound_salesforce_legal_entities.sql

{{ config(
    materialized = 'incremental',
    transient = false,
    unique_key = 'opportunity_id',
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 'outbound_salesforce',
    tags = ['daily'],
) }}

with opportunities as (
    select *
    from {{ ref('stg_salesforce_deel__opportunities') }}
    {% if is_incremental() %} --noqa
        where opportunity_created_at::date >= (select max(updated_at::date) from {{ this }})
    {% endif %}
),

opportunity_types as (
    select *
    from {{ ref('int_salesforce_opportunity_type_gtm') }}
),

final as (
    select
        o.opportunity_id,
        min(ot.opportunity_type_gtm) as deel_opportunity_type,
        current_timestamp as updated_at
    from opportunities as o
        inner join opportunity_types as ot
            on o.opportunity_id = ot.opportunity_id
    group by all
)

select * from final
