{{
  config(
    materialized = 'table',
    database = env_var ('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'business_control',
    tags = ['hourly', 'business_control'],
) }}

with fee as ( -- noqa: PRS
    select
        fi.parent_invoice_id,
        fi.created_at,
        fi.issued_at,
        contracts.contract_id,
        fi.invoice_id,
        fi.organization_id,
        fi.description,
        split_part(fi.description, 'for contract ', 2) as contract_oid,
        fi.amount_usd
    from
        {{ ref('fact_invoices') }} as fi
        left join
        {{ ref('fact_contracts') }} as contracts
            on split_part(fi.description, 'for contract ', 2) = contracts.contract_oid
    where
        fi.contract_id = -208 --filtering by this contract to get all contractor fees invoices
        and fi.is_paid
),

base as (
    select distinct
        date_trunc('month', dd.date)::date as month,
        contract_fee.team_id,
        contracts.contract_id,
        do.name as company_name,
        contracts.contract_type,
        do.organization_id,
        fee.contract_oid,
        fee.invoice_id,
        fee.created_at::date as invoice_created_at,
        fee.issued_at::date as invoice_issued_at,
        case
            when contract_fee.type = 'per_contract' then concat('$', contract_fee.amount, '/month/contract')
            when contract_fee.type = 'flat' then concat(contract_fee.amount, '/month')
            when contract_fee.type = 'free' then 'Free'
        end as saas_fee_pricing,
        contract_fee.amount as saas_fee_contract_amount,
        fee.amount_usd as charged_saas_fee,
        fee.description,
        fee.amount_usd - contract_fee.amount as impact,
        -(49 - contract_fee.amount) as standart_price_deviation
    from
        {{ ref('dim_date') }} as dd
        left join {{ ref('saasfees_snapshot') }} as contract_fee
            on date_trunc('month', contract_fee.created_at)::date <= date_trunc('month', dd.date)::date
            and (ifnull(contract_fee.dbt_valid_to,current_date()) >= dd.date::date
                    and contract_fee.dbt_valid_from::date < dd.date::date)
            and contract_fee.type != 'per_equipment'
        left join {{ ref('fact_contracts') }} as contracts
            on contract_fee.team_id = contracts.team_id
            and date_trunc('month', dd.date)::date
                between date_trunc('month', contracts.effective_date)
                    and ifnull(date_trunc('month', contracts.completed_at),current_date())
            and contracts.contract_type = 'ongoing_time_based'
        left join fee
            on fee.contract_id = contracts.contract_id
            and date_trunc('month', dd.date)::date = date_trunc('month', fee.issued_at)::date
        left join {{ ref('dim_organization') }} as do
            on do.organization_id = contracts.organization_id
    where
        dd.date between contracts.effective_date
                    and date_trunc('month',current_date()) - 1
    order by 1
),

final as (
    select
        month,
        team_id,
        contract_id,
        company_name,
        contract_type,
        organization_id,
        contract_oid,
        invoice_id,
        invoice_created_at,
        invoice_issued_at,
        saas_fee_pricing,
        saas_fee_contract_amount,
        charged_saas_fee,
        description,
        ifnull(impact,-saas_fee_contract_amount) as total_impact,
        standart_price_deviation,
        case
            when impact = 0 then 'Correct'
            when impact < 0 then 'Undercharged'
            when impact > 0 then 'Overcharged'
            else 'Not charged'
        end as checking_flag
    from base
)

    select * from final
