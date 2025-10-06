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
        termination_type,
        job_title,
        job_titles_not_used_mapping,
        work_email,
        termination_reason,
        legal_full_name,
        job_level_number,
        employment_status,
        _2024_payout_as_a_of_base,
        wc_code,
        city,
        country,
        assigned_hrbp,
        eeo_category,
        department_tier,
        acquired_org,
        department,
        department_head,
        personal_email,
        region,
        state,
        manager,
        teams,
        manager_route,
        equity_level,
        compa_ratio,
        employer_cost,
        managers_email,
        job_level,
        target_annual_bonus,
        employment_type,
        job_family,
        currency,
        job_profile_mapping,
        preferred_name,
        job_level_description,

        -- Numerics
        _row,
        replace(nullif(mid_usd, ''), ',', '')::float as compensation_mid_value,
        replace(nullif(commission_split, ''), '%', '')::float as commission_split_percentage,
        replace(current_equity_target, ',', '')::float as current_equity_target,
        replace(on_target_commission_usd, ',', '')::float as on_target_commission_usd,
        replace(on_target_commission_local, ',', '')::float as on_target_commission_local,
        replace(annual_compensation_usd, ',', '')::float as annual_compensation_usd,
        replace(target_annual_bonus_usd, ',', '')::float as target_annual_bonus_usd,
        replace(ote_local, ',', '')::float as ote_local,
        replace(target_annual_bonus_local, ',', '')::float as target_annual_bonus_local,
        replace(ote_usd, ',', '')::float as ote_usd,
        replace(annual_compensation_local, ',', '')::float as annual_compensation_local,
        iff(_2023_total_variable_payout_in_usd != '#N/A', replace(_2023_total_variable_payout_in_usd, ',', '')::float, null)
            as _2023_total_variable_payout_in_usd,
        replace(_2024_total_variable_payout_in_usd, ',', '')::float as _2024_total_variable_payout_in_usd,
        fx_rate::float as fx_rate,
        tier::number as tier,

        -- Booleans
        hybrid as is_hybrid,
        is_rehire::boolean as is_rehire,
        is_accredited_investor::boolean as is_accredited_investor,
        is_a_manager::boolean as is_manager,

        -- Dates
        start_date::date as start_date,
        acquisition_start_date::date as acquisition_start_date,
        end_date::date as end_date,

        -- Timestamps
        inserted_at

        -- Semi-structured data

        -- Other

    from {{ source('google_sheets_inhouse_ingestion', 'consolidated_comp') }}
)

select *
from final
where worker_id is not null
