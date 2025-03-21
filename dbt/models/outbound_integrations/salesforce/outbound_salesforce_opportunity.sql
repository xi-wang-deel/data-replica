-- outbound_salesforce_opportunity.sql

{{ config(
    materialized = 'incremental',
    transient = false,
    unique_key = 'opportunity_id',
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 'outbound_salesforce',
    tags = ['salesforce'],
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

opportunity_qualifying_source_category as (
    select *
    from {{ ref('int_salesforce_opportunity_qualifying_source_category') }}
),

final as (
    select
        o.opportunity_id,
        min(ot.opportunity_type_gtm) as deel_opportunity_type,
        oqsc.qualifying_source_category_gtm as deel_qualifying_source_category,
        current_timestamp as updated_at
    from opportunities as o
        inner join opportunity_types as ot
            on o.opportunity_id = ot.opportunity_id
        left join opportunity_qualifying_source_category as oqsc
            on o.opportunity_id = oqsc.opportunity_id
    group by all
)

select * from final
