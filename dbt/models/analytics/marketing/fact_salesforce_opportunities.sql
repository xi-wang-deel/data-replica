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
),

opportunity_line_items as (
    select
        opportunity_id,
        sum(case when product_code = 'EOR' then quantity end) as num_expected_eor,
        sum(case when product_code = 'IC' then quantity end) as num_expected_ic
    from {{ ref('stg_salesforce_deel__opportunity_line_items') }}
    group by 1
),

opportunity_contact_roles as (
    select distinct opportunity_id from {{ ref('stg_salesforce_deel__opportunity_contact_roles') }}
)

select
    -- IDs
    opportunities.opportunity_id,
    opportunities.opportunity_owner_id,
    opportunities.account_id,
    accounts.organization_id,

    -- Strings
    opportunities.opportunity_name,
    opportunities.opportunity_type,
    opportunities.stage_name,
    opportunities.lost_reason,
    opportunities.lost_sub_reason,
    opportunities.opportunity_lead_source,

    -- Booleans
    opportunities.is_won,
    opportunity_contact_roles.opportunity_id is not null as is_created_from_prospect,

    -- Numeric
    opportunity_line_items.num_expected_ic,
    opportunity_line_items.num_expected_eor,

    -- Timing
    opportunities.opportunity_created_at,
    opportunities.first_demo_date,
    opportunities.sales_qualified_date,
    opportunities.opportunity_close_date,
    case when opportunities.stage_name = 'Closed Won'
        then opportunities.opportunity_close_date end as closed_won_date,

    -- Owner Fields
    {{ dbt_utils.star(from=ref('salesforce_opportunity_owners'), except=['opportunity_id',
                                                                      'opportunity_owner_id',
                                                                      'opportunity_created_at']) }}

from opportunities
    left join opportunity_owners on opportunities.opportunity_id = opportunity_owners.opportunity_id
    left join opportunity_contact_roles on opportunities.opportunity_id = opportunity_contact_roles.opportunity_id
    left join opportunity_line_items on opportunities.opportunity_id = opportunity_line_items.opportunity_id
    left join accounts on opportunities.account_id = accounts.account_id
