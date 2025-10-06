--salesforce_opportunities

{{ config(
    schema = "salesforce",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    materialized = "table",
    tags = ["salesforce"]
) }}

with opportunities as (
    select * from {{ ref('int_salesforce_opportunities') }}
),

opportunities_daily as (
    select * from {{ ref('int_salesforce_opportunities_daily') }}
),

final as (
    select
        od_opportunity_created.opportunity_owner_id as opportunity_owner_id_opportunity_creation,
        od_opportunity_created.opportunity_main_contact_id as opportunity_main_contact_id_opportunity_creation,
        od_opportunity_created.opportunity_sdr_owner_id as opportunity_sdr_owner_id_opportunity_creation,
        o.*
    from
        opportunities as o
        left join opportunities_daily as od_opportunity_created
            on
                o.opportunity_id = od_opportunity_created.opportunity_id
                and o.opportunity_created_at::date = od_opportunity_created.partition_date
)

select * from final
