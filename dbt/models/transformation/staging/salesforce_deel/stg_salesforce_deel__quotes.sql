-- stg_salesforce_deel__quotes.sql

{{ config(
    materialized = 'view',
    schema = 'salesforce_deel',
    tags = ['salesforce']
) }}

with quotes as (
    select
        *,
        coalesce(conversion_rate_c, 1) as conversion_rate
    from {{ source('salesforce', 'quote') }}
    where is_deleted = false
),

final as (
    select
        -- IDs
        id as quote_id,
        opportunity_id,
        quote_number,
        owner_id as quote_owner_id,
        dealhub_quote_id_c as dealhub_quote_id,

        -- Strings
        name as quote_name,
        dh_quote_status_c as quote_status,
        agreement_term_c as quote_agreement_term,
        discount_justification_c as discount_justification,
        discount_rationale_c as discount_rationale,
        deal_type_c as deal_type,
        dh_payment_frequency_c as quote_payment_frequency,
        dh_payment_term_c as quote_payment_term,
        supersede_reason_description_c as supersede_reason_description,
        currency_iso_code as currency_code,

        -- Numerics
        discount / 100 as quote_discount,
        grand_total / conversion_rate as tcv_usd,
        regexp_replace(quote_agreement_term, '[^0-9]') as quote_agreement_term_years,

        -- Booleans
        is_syncing,
        iff(superseding_quote_c = 'Yes', true, false) as is_superseding,
        iff(custom_t_cs_c = 'Yes', true, false) as has_custom_tc,

        -- Dates
        start_date_c as quote_start_date,
        end_date_c as quote_end_date,

        -- Timestamps
        created_date as quote_created_at,
        approval_start_date_c as quote_approval_started_at,
        last_modified_date as quote_last_modified_at
    from quotes
)

select * from final
