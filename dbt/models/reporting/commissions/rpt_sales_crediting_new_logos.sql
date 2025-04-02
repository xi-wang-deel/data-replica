-- rpt_sales_crediting_new_logos

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'commissions',
    tags = ['hourly']
) }}

with
arr as (select * from {{ ref('stg_deel_public__my_sales_arrs') }}),

bookings as (select * from {{ ref('stg_deel_public__my_sales_bookings') }}),

fact_invoices as (select * from {{ ref('int_child_invoices') }}),

fact_organization_monthly as (select * from {{ ref('fact_organization_monthly') }}),

unified_credits as ( -- unified ARR and Bookings credits
    select
        'arr' as source,
        credit_id as original_record_uid,
        crediting_month,
        null as account_id, -- new tables don't have account id. TODO: Remove when build new infra
        organization_id,
        company_name,
        null as opportunity_id,
        contract_id::string as contract_ids,
        credit_at::date as crediting_date,
        contract_category,
        case
            when contract_category in ('contractor', 'eor', 'shield', 'gp')
                then contract_category
            else crediting_value_rule
        end as product,
        case
            when contract_category = 'gp' then true
            when crediting_value_rule in ('engage', 'us_payroll', 'peo') then true
            else false
        end as is_product_sor,
        crediting_owner_id,
        credited_owner_name as crediting_owner_name,
        credited_owner_email as crediting_owner_email
    from arr
    where
        crediting_value_rule != 'hris' -- HRIS credit recors don't qualify for new logo credits
        and is_credited

    union all

    select
        'bookings' as source,
        credit_id as original_record_id,
        crediting_month,
        null as account_id, -- new tables don't have account id. TODO: Remove when build new infra
        organization_id,
        company_name,
        opportunity_id,
        prepaid_contract_ids as contract_ids,
        crediting_date::date as crediting_date,
        'prepaid_billing' as contract_category,
        lower(product_category_comp) as product,
        coalesce(
            is_product_sor,
            product_category_comp in ('ENGAGE', 'GP', 'PEO', 'US_PAYROLL')
        ) as is_product_sor,
        crediting_owner_id,
        credited_owner_name as crediting_owner_name,
        credited_owner_email as crediting_owner_email
    from bookings
    where
        crediting_owner_type = 'CORE'
        and is_credited
),

org_payment as ( -- Checks historical payments per org. Used to deifne if it's a returning org
    select
        date_trunc('month', paid_at::date) as paid_month,
        organization_id,
        min(paid_at) as first_payment,
        max(paid_at) as last_payment,
        lag(last_payment) over (partition by organization_id order by paid_month) as last_month_latest_payment
    from fact_invoices
    where
        paid_at is not null
        and status in ('paid', 'processing', 'pending')
    group by all
),

monthly_org_payment as ( -- Monthly Org first and prior month's last payments
    select
        om.reporting_month,
        om.organization_id,
        op.first_payment,
        lag(op.last_payment) ignore nulls over (partition by om.organization_id order by om.reporting_month) as last_payment
    from fact_organization_monthly as om
        left join org_payment as op
            on
                om.organization_id = op.organization_id::string
                and om.reporting_month = op.paid_month
    where om.organization_id != 'no_organization_attributed'
),

priority_records as ( -- Gets the highest point record for each org per month (SoR products generate more points)
    select *
    from unified_credits
    qualify
        row_number() over (
            partition by organization_id, crediting_month
            order by is_product_sor desc, source desc
        ) = 1
),

credits as ( -- New Logo credits: First credit record for each new or returning (after 6 months) org
    select
        pr.*,
        op.last_payment,
        datediff('month', op.last_payment, pr.crediting_date) as months_since_last_payment,
        lag(pr.crediting_date) over (partition by pr.organization_id order by pr.crediting_date)::date as last_crediting_date,
        datediff('month', last_crediting_date, pr.crediting_date) as month_since_last_credit
    from priority_records as pr
        left join monthly_org_payment as op
            on
                pr.organization_id = op.organization_id
                and date_trunc('month', pr.crediting_date) = op.reporting_month
    qualify
        months_since_last_payment > 6 -- if org spends >6 months w/o payment it counts as new
        or op.last_payment is null -- Accounts if there has never been a payment (brand new org)
        or last_crediting_date is null -- First credits should always be included
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['organization_id', 'crediting_month']) }} as uid,
        *
    from credits
    where
        month_since_last_credit > 6 -- Sanity validation: New logo credits should not be less than 7 months apart
        or month_since_last_credit is null
        and crediting_date >= '2024-08-01' -- Started in MySales in Sep/24 (Also show Aug for reconciliation)
)

select * from final
