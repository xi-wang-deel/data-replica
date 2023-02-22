{{
  config(
    materialized = 'table',
    schema = 'business_control',
    tags = ['hourly', 'business_control'],
) }}

with fee as ( -- noqa: PRS
        select distinct
        date_trunc('month', contractor.issued_at) as contractor_invoice_issued_at,
        contractor.contract_id,
        contractor.team_id as contractor_team_id,
        contractor.organization_id,
        do.name as company_name,

        fee.issued_at as fee_invoice_issued_at,
        fee.created_at as fee_invoice_created_at,
        fee.invoice_id as fee_invoice_id,
        fee.description as fee_invoice_description,
        fee.amount_usd as fee_amount_usd,
        split_part(fee.description, 'for contract ', 2) as contract_oid,
        ifnull(contracts.contract_type, 'payg') as contract_type
    from
        {{ ref('fact_invoices') }} as contractor
        left join
        {{ ref('fact_contracts') }} as contracts
            on contractor.contract_id = contracts.contract_id
        left join
        {{ ref('fact_invoices') }} as fee
            on date_trunc('month', contractor.issued_at) = date_trunc('month', fee.issued_at)
                and split_part(fee.description, 'for contract ', 2) = contracts.contract_oid
                and fee.contract_id = -208
                and fee.is_paid
                and fee.parent_invoice_id is not null
        left join {{ ref('dim_organization') }} as do
            on do.organization_id = contractor.organization_id

    where
        contractor.contract_id > 0 --filtering by this contract to get all contractor fees invoices
        and contractor.is_paid
        and contracts.contract_type in ('pay_as_you_go_time_based', 'payg_milestones', 'payg_tasks')
),

base as (
  select
        date_trunc('month', fee.contractor_invoice_issued_at)::date as month,
        fee.contractor_team_id as team_id,
        fee.contract_id,
        fee.company_name,
        fee.contract_type,
        fee.organization_id,
        fee.contract_oid,
        fee.fee_invoice_id as invoice_id,
        fee.fee_invoice_created_at as invoice_created_at,
        fee.fee_invoice_issued_at as invoice_issued_at,
        case
            when contract_fee.type = 'per_contract' then concat('$', contract_fee.amount, '/month/contract')
            when contract_fee.type = 'flat' then concat(contract_fee.amount, '/month')
            when contract_fee.type = 'free' then 'Free'
        end as saas_fee_pricing,
        contract_fee.amount as saas_fee_contract_amount,
        fee.fee_amount_usd as charged_saas_fee,
        fee.fee_invoice_description as description,
        fee.fee_amount_usd - contract_fee.amount as impact,
        -(49 - contract_fee.amount) as standart_price_deviation
    from
        fee
        left join {{ ref('saasfees_snapshot') }} as contract_fee
            on contract_fee.team_id = fee.contractor_team_id
            and (ifnull(contract_fee.dbt_valid_to, current_date()) >= fee.contractor_invoice_issued_at::date
                and contract_fee.dbt_valid_from::date < fee.contractor_invoice_issued_at)
            and contract_fee.type != 'per_equipment'
    where
        date_trunc('month', fee.contractor_invoice_issued_at) < date_trunc('month',current_date())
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
            when description ilike '%January%' then 'January'
            when description ilike '%February%' then 'February'
            when description ilike '%March%' then 'March'
            when description ilike '%April%' then 'April'
            when description ilike '%May%' then 'May'
            when description ilike '%June%' then 'June'
            when description ilike '%July%' then 'July'
            when description ilike '%August%' then 'August'
            when description ilike '%September%' then 'September'
            when description ilike '%October%' then 'October'
            when description ilike '%November%' then 'November'
            when description ilike '%December%' then 'December'
            else null
        end as month_description,
        case
            when impact = 0 then 'Correct'
            when impact < 0 then 'Undercharged'
            when impact is null
                and saas_fee_contract_amount > 0
                and charged_saas_fee is null then 'Undercharged'
            when impact > 0 then 'Overcharged'
            when impact is null
                and saas_fee_contract_amount is null
                and charged_saas_fee > 0 then 'Overcharged'
            else 'Not charged'
        end as checking_flag
    from base
)

    select * from final
