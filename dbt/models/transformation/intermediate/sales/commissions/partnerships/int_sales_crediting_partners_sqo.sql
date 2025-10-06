-- int_sales_crediting_partners_sqo.sql
{{ config(
    materialized = 'table',
    schema = 'sales',
    tags = ['daily']
) }}

with reseller_pro_data as (
    select * from {{ ref('int_sales_crediting_resellers_pros') }}
),

pro_sqo as (
    select
        {{ dbt_utils.generate_surrogate_key(['opportunity_id','account_id', 'partner_account_id']) }} as uid,
        account_id,
        opportunity_id,
        opportunity_name,
        partner_account_id,
        partner_account_name,
        original_partner_account_owner_id as partner_account_owner_id,
        original_partner_account_owner_email as partner_account_owner_email,
        original_partner_account_owner_name as partner_account_owner_name,
        original_partner_account_owner_manager_name as partner_account_owner_manager_name,
        partner_manager_attribution_value,
        sales_qualified_date,
        date_trunc(month, sales_qualified_date) as crediting_month
    from reseller_pro_data
    where
        partner_type in ('Partner - Direct', 'Partner - Re-attribution') --SQOs only applicable to PROs of these types
        and sales_qualified_date >= '2024-06-01'
        and opportunity_type = 'New Business'
    qualify (row_number() over (partition by account_id order by sales_qualified_date) = 1) -- there can be multiple PROs on an opportunity so we just want 1 per account 

),

reseller_sqos as (
    select
        {{ dbt_utils.generate_surrogate_key(['o.opportunity_id', 'r.account_id', 'r.partner_account_id']) }} as uid,
        r.account_id,
        o.opportunity_id,
        o.opportunity_name,
        r.partner_account_id,
        r.partner_account_name,
        r.original_partner_account_owner_id as partner_account_owner_id,
        r.original_partner_account_owner_email as partner_account_owner_email,
        r.original_partner_account_owner_name as partner_account_owner_name,
        r.original_partner_account_owner_manager_name as partner_account_owner_manager_name,
        r.partner_manager_attribution_value,
        o.sales_qualified_date,
        date_trunc(month, o.sales_qualified_date) as crediting_month
    from reseller_pro_data as r

        inner join {{ ref('int_salesforce_opportunities') }} as o
            on
                r.account_id = o.account_id
                and o.sales_qualified_date >= '2024-06-01' -- data only needed from this date
    where r.partner_type = 'Reseller'

),

final as (
    select * from pro_sqo

    union all

    select * from reseller_sqos
)

select * from final
