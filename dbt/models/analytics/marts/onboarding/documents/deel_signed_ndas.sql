-- deel_signed_ndas.sql

{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "onboarding",
    tags = ["hourly", "product"]
) }}

with document_data as (
    select
        wdf.worker_document_requirement_id,
        wdr.organization_id,
        wdf.hris_profile_id,
        wdf.profile_id,
        wdf.created_at,
        f.original_file_name
    from {{ ref('stg_deel_public__worker_document_files') }} as wdf
        inner join {{ ref('stg_deel_public__files') }} as f
            on wdf.file_id = f.file_id
        inner join {{ ref('int_worker_document_requirements_templates') }} as wdr
            on
                wdf.worker_document_requirement_id = wdr.worker_document_requirement_id
                and wdr.organization_id = 3536
),

custom_fields_data as (
    select custom_field_id
    from {{ ref('stg_deel_public__custom_fields') }}
    where
        organization_id = 3536
        and name = 'Employee ID'
),

contracts_custom_fields as (
    select
        ccf.*,
        cfd.custom_field_id as general_custom_field_id
    from {{ ref('stg_deel_public__contract_custom_fields') }} as ccf
        inner join custom_fields_data as cfd on ccf.custom_field_id = cfd.custom_field_id
),

contracts_data as (
    select *
    from {{ ref('stg_deel_public__contract') }}
    where status not in ('cancelled', 'user_cancelled', 'completed', 'rejected')
),

users_profiles_data as (
    select
        du.user_id,
        dp.profile_id
    from {{ ref('dim_user') }} as du
        inner join {{ ref('dim_profile') }} as dp
            on du.user_id = dp.user_id
)

select distinct
    hp.hris_profile_id,
    concat(hp.first_name, ' ', hp.last_name) as full_name,
    hp.email as worker_email,
    hp.work_email as worker_work_email,
    ccf.value as worker_number,
    case
        when cd.contract_type in ('global_payroll') then 'Direct Employee | Payroll'
        when cd.contract_type = 'eor' then 'EOR'
        when cd.contract_type = 'employee' then 'EOR Employee'
        when cd.contract_type in ('hris_direct_employee', 'hris_service_agreement') then 'Direct Employee'
        else 'Contractor'
    end as worker_type,
    dd.original_file_name as custom_document_name,
    case when dd.worker_document_requirement_id is not null then 'Submitted' else 'Pending' end as status,
    dd.created_at as custom_document_submitted_date
from
    {{ ref('stg_deel_public__hris_profiles') }} as hp
    left join users_profiles_data as upd
        on (
            hp.user_id = upd.user_id
            and hp.user_id is not null
        )
    inner join contracts_data as cd
        on hp.hris_profile_id = cd.hris_profile_id
    left join contracts_custom_fields as ccf
        on (
            cd.contract_id = ccf.contract_id
            and ccf.general_custom_field_id is not null
        )
    left join document_data as dd
        on (
            hp.hris_profile_id = dd.hris_profile_id
            or upd.profile_id = dd.profile_id
        )
where
    hp.organization_id = 3536
qualify row_number() over (partition by hp.hris_profile_id order by (case when worker_number is null then 100 else 0 end), custom_document_name) = 1 -- getting the first row if they have a worker_number and if they don't then whatever they have.
order by hp.hris_profile_id asc
