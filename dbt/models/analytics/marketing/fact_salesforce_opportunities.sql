{{ config(
    schema = "marketing",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    materialized = "table",
    tags = ["salesforce"]
) }}

with opportunities as (
    select * from {{ ref('stg_salesforce_deel__opportunities') }}
),

opportunity_owners as (
    select * from {{ ref('salesforce_opportunity_owners') }}
)

select
     opportunities.opportunity_id,
     opportunities.opportunity_owner_id,
     opportunities.opportunity_created_at,
     opportunities.account_id,
     opportunities.opportunity_close_date,
     opportunities.is_won,
     opportunities.stage_name,
     {{ dbt_utils.star(from=ref('salesforce_opportunity_owners'), except=['opportunity_id',
                                                                          'opportunity_owner_id',
                                                                          'opportunity_created_at']) }}

from opportunities
    left join opportunity_owners on opportunities.opportunity_id = opportunity_owners.opportunity_id
