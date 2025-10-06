-- int_legal_entity_credit_profiles

{{
  config(
    materialized = 'table',
    schema = 'fintech',
    tags = ['daily']
  )
}}

with model_fields as (
    select
        *,
        case
            when cast(numerical_credit_score as int) = 0 then 'E'
            when cast(numerical_credit_score as int) <= 29 then 'D'
            when cast(numerical_credit_score as int) <= 50 then 'C'
            when cast(numerical_credit_score as int) <= 70 then 'B'
            when cast(numerical_credit_score as int) > 70 then 'A'
            else letter_credit_score
        end as credit_score_cleaned,
        lag(credit_score_cleaned, 1) over (partition by legal_entity_id order by dbt_valid_from asc) as previous_credit_score_cleaned,
        row_number() over (partition by legal_entity_id order by dbt_valid_from asc) as credit_score_index,
        datediff(
            'day',
            lag(dbt_valid_from, 1) over (partition by legal_entity_id order by dbt_valid_from asc),
            dbt_valid_from
        ) as days_since_previous_score,
        dbt_valid_to is null as is_current_score,
        credit_score_index = 1 as is_first_score

    from {{ ref('legal_entity_credit_profile_snapshot') }}
),

fx as (
    select
        conversion_date,
        from_currency,
        to_currency,
        fx_rate
    from {{ ref('int_forex') }}
),

final as (
    select
    -- IDs
        mf.entity_credit_profile_id,
        mf.organization_id,
        mf.legal_entity_id,
        mf.insurance_buyer_id,
        mf.credit_report_metadata_id,

        -- Strings
        mf.credit_score_cleaned,
        mf.credit_limit_currency,
        mf.company_status,
        mf.sic_code,
        mf.business_name,
        mf.registered_company_name,
        mf.country,
        mf.vat_registration_number,
        mf.registration_number,

        -- Numerics
        iff(mf.credit_limit_currency in ('USD', 'USDC'), 1, fx.fx_rate) as conversion_rate,
        mf.credit_limit,
        mf.credit_limit / conversion_rate as credit_limit_usd,
        mf.insurance_amount,
        mf.days_beyond_term,
        mf.derogatory_legal_findings_count,
        mf.credit_score_index,
        mf.previous_credit_score_cleaned,
        mf.days_since_previous_score,

        -- Booleans
        mf.is_active,
        mf.is_bankruptcy,
        mf.is_current_score,
        mf.is_first_score,

        -- Timestamps
        mf.created_at,
        mf.updated_at,
        mf.dbt_valid_from,
        mf.dbt_valid_to
    from model_fields as mf
        left join fx
            on
                mf.credit_limit_currency = fx.to_currency
                and coalesce(mf.created_at, mf.updated_at)::date = fx.conversion_date
)

select *
from final
