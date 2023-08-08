-- deel_mobility_visa_applications.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'mobility',
    unique_key = 'id',
    tags = ['hourly']
  )
}}

with hours_to_complete_application as (
    select
        id,
        status,
        dbt_valid_from,
        dbt_valid_to,
        timestampdiff(hour,
            first_value(dbt_valid_from) over (partition by id order by dbt_valid_from asc),
            last_value(dbt_valid_from) over (partition by id order by dbt_valid_from asc)
        ) as hours_to_process_visa_application
    from {{ ref('deel_mobility__visa_applications_snapshot') }}
),

hours_to_complete_final as (
    select
        id,
        max(dbt_valid_from) as visa_application_decision_date,
        max(hours_to_process_visa_application) as hours_to_process_visa_application
    from hours_to_complete_application
    where
        hours_to_process_visa_application not in ('113')
        and status in ('APPROVED', 'VISA_ASSESSMENT_INELIGIBLE')
    group by 1
),

final as (
    select distinct
        {{ dbt_utils.surrogate_key(['va.id', 'stg_c.contract_id']) }} as unique_key,
        va.id as visa_application_id,
        va.applicant_id,
        bec.eor_contract_id,
        stg_c.contract_id,
        cs.contract_oid,
        c.company_name,
        va.status,
        bec.employment_country,
        htcf.hours_to_process_visa_application,
        htcf.visa_application_decision_date,
        va.created_at,
        va.updated_at
    from
        {{ ref('stg_deel_mobility__visa_applications') }} as va
        left join hours_to_complete_final as htcf
            on htcf.id = va.id
        left join {{ ref('stg_deel_mobility__companies') }} as c
            on c.company_id = va.company_id
        left join {{ ref('stg_deel_mobility__contracts') }} as cs
            on cs.applicant_id = va.applicant_id
        left join {{ ref('stg_deel_public__contract') }} as stg_c
            on stg_c.contract_oid = cs.contract_oid
        left join {{ ref('base_eor_contracts') }} as bec
            on bec.contract_id = stg_c.contract_id
)

select *
from final
