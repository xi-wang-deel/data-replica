-- tmp_sales_crediting_resellers_pros.sql
{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'commissions',
    unique_key = 'uid',
    tags = ['daily']
) }}

/*
    Temporary model for Ali Idris. Uses custom logic applicable for Q2 2025 and prior, only for review purposes.
    Models will likely be removed by Q4 2025.
 */

with user_meta as (
    select * from {{ ref('stg_salesforce_deel__users') }}
),

accounts as (
    select * from {{ ref('stg_salesforce_deel__accounts') }}
),

pros as (
    select
        partner_relationship_id,
        account_id,
        opportunity_id,
        partner_account_id,
        partner_account_name,
        partner_relationship_name,
        partner_manager_attribution_value,
        partner_type_order,
        original_partner_account_owner_id,
        credited_partner_account_owner_id,
        type
    from {{ ref('int_salesforce_partner_relationship') }}
),

resellers as (
    select
        null as partner_relationship_id,
        account_id,
        null as opportunity_id, --resellers are applied to all opps and dont need a PRO to get credit
        partner_account_id,
        partner_account as partner_account_name,
        'Reseller' as partner_relationship_name,
        partner_manager_attribution_value,
        1 as partner_type_order,
        msp_partnerships_owner_id as original_partner_account_owner_id,
        msp_partnerships_owner_id as credited_partner_account_owner_id,
        'Reseller' as type
    from {{ ref('partnership_resellers') }}
    where is_msp_reseller = true
),

reseller_pro as (
    select * from resellers

    union all

    select * from pros where pros.account_id not in (select resellers.account_id from resellers) -- resesllers trump all other logic so we need to remove them from the PRO data
),

final as (
    select
    -- IDs
        {{ dbt_utils.generate_surrogate_key(['rp.account_id', 'rp.partner_relationship_id']) }} as uid,
        rp.partner_relationship_id,
        rp.account_id,
        rp.opportunity_id,
        rp.partner_account_id,

        -- Original Partner Account Owner
        rp.original_partner_account_owner_id as original_partner_account_owner_id,
        case
            when original_partner.name = 'SFDC Admin' or original_partner.name is null then 'The house'
            else original_partner.name
        end as original_partner_account_owner_name, -- request from partnerships to add a default value. Those under sfdc admin or maggie are junk partners and should be assigned the default value
        original_partner.email as original_partner_account_owner_email,
        original_partner.manager as original_partner_account_owner_manager_name,

        -- Original Partner Account Owner
        rp.credited_partner_account_owner_id as credited_partner_account_owner_id,
        case
            when credited_partner.name = 'SFDC Admin' or credited_partner.name is null then 'The house'
            else credited_partner.name
        end as credited_partner_account_owner_name, -- request from partnerships to add a default value. Those under sfdc admin or maggie are junk partners and should be assigned the default value
        credited_partner.email as credited_partner_account_owner_email,
        credited_partner.manager as credited_partner_account_owner_manager_name,

        -- Other Strings
        rp.partner_relationship_name,
        rp.partner_account_name,
        rp.type as partner_type,
        o.opportunity_name,
        o.opportunity_type,

        -- Numerics
        rp.partner_manager_attribution_value,
        rp.partner_type_order,

        -- Dates
        iff(rp.type = 'Reseller', a.account_created_at, o.sales_qualified_date)::date as credit_from_date,
        o.sales_qualified_date
    from reseller_pro as rp
        left join accounts as a
            on rp.partner_account_id = a.account_id

        left join user_meta as original_partner
            on rp.original_partner_account_owner_id = original_partner.user_id

        left join user_meta as credited_partner
            on rp.credited_partner_account_owner_id = credited_partner.user_id

        left join {{ ref('int_salesforce_opportunities') }} as o
            on rp.opportunity_id = o.opportunity_id

    where o.stage_name != 'Closed Lost' or o.stage_name is null
)

select * from final
