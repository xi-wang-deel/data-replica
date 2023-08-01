-- salesforce_opportunities.sql comment

{{ config(
    schema = "marketing",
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
    o.*,
    od.opportunity_owner_id as opportunity_owner_id_opportunity_creation,
    od.opportunity_main_contact_id as opportunity_main_contact_id_opportunity_creation,
    od.opportunity_sdr_owner_id as opportunity_sdr_owner_id_opportunity_creation

from
    opportunities o
    left join opportunities_daily od
        on o.opportunity_id = od.opportunity_id
        and o.opportunity_created_at::date = od.partition_date
)

select * from final
