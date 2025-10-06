-- stg_deel_it_public__billing_entities

{{
  config(
    materialized = 'view',
    schema = 'deel_it_public',
    tags = ['bi_daily']
  )
}}

with final as (

    select
        id,
        organization_id,
        created_at,
        cast(created_at as date) as created_date,
        cast(name as varchar) as billing_entity_name,
        billing_address_id,
        status,
        is_contract_signed,
        currency,
        countries,
        payment_terms,
        vat_number,
        registered_company_number,
        is_default,
        two_spreadsheet_enabled,
        two_api_enabled,
        two_credit_decision,
        two_monthly_credit_amount,
        two_monthly_credit_currency,
        two_credit_months,
        two_credit_checked_at,
        two_first_plan_email_sent,
        two_recourse_limit_amount,
        two_recourse_limit_currency
    from {{ source('deelit_public_stream', 'billing_entities') }}
    --Remove deleted rows
    where "_meta/op" != 'd'

)

select *
from final
