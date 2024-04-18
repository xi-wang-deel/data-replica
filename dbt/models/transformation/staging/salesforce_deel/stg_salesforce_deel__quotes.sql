-- stg_salesforce_deel__quotes.sql

{{ config(
    materialized = 'view',
    schema = 'salesforce_deel',
    tags = ['salesforce']
) }}

with final as (
    select
        -- IDs
        id as quote_id,
        opportunity_id,
        quote_number,

        -- Strings
        dh_quote_status_c as quote_status,
        agreement_term_c as quote_agreement_term,
        discount_justification_c as discount_justification,
        discount_rationale_c as discount_rationale,
        deal_type_c as deal_type,
        dh_payment_frequency_c as quote_payment_frequency,
        dh_payment_term_c as quote_payment_term,

        -- Numerics
        discount as quote_discount

    from {{ source('salesforce', 'quote') }}
    where is_deleted = false and is_syncing = true
)

select * from final
