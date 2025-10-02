-- fact_ta_offers.sql

{{
  config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_PEOPLE_ANALYTICS_DB'),
    schema = 'recruiting',
    tags = ['people','ashby']
  )
}}


with final as (
    select
        job_considerations_candidate as candidate,
        job_considerations_job as job,
        job_considerations_offers_latest_versions_acquired_company as acquired_company,
        job_considerations_offers_latest_versions_country_of_residence as country_of_residence,
        job_considerations_offers_latest_versions_department as department,
        job_considerations_offers_latest_versions_employment_type as employment_type,
        lower(job_considerations_offers_latest_versions_is_a_people_manager)::boolean as is_a_people_manager,
        lower(job_considerations_offers_latest_versions_is_this_a_rehire_offer)::boolean as is_this_a_rehire_offer,
        job_considerations_offers_latest_versions_manager as manager,
        job_considerations_offers_latest_versions_split as split,
        job_considerations_offers_status as offers_status,
        job_considerations_outcome as outcome,
        job_considerations_ta_cost_centers as ta_cost_centers,
        regexp_replace(job_considerations_offers_latest_versions_csm_variable_comp, '[^0-9]', '')::number as csm_variable_comp,
        regexp_replace(job_considerations_offers_latest_versions_equity, '[^0-9]', '')::number as equity,
        regexp_substr(job_considerations_offers_latest_versions_ote, '^[A-Z]{3}') as ote_currency,
        regexp_replace(job_considerations_offers_latest_versions_ote, '[^0-9]', '')::number as ote_value,
        regexp_substr(job_considerations_offers_latest_versions_salary, '^[A-Z]{3}') as salary_currency,
        regexp_replace(job_considerations_offers_latest_versions_salary, '[^0-9]', '')::number as salary_value,
        regexp_substr(job_considerations_offers_latest_versions_target_variable_compensation, '^[A-Z]{3}')
            as target_variable_compensation_currency,
        regexp_replace(job_considerations_offers_latest_versions_target_variable_compensation, '[^0-9]', '')::number
            as target_variable_compensation_value,
        job_considerations_offers_latest_versions_start_date::date as start_date,
        job_considerations_offers_decided_at::timestamp as decided_at,
        job_considerations_offers_latest_versions_created_at::timestamp as created_at,
        inserted_at

    from
        {{ source('google_sheets_inhouse_ingestion', 'ashby_offers') }}
)

select *
from final
