-- dim_deel__consolidated_comp

{{
  config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_PEOPLE_ANALYTICS_DB'),
    schema = 'admin',
    tags = ['people']
  )
}}

with final as (
    select
        -- Primary Key

        -- IDs
        nullif(worker, '')::float as worker_id,

        -- Strings
        job_profile_ranges_sheet,
        is_rehire,
        _2023_total_variable_payout_in_usd,
        acquisition_start_date,
        target_annual_bonus_usd,
        ote_local,
        termination_type,
        job_title,
        job_titles_not_used_mapping,
        target_annual_bonus_local,
        work_email,
        is_accredited_investor,
        termination_reason,
        legal_full_name,
        job_level_number,
        ote_usd,
        employment_status,
        _2024_payout_as_a_of_base,
        current_equity_target,
        annual_compensation_local,
        wc_code,
        city,
        country,
        assigned_hrbp,
        annual_compensation_usd,
        eeo_category,
        department_tier,
        is_a_manager,
        acquired_org,
        department,
        on_target_commission_local,
        department_head,
        personal_email,
        region,
        end_date,
        state,
        manager,
        teams,
        manager_route,
        equity_level,
        on_target_commission_usd,
        start_date,
        compa_ratio,
        employer_cost,
        managers_email,
        job_level,
        target_annual_bonus,
        employment_type,
        job_family,
        currency,
        _2024_total_variable_payout_in_usd,
        tier,
        fx_rate,
        job_profile_mapping,
        preferred_name,
        job_level_description,

        -- Numerics
        _row,
        replace(nullif(mid_usd, ''), ',', '')::float as compensation_mid_value,
        replace(nullif(commission_split, ''), '%', '')::float as commission_split_percentage,


        -- Booleans
        hybrid as is_hybrid,

        -- Dates

        -- Timestamps
        inserted_at

        -- Semi-structured data

        -- Other

    from {{ source('google_sheets_inhouse_ingestion', 'consolidated_comp') }}
)

select *
from final
where worker_id is not null
