-- stg_employees__hris_profiles_change_requests

{{
  config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_PEOPLE_ANALYTICS_DB'),
    schema = 'employees',
    tags = ['people']
  )
}}

with final as (
    select
        -- Primary Key

        -- IDs
        employee_id,

        -- Strings
        current_job_title,
        effective_date,
        new_department,
        old_variable_compensation,
        req_no_,
        new_segment,
        acquired_company,
        what_type_of_change_is_being_requested_,
        amendment_sent_,
        old_department,
        new_region,
        amendment_signed_,
        new_variable_compensation,
        sales_lead,
        product_line,
        sales_team,
        new_grant_amount_usd_,
        old_base_compensation,
        name,
        old_commission_split,
        change_reason,
        new_commission_split,
        new_sub_region,
        new_manager,
        submitter,
        new_team,
        new_base_compensation,
        list_names_of_new_direct_reports_,
        new_job_title,

        -- Numerics
        _row,

        -- Booleans
        will_this_result_in_a_change_to_direct_manager_,
        will_there_be_an_adjustment_to_equity_,
        will_this_result_in_a_change_to_direct_reports_,
        does_this_adjustment_require_a_backfill_headcount_,
        will_there_be_an_adjustment_to_compensation_,

        -- Dates

        -- Timestamps
        submit_date_utc_,
        _fivetran_synced

        -- Semi-structured data

        -- Other

    from {{ source('google_sheets', 'hris_profiles_change_requests') }}
)

select *
from final
