-- int_sales_crediting_resellers_pros.sql
{{ config(
    materialized = 'table',
    schema = 'sales',
    tags = ['daily']
) }}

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
        type
    from {{ ref('int_salesforce_partner_relationship') }}
),

resellers as (
    select
        null as partner_relationship_id,
        r.account_id,
        null as opportunity_id, --resellers are applied to all opps and dont need a PRO to get credit
        r.partner_account_id,
        r.partner_account as partner_account_name,
        'Reseller' as partner_relationship_name,
        r.partner_manager_attribution_value,
        1 as partner_type_order,
        'Reseller' as type
    from {{ ref('partnership_resellers') }} as r
),

reseller_pro as (
    select * from resellers

    union all

    select * from pros where account_id not in (select account_id from resellers) -- resesllers trump all other logic so we need to remove them from the PRO data
),

final as (
    select
    -- IDs
        {{ dbt_utils.generate_surrogate_key(['rp.account_id', 'rp.partner_relationship_id']) }} as uid,
        rp.partner_relationship_id,
        rp.account_id,
        rp.opportunity_id,
        rp.partner_account_id,
        a.account_owner_id as partner_account_owner_id,

        -- Strings
        rp.partner_relationship_name,
        case
            when u.name in ('SFDC Admin', 'Maggie Ryan') or u.name is null then 'The house'
            else u.name
        end as partner_account_owner_name, -- request from partnerships to add a default value. Those under sfdc admin or maggie are junk partners and should be assigned the default value
        u.email as partner_account_owner_email,
        u.manager as partner_account_owner_manager_name,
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

        left join user_meta as u
            on a.account_owner_id = u.user_id

        left join {{ ref('int_salesforce_opportunities') }} as o
            on rp.opportunity_id = o.opportunity_id
        
    where o.stage_name != 'Closed Lost' or o.stage_name is null
)

select * from final
