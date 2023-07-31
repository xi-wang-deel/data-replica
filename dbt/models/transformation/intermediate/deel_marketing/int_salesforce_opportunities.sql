{{ config(
    schema = "marketing",
    materialized = "table",
    tags = ["salesforce"]
) }}

with opportunities as (
    select * from {{ ref('stg_salesforce_deel__opportunities') }}
),

opportunity_owners as (
    select * from {{ ref('int_salesforce_opportunity_owners') }}
),

accounts as (
    select * from {{ ref('stg_salesforce_deel__accounts') }}
),

opportunity_line_items as (
    select
        opportunity_id,
        sum(case when product_code = 'IC' then line_item_quantity end) as ic_quantity,
        sum(case when product_code = 'EOR' then line_item_quantity end) as eor_quantity,
        sum(case when product_code = 'GP' then line_item_quantity end) as gp_quantity,
        sum(case when product_code = 'SHD' then line_item_quantity end) as shd_quantity,
        sum(case when product_code = 'DHR' then line_item_quantity end) as dhr_quantity,
        listagg(distinct product_code, ' | ') within group (order by product_code) as product_code_list
    from {{ ref('stg_salesforce_deel__opportunity_line_items') }}
    group by 1
),

opportunity_contact_roles as (
    select distinct opportunity_id from {{ ref('stg_salesforce_deel__opportunity_contact_roles') }}
),

opportunity_revenue as (
    select * from {{ ref('int_salesforce_opportunity_revenue') }}
)

select
    -- IDs
    opportunities.opportunity_id,
    opportunities.opportunity_owner_id,
    opportunities.opportunity_sdr_owner_id,
    opportunities.opportunity_main_contact_id,
    opportunities.account_id,
    accounts.organization_id,

    -- Strings
    accounts.account_billing_country_name,
    opportunities.opportunity_name,
    opportunities.opportunity_type,
    opportunities.stage_name,
    opportunities.lost_reason,
    opportunities.lost_sub_reason,
    opportunities.loss_detail,
    opportunities.opportunity_lead_source,
    opportunities.forecasting_category,
    opportunity_line_items.product_code_list,

    -- Booleans
    opportunities.is_won,
    opportunity_contact_roles.opportunity_id is not null as is_created_from_prospect,

    -- Numeric
    opportunity_line_items.eor_quantity,
    opportunity_line_items.ic_quantity,
    opportunity_line_items.gp_quantity,
    opportunity_line_items.shd_quantity,
    opportunity_line_items.dhr_quantity,
    opportunity_revenue.opportunity_revenue_usd,

    -- Dates
    opportunities.first_demo_date,
    opportunities.sales_qualified_date,
    opportunities.opportunity_close_date,
    case when opportunities.stage_name = 'Closed Won'
        then opportunities.opportunity_close_date
    end as closed_won_date,

    -- Timestamps
    opportunities.opportunity_created_at,

    -- Owner Fields
    {{ dbt_utils.star(from=ref('int_salesforce_opportunity_owners'), except=['opportunity_id',
                                                                      'opportunity_owner_id',
                                                                      'opportunity_sdr_owner_id',
                                                                      'opportunity_created_at']) }}

from opportunities
    left join opportunity_owners
        on opportunities.opportunity_id = opportunity_owners.opportunity_id
    left join opportunity_contact_roles
        on opportunities.opportunity_id = opportunity_contact_roles.opportunity_id
    left join opportunity_line_items
        on opportunities.opportunity_id = opportunity_line_items.opportunity_id
    left join accounts
        on opportunities.account_id = accounts.account_id
    left join opportunity_revenue
        on opportunities.opportunity_id = opportunity_revenue.opportunity_id
