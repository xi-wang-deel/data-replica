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
),

accounts as (
    select * from {{ ref('stg_salesforce_deel__accounts') }}
)

select
     opportunities.opportunity_id,
     opportunities.opportunity_owner_id,
     opportunities.account_id,
     accounts.organization_id,
     opportunities.opportunity_name,
     opportunities.stage_name,
     opportunities.is_won,
     opportunities.opportunity_created_at,
     opportunities.opportunity_close_date,
     {{ dbt_utils.star(from=ref('salesforce_opportunity_owners'), except=['opportunity_id',
                                                                          'opportunity_owner_id',
                                                                          'opportunity_created_at']) }}

from opportunities
    left join opportunity_owners on opportunities.opportunity_id = opportunity_owners.opportunity_id
    left join accounts on opportunities.account_id = accounts.account_id
